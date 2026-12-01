import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/data/passage.dart';
import '../../chauffeur/data/reservation_passage.dart';
import '../data/agent_models.dart';
import '../data/agent_repository.dart';

final agentRepositoryProvider = Provider<AgentRepository>(
  (ref) => AgentRepository(ref.watch(supabaseClientProvider)),
);

/// The LiveBadge turns stale when nothing (event, heartbeat, fetch) came
/// for this long.
const agentLiveStaleAfter = Duration(seconds: 30);

/// Everything the agent's board (D1) shows, refreshed live.
@immutable
class AgentAccueil {
  const AgentAccueil({
    required this.ligne,
    this.file = const [],
    this.reservationsTete = const [],
    this.reservationsActives = 0,
    this.departsAujourdhui = 0,
    required this.chargeA,
    this.abonne = false,
    this.dernierSigne,
  });

  /// Null = no active line assigned to this agent.
  final AgentLigne? ligne;

  /// The line's queue, head first.
  final List<AgentFileEntree> file;

  /// Active reservations of the head louage: not scanned yet first,
  /// soonest expiry first.
  final List<ReservationPassage> reservationsTete;

  /// Active reservations of the louages in the queue.
  final int reservationsActives;

  /// Louages of the line that left since local midnight.
  final int departsAujourdhui;

  /// When the fetch that produced this snapshot started.
  final DateTime chargeA;
  final bool abonne;
  final DateTime? dernierSigne;

  /// The head louage (EN_REMPLISSAGE or COMPLET), if any.
  AgentFileEntree? get tete => switch (file) {
    [final first, ...] when first.tete => first,
    _ => null,
  };

  /// Reservations of the head not scanned yet, soonest expiry first.
  List<ReservationPassage> get aScanner => [
    for (final r in reservationsTete)
      if (!r.scannee) r,
  ];

  /// "Départ bloqué": the head is full but a reservation is not scanned.
  bool get departBloque =>
      tete?.etat == EtatPassage.complet && aScanner.isNotEmpty;

  /// The row of [passageId] in the queue, or null if it left.
  AgentFileEntree? entree(String passageId) {
    for (final e in file) {
      if (e.passageId == passageId) return e;
    }
    return null;
  }

  /// The louage right behind [e], or null if it is the last one.
  AgentFileEntree? suivant(AgentFileEntree e) {
    for (final x in file) {
      if (x.rang == e.rang + 1) return x;
    }
    return null;
  }

  bool enDirect(DateTime now) =>
      abonne &&
      dernierSigne != null &&
      now.difference(dernierSigne!) < agentLiveStaleAfter;

  AgentAccueil copyWith({bool? abonne, DateTime? dernierSigne}) => AgentAccueil(
    ligne: ligne,
    file: file,
    reservationsTete: reservationsTete,
    reservationsActives: reservationsActives,
    departsAujourdhui: departsAujourdhui,
    chargeA: chargeA,
    abonne: abonne ?? this.abonne,
    dernierSigne: dernierSigne ?? this.dernierSigne,
  );
}

/// Live agent board: one fetch, then a Realtime subscription on the line's
/// passages and the head's reservations. Every event, (re)subscription and
/// return of the network refetches; refetches are coalesced (one in
/// flight, at most one queued). Later failures keep the last snapshot.
class AgentAccueilNotifier extends AsyncNotifier<AgentAccueil> {
  StreamSubscription<FileSignal>? _sub;
  String? _subKey;
  bool _abonne = false;
  DateTime? _dernierSigne;
  Future<void>? _enCours;
  bool _encore = false;

