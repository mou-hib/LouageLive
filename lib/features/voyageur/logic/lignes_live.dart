import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgresChangeEvent;

import '../../../core/network/connectivity.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/logic/chauffeur_providers.dart' show liveStaleAfter;
import '../data/voyageur_models.dart';
import '../data/voyageur_repository.dart';
import 'eta.dart';
import 'voyageur_providers.dart';

/// Key of [lignesLiveProvider] for a set of lines (order-independent, so
/// two screens watching the same lines share one subscription).
String cleLignes(Iterable<String> ligneIds) =>
    (ligneIds.toSet().toList()..sort()).join(',');

/// Live snapshot of one or more lines: their info, queues, and the filling
/// history the ETA uses.
@immutable
class LignesLive {
  const LignesLive({
    this.lignes = const {},
    this.files = const {},
    this.historique = const [],
    required this.chargeA,
    this.abonne = false,
    this.dernierSigne,
  });

  /// By line id; a missing id is an inactive or unknown line.
  final Map<String, LigneInfo> lignes;

  /// Queue of each line, head first (missing = empty queue).
  final Map<String, List<LouageEnFile>> files;

  /// Passages that filled during the last [etaFenetre], all lines mixed.
  final List<Remplissage> historique;

  final DateTime chargeA;

  /// The Realtime channel is subscribed.
  final bool abonne;

  /// Last sign of life: Realtime event, heartbeat, or successful fetch.
  final DateTime? dernierSigne;

  List<LouageEnFile> fileDe(String ligneId) => files[ligneId] ?? const [];

  LouageEnFile? teteDe(String ligneId) => fileDe(ligneId).firstOrNull;

  /// Live = subscribed and heard from in the last [liveStaleAfter].
  bool enDirect(DateTime now) =>
      abonne &&
      dernierSigne != null &&
      now.difference(dernierSigne!) < liveStaleAfter;

  /// [historique] of [ligneId] only.
  HistoriqueLigne historiqueDe(String ligneId) => HistoriqueLigne([
    for (final r in historique)
      if (r.ligneId == ligneId) r,
  ]);

  /// Departure estimate of the louage at [rang] (1 = head) of [ligneId].
  EstimationDepart? estimation(String ligneId, int rang, DateTime now) {
    final file = fileDe(ligneId);
    if (file.length < rang) return null;
    return estimerDepart(
      historique: historiqueAvecTete(historiqueDe(ligneId).items, file.first),
      placesAPourvoir: placesAvantDepart(file, rang),
      now: now,
    );
  }

  LignesLive copyWith({
    Map<String, List<LouageEnFile>>? files,
    bool? abonne,
    DateTime? dernierSigne,
  }) => LignesLive(
    lignes: lignes,
    files: files ?? this.files,
    historique: historique,
    chargeA: chargeA,
    abonne: abonne ?? this.abonne,
    dernierSigne: dernierSigne ?? this.dernierSigne,
  );
}

/// Live lines: one fetch (lines, `file_attente`, filling history), then a
/// Realtime subscription on their `passages`.
///
/// An UPDATE event is applied to the snapshot at once (seats, state, a
/// louage leaving the queue), so only the card that changed rebuilds; a
/// refetch then reconciles ranks and the history, debounced so a burst of
/// +1 taps costs one fetch. A fetch that started before the last patch is
/// dropped (it could show an older count for an instant). Every
/// (re)subscription and every return of the network refetches.
class LignesLiveNotifier extends AsyncNotifier<LignesLive> {
  LignesLiveNotifier(this.cle);

  /// [cleLignes] of the watched lines.
  final String cle;

  /// Wait after a Realtime event before reconciling with a refetch.
  static const reconciliation = Duration(milliseconds: 400);

  List<String> get _ids => cle.isEmpty ? const [] : cle.split(',');

  StreamSubscription<LigneSignal>? _sub;
  Timer? _timer;
  bool _abonne = false;
  DateTime? _dernierSigne;
  DateTime? _dernierPatch;
  Future<void>? _enCours;
  bool _encore = false;

  @override
  Future<LignesLive> build() async {
    ref.onDispose(() {
      _timer?.cancel();
      unawaited(_sub?.cancel());
      _sub = null;
    });
    ref.listen(isOnlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(rafraichir());
      }
    });
    final data = await _charger();
    _dernierSigne = DateTime.now();
    if (_ids.isNotEmpty) {
      _sub = ref
          .read(voyageurRepositoryProvider)
          .ecouterLignes(_ids)
          .listen(
            _onSignal,
            onError: (Object _) => _onSignal(const LigneDeconnectee()),
          );
    }
    return data.copyWith(abonne: _abonne, dernierSigne: _dernierSigne);
  }

  /// Refetches now (pull-to-refresh, reconnection). Coalesced: one fetch in
  /// flight, at most one queued.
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
      final debut = DateTime.now();
      try {
        final data = await _charger();
        if (!ref.mounted) return;
        if (_dernierPatch case final p? when debut.isBefore(p)) {
          _encore = true; // older than the screen: fetch again
          continue;
        }
        _dernierSigne = DateTime.now();
        state = AsyncData(
          data.copyWith(abonne: _abonne, dernierSigne: _dernierSigne),
        );
      } on FileAttenteException catch (e, st) {
        if (!ref.mounted) return;
        // Keep the last known snapshot; only a first load shows the error.
        if (state.value == null) state = AsyncError(e, st);
      }
    } while (_encore && ref.mounted);
  }

  Future<LignesLive> _charger() async {
    final repo = ref.read(voyageurRepositoryProvider);
    final debut = DateTime.now();
    final ids = _ids;
    final r = await Future.wait<Object>([
      repo.lignes(ids),
      repo.files(ids),
      repo.remplissages(ids, debut.subtract(etaFenetre)),
    ]);
    final files = <String, List<LouageEnFile>>{};
    for (final l in r[1] as List<LouageEnFile>) {
      (files[l.ligneId] ??= []).add(l);
    }
    return LignesLive(
      lignes: {for (final l in r[0] as List<LigneInfo>) l.id: l},
      files: files,
      historique: r[2] as List<Remplissage>,
      chargeA: debut,
    );
  }

  void _onSignal(LigneSignal signal) {
    if (!ref.mounted) return;
    switch (signal) {
      case LigneConnectee():
        _abonne = true;
        _dernierSigne = DateTime.now();
        _publierLive();
        unawaited(rafraichir()); // events may have been missed meanwhile
      case LigneVivante():
        if (!_abonne) return;
        _dernierSigne = DateTime.now();
        _publierLive();
      case LigneDeconnectee():
        _abonne = false;
        _publierLive();
      case ReservationModifiee():
        return; // not on this channel
      case final PassageModifie e:
        _dernierSigne = DateTime.now();
        if (kDebugMode) {
          final ms = _dernierSigne!
              .difference(e.commitTimestamp)
              .inMilliseconds;
          debugPrint(
            '[LL-RT] passage ${e.row['id']} ${e.row['etat']} '
            '${e.row['places_occupees']} places · commit → app $ms ms',
          );
        }
        _appliquer(e);
        _timer?.cancel();
        _timer = Timer(reconciliation, () => unawaited(rafraichir()));
    }
  }

  /// Applies an event to the snapshot when the event alone says what
  /// changed. An INSERT (needs the plate) only waits for the refetch.
  void _appliquer(PassageModifie e) {
    final v = state.value;
    if (v == null) return;
    final row = e.row;
    final id = row['id'];
    final ligneId = row['ligne_id'];
    if (id is! String || ligneId is! String) return;
    final file = v.fileDe(ligneId);
    final i = file.indexWhere((l) => l.passageId == id);
    if (i < 0 || e.type == PostgresChangeEvent.insert) {
      _publierLive();
      return;
    }
    final etat = row['etat'];
    final List<LouageEnFile> nouvelle;
    if (e.type == PostgresChangeEvent.update &&
        etat is String &&
        etatsEnFile.contains(etat)) {
      nouvelle = [...file];
      nouvelle[i] = file[i].copyWith(
        etat: etat,
        placesOccupees: switch (row['places_occupees']) {
          final int p => p,
          _ => null,
        },
        capacite: switch (row['capacite']) {
          final int c => c,
          _ => null,
        },
        heureDebutRemplissage: switch (row['heure_debut_remplissage']) {
          final String t => DateTime.tryParse(t),
          _ => null,
        },
      );
    } else {
      // Left the queue (PARTI, RETIRE, QUITTE, deleted): the ones behind
      // move up one rank.
      nouvelle = [
        for (final l in file)
          if (l.passageId != id)
            l.rang > file[i].rang ? l.copyWith(rang: l.rang - 1) : l,
      ];
    }
    _dernierPatch = DateTime.now();
    state = AsyncData(
      v.copyWith(
        files: {...v.files, ligneId: nouvelle},
        abonne: _abonne,
        dernierSigne: _dernierSigne,
      ),
    );
  }

  void _publierLive() {
    if (state.value case final v?) {
      state = AsyncData(
        v.copyWith(abonne: _abonne, dernierSigne: _dernierSigne),
      );
    }
  }
}

final lignesLiveProvider = AsyncNotifierProvider.autoDispose
    .family<LignesLiveNotifier, LignesLive, String>(
      LignesLiveNotifier.new,
      retry: (_, _) => null,
    );