  @override
  Future<AgentAccueil> build() async {
    ref.onDispose(() {
      unawaited(_sub?.cancel());
      _sub = null;
      _subKey = null;
    });
    _abonne = false;
    _enCours = null;
    _encore = false;
    ref.listen(isOnlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(rafraichir());
      }
    });
    final data = await _charger();
    _dernierSigne = DateTime.now();
    _ecouter(data);
    return data.copyWith(abonne: _abonne, dernierSigne: _dernierSigne);
  }

  /// Refetches now (pull-to-refresh, after an RPC, Realtime event).
  Future<void> rafraichir() {
    if (_enCours case final running?) {
      _encore = true;
      return running;
    }
    final run = _boucle();
    _enCours = run;
    return run.whenComplete(() => _enCours = null);
  }

  Future<void> _boucle() async {
    do {
      _encore = false;
      try {
        final data = await _charger();
        if (!ref.mounted) return;
        _dernierSigne = DateTime.now();
        _ecouter(data);
        state = AsyncData(
          data.copyWith(abonne: _abonne, dernierSigne: _dernierSigne),
        );
      } on FileAttenteException catch (e, st) {
        if (!ref.mounted) return;
        if (state.value == null) state = AsyncError(e, st);
      }
    } while (_encore && ref.mounted);
  }

  Future<AgentAccueil> _charger() async {
    final repo = ref.read(agentRepositoryProvider);
    final debut = DateTime.now();
    final ligne = await repo.maLigne();
    if (ligne == null) return AgentAccueil(ligne: null, chargeA: debut);
    final minuit = DateTime(debut.year, debut.month, debut.day);
    final first = await Future.wait<Object>([
      repo.fileDeLigne(ligne.ligneId),
      repo.reservationsActives(ligne.ligneId),
      repo.departsDepuis(ligne.ligneId, minuit),
    ]);
    final file = first[0] as List<AgentFileEntree>;
    final tete = file.firstOrNull;
    final reservations = tete != null && tete.tete
        ? await repo.reservationsDuPassage(tete.passageId)
        : const <ReservationPassage>[];
    return AgentAccueil(
      ligne: ligne,
      file: file,
      reservationsTete: reservations,
      reservationsActives: first[1] as int,
      departsAujourdhui: first[2] as int,
      chargeA: debut,
    );
  }

  /// (Re)subscribes when the line or the head louage changes.
  void _ecouter(AgentAccueil data) {
    final ligne = data.ligne;
    if (ligne == null) {
      unawaited(_sub?.cancel());
      _sub = null;
      _subKey = null;
      return;
    }
    final teteId = data.tete?.passageId;
    final key = '${ligne.ligneId}|$teteId';
    if (key == _subKey) return;
    unawaited(_sub?.cancel());
    _subKey = key;
    _sub = ref
        .read(agentRepositoryProvider)
        .ecouter(ligneId: ligne.ligneId, tetePassageId: teteId)
        .listen(
          _onSignal,
          onError: (Object _) => _onSignal(FileSignal.deconnecte),
        );
  }

  void _onSignal(FileSignal signal) {
    if (!ref.mounted) return;
    switch (signal) {
      case FileSignal.connecte:
        _abonne = true;
        _dernierSigne = DateTime.now();
        _publierLive();
        unawaited(rafraichir());
      case FileSignal.changement:
        _dernierSigne = DateTime.now();
        unawaited(rafraichir());
      case FileSignal.vivant:
        if (!_abonne) return;
        _dernierSigne = DateTime.now();
        _publierLive();
      case FileSignal.deconnecte:
        _abonne = false;
        _publierLive();
    }
  }

  void _publierLive() {
    if (state.value case final v?) {
      state = AsyncData(
        v.copyWith(abonne: _abonne, dernierSigne: _dernierSigne),
      );
    }
  }
}

/// Auto-disposed so the next agent signing in on the same phone never sees
/// the previous one's data. No automatic retry: the screen has its own
/// "Réessayer" button.
final agentAccueilProvider =
    AsyncNotifierProvider.autoDispose<AgentAccueilNotifier, AgentAccueil>(
      AgentAccueilNotifier.new,
      retry: (_, _) => null,
    );
