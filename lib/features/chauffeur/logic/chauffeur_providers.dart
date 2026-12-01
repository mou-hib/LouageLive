import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/notifications/head_of_queue_alert.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../l10n/app_localizations.dart';
import '../data/chauffeur_repository.dart';
import '../data/file_error.dart';
import '../data/louage.dart';
import '../data/passage.dart';
import '../data/reservation_passage.dart';

final chauffeurRepositoryProvider = Provider<ChauffeurRepository>(
  (ref) => ChauffeurRepository(ref.watch(supabaseClientProvider)),
);

/// The LiveBadge turns stale when nothing (event, heartbeat, fetch) came
/// for this long.
const liveStaleAfter = Duration(seconds: 30);

/// C8 is shown for a removal younger than this; an older one is history
/// and the chauffeur lands on C1.
const retraitVisiblePendant = Duration(hours: 6);

/// The "Bon voyage" screen goes back to C1 on its own after this.
const bonVoyagePendant = Duration(seconds: 6);

/// How often C6 re-evaluates "expire dans N min".
const compteAReboursTick = Duration(seconds: 10);

/// C5 ignores the same refused code for this long (the camera keeps
/// seeing it while the driver reads the error).
const rescanMemeCodeApres = Duration(seconds: 3);

/// Sentinel of [ChauffeurAccueil.copyWith] for "leave unchanged".
const _garder = Object();

/// Everything the chauffeur home shows, refreshed live.
@immutable
class ChauffeurAccueil {
  const ChauffeurAccueil({
    required this.louage,
    required this.passage,
    this.prenom,
    this.file = const [],
    this.reservations = const [],
    this.retraitVuId,
    this.bonVoyageId,
    required this.chargeA,
    this.abonne = false,
    this.dernierSigne,
  });

  /// Null = no louage assigned to this chauffeur.
  final Louage? louage;

  /// The latest passage of my louage, whatever its state (null = never
  /// queued). Active, or the PARTI / RETIRE that ended the last stay.
  final Passage? passage;
  final String? prenom;

  /// My line's queue, head first (empty when I am in no queue).
  final List<FileEntree> file;

  /// Active reservations of my passage while at the head (C4 / C6): not
  /// scanned yet first, soonest expiry first.
  final List<ReservationPassage> reservations;

  /// The RETIRE passage the chauffeur already acknowledged on C8.
  final String? retraitVuId;

  /// The passage seen leaving (COMPLET → PARTI) in this session: shows
  /// "Bon voyage" until closed.
  final String? bonVoyageId;

  /// Reservations not scanned yet, soonest expiry first.
  List<ReservationPassage> get reservationsAScanner => [
    for (final r in reservations)
      if (!r.scannee) r,
  ];

  /// Reservations scanned at boarding.
  int get reservationsScannees => reservations.where((r) => r.scannee).length;

  /// When the fetch that produced this snapshot started.
  final DateTime chargeA;

  /// The Realtime channel is subscribed.
  final bool abonne;

  /// Last sign of life: Realtime event, heartbeat, or successful fetch.
  final DateTime? dernierSigne;

  /// My row in [file].
  FileEntree? get maPlace {
    final id = passage?.id;
    for (final e in file) {
      if (e.passageId == id) return e;
    }
    return null;
  }

  /// Louages ahead of mine.
  int get devant => switch (maPlace) {
    final p? => p.rang - 1,
    null => 0,
  };

  /// Live = subscribed and heard from in the last [liveStaleAfter].
  bool enDirect(DateTime now) =>
      abonne &&
      dernierSigne != null &&
      now.difference(dernierSigne!) < liveStaleAfter;

  ChauffeurAccueil copyWith({
    bool? abonne,
    DateTime? dernierSigne,
    String? retraitVuId,
    Object? bonVoyageId = _garder,
  }) => ChauffeurAccueil(
    louage: louage,
    passage: passage,
    prenom: prenom,
    file: file,
    reservations: reservations,
    retraitVuId: retraitVuId ?? this.retraitVuId,
    bonVoyageId: identical(bonVoyageId, _garder)
        ? this.bonVoyageId
        : bonVoyageId as String?,
    chargeA: chargeA,
    abonne: abonne ?? this.abonne,
    dernierSigne: dernierSigne ?? this.dernierSigne,
  );
}

/// The one screen the chauffeur home shows.
enum ChauffeurEcran {
  /// No louage assigned: contact the agent.
  aucunLouage,

  /// C1 — in no queue.
  horsFile,

  /// C3 — waiting in a queue.
  enAttente,

  /// C4 — head of the queue, filling.
  remplissage,

  /// C6 — full: ready to leave, or blocked by a reservation to scan.
  complet,

  /// Just left (PARTI): "Bon voyage", then C1.
  bonVoyage,

  /// C8 — just removed from the queue by an agent.
  retire,
}

/// State → screen.
ChauffeurEcran ecranPour(ChauffeurAccueil a, {DateTime? now}) {
  if (a.louage == null) return ChauffeurEcran.aucunLouage;
  final p = a.passage;
  if (p == null) return ChauffeurEcran.horsFile;
  return switch (p.etat) {
    EtatPassage.enAttente => ChauffeurEcran.enAttente,
    EtatPassage.enRemplissage => ChauffeurEcran.remplissage,
    EtatPassage.complet => ChauffeurEcran.complet,
    EtatPassage.parti when p.id == a.bonVoyageId => ChauffeurEcran.bonVoyage,
    // Left by himself: straight back to C1 (C8 is for an agent's removal).
    EtatPassage.parti || EtatPassage.quitte => ChauffeurEcran.horsFile,
    EtatPassage.retire
        when p.id != a.retraitVuId &&
            (p.heureRetrait == null ||
                (now ?? DateTime.now()).difference(p.heureRetrait!) <
                    retraitVisiblePendant) =>
      ChauffeurEcran.retire,
    EtatPassage.retire => ChauffeurEcran.horsFile,
  };
}

/// Live chauffeur home: one fetch, then a Realtime subscription on my
/// passage, my line's passages (the source of `file_attente`) and my
/// reservations. Every event, every (re)subscription and every return of
/// the network refetches the snapshot; refetches are coalesced (one in
/// flight, at most one queued).
///
/// Auto-disposed so the next chauffeur signing in on the same phone never
/// sees the previous one's data. No automatic retry on the first load:
/// the screen has its own "Réessayer" button. Later failures keep the last
/// known snapshot (offline: last numbers stay visible).
class ChauffeurAccueilNotifier extends AsyncNotifier<ChauffeurAccueil> {
  static const _retraitVuKey = 'chauffeur.retrait_vu';

  StreamSubscription<FileSignal>? _sub;
  String? _subKey;
  bool _abonne = false;
  DateTime? _dernierSigne;
  Future<void>? _enCours;
  bool _encore = false;
  bool _alertePreparee = false;
  String? _bonVoyageId;

  @override
  Future<ChauffeurAccueil> build() async {
    ref.onDispose(() {
      unawaited(_sub?.cancel());
      _sub = null;
      _subKey = null;
    });
    _abonne = false;
    _enCours = null;
    _encore = false;
    _bonVoyageId = null;
    ref.listen(isOnlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(rafraichir());
      }
    });
    final data = await _charger();
    _dernierSigne = DateTime.now();
    _ecouter(data);
    _apresChargement(null, data);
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

  /// "Bon voyage" closed (button or timeout): back to C1.
  void fermerBonVoyage() {
    _bonVoyageId = null;
    if (state.value case final v?) {
      state = AsyncData(v.copyWith(bonVoyageId: null));
    }
  }

  /// C8 acknowledged: back to C1 (remembered across restarts).
  Future<void> marquerRetraitVu() async {
    final id = state.value?.passage?.id;
    if (id == null) return;
    if (state.value case final v?) {
      state = AsyncData(v.copyWith(retraitVuId: id));
    }
    await ref.read(sharedPreferencesProvider).setString(_retraitVuKey, id);
  }

  Future<void> _boucle() async {
    do {
      _encore = false;
      try {
        final data = await _charger();
        if (!ref.mounted) return;
        final avant = state.value;
        _dernierSigne = DateTime.now();
        _ecouter(data);
        if (_vientDePartir(avant, data)) _bonVoyageId = data.passage!.id;
        state = AsyncData(
          data.copyWith(
            abonne: _abonne,
            dernierSigne: _dernierSigne,
            bonVoyageId: _bonVoyageId,
          ),
        );
        _apresChargement(avant, data);
      } on FileAttenteException catch (e, st) {
        if (!ref.mounted) return;
        // Keep the last known snapshot; only a first load shows the error.
        if (state.value == null) state = AsyncError(e, st);
      }
    } while (_encore && ref.mounted);
  }

  Future<ChauffeurAccueil> _charger() async {
    final repo = ref.read(chauffeurRepositoryProvider);
    final debut = DateTime.now();
    final retraitVuId = ref
        .read(sharedPreferencesProvider)
        .getString(_retraitVuKey);
    final louage = await repo.monLouage();
    if (louage == null) {
      return ChauffeurAccueil(louage: null, passage: null, chargeA: debut);
    }
    final first = await Future.wait<Object?>([
      repo.monPrenom(),
      repo.dernierPassage(louage.id),
    ]);
    final prenom = first[0] as String?;
    final passage = first[1] as Passage?;
    var file = const <FileEntree>[];
    var reservations = const <ReservationPassage>[];
    if (passage != null && EtatPassage.actifs.contains(passage.etat)) {
      final enTete = passage.etat != EtatPassage.enAttente;
      final second = await Future.wait<Object?>([
        repo.fileDeLigne(passage.ligneId),
        if (enTete) repo.reservationsDuPassage(passage.id),
      ]);
      file = second[0] as List<FileEntree>;
      if (enTete) reservations = second[1] as List<ReservationPassage>;
    }
    return ChauffeurAccueil(
      louage: louage,
      passage: passage,
      prenom: prenom,
      file: file,
      reservations: reservations,
      retraitVuId: retraitVuId,
      chargeA: debut,
    );
  }

  /// (Re)subscribes when what I must listen to changes (joined a line,
  /// reached the head, left the queue).
  void _ecouter(ChauffeurAccueil data) {
    final louage = data.louage;
    if (louage == null) {
      unawaited(_sub?.cancel());
      _sub = null;
      _subKey = null;
      return;
    }
    final p = data.passage;
    final actif = p != null && EtatPassage.actifs.contains(p.etat);
    final enTete = actif && p.etat != EtatPassage.enAttente;
    final ligneId = actif ? p.ligneId : null;
    final passageId = enTete ? p.id : null;
    final key = '${louage.id}|$ligneId|$passageId';
    if (key == _subKey) return;
    unawaited(_sub?.cancel());
    _subKey = key;
    _sub = ref
        .read(chauffeurRepositoryProvider)
        .ecouter(louageId: louage.id, ligneId: ligneId, passageId: passageId)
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
        unawaited(rafraichir()); // events may have been missed meanwhile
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

  /// My passage went from the head of the queue to PARTI between two
  /// snapshots (my own confirmation, or the agent's authorisation).
  static bool _vientDePartir(ChauffeurAccueil? avant, ChauffeurAccueil apres) {
    final q = avant?.passage;
    final p = apres.passage;
    return q != null &&
        p != null &&
        q.id == p.id &&
        EtatPassage.actifs.contains(q.etat) &&
        p.etat == EtatPassage.parti;
  }

  void _apresChargement(ChauffeurAccueil? avant, ChauffeurAccueil apres) {
    final p = apres.passage;
    if (p == null) return;
    final alert = ref.read(headOfQueueAlertProvider);
    if (p.etat == EtatPassage.enAttente && !_alertePreparee) {
      _alertePreparee = true;
      unawaited(alert.prepare());
    }
    final q = avant?.passage;
    final devientTete =
        q != null &&
        q.id == p.id &&
        q.etat == EtatPassage.enAttente &&
        (p.etat == EtatPassage.enRemplissage || p.etat == EtatPassage.complet);
    if (devientTete) {
      final l10n = lookupAppLocalizations(ref.read(localeProvider));
      unawaited(
        alert.ring(
          title: l10n.headAlertTitle,
          body: l10n.headAlertBody(
            l10n.ligneLabel(p.stationVille, p.villeArrivee),
          ),
          channelName: l10n.headAlertChannel,
        ),
      );
    }
  }
}

final chauffeurAccueilProvider =
    AsyncNotifierProvider.autoDispose<
      ChauffeurAccueilNotifier,
      ChauffeurAccueil
    >(ChauffeurAccueilNotifier.new, retry: (_, _) => null);

/// The screen to show, derived from [chauffeurAccueilProvider].
final chauffeurEcranProvider = Provider.autoDispose<AsyncValue<ChauffeurEcran>>(
  (ref) => ref.watch(chauffeurAccueilProvider).whenData(ecranPour),
);

/// C4 seat counter state: [optimiste] is shown instead of the snapshot
/// while +1/−1 calls are in flight or until a fresher snapshot arrives.
@immutable
class PlacesState {
  const PlacesState({this.optimiste, this.erreur});

  final int? optimiste;

  /// Last RPC failure (shown in an LLBanner until dismissed or next tap).
  final FileError? erreur;
}

/// +1 / −1 on C4, optimistic: the count moves at once, the
/// `modifier_places` calls run one at a time in tap order. On a failure
/// the queued taps are dropped and the count rolls back to the last value
/// the database accepted.
class PlacesController extends Notifier<PlacesState> {
  final _file = <int>[];
  bool _enCours = false;
  int _confirme = 0;
  DateTime? _finLot;

  @override
  PlacesState build() {
    ref.listen(chauffeurAccueilProvider, (_, next) {
      final data = next.value;
      if (data == null || _enCours || state.optimiste == null) return;
      final fin = _finLot;
      // Only a snapshot fetched after the last call can replace it.
      if (fin == null || !data.chargeA.isBefore(fin)) {
        state = PlacesState(erreur: state.erreur);
      }
    });
    return const PlacesState();
  }

  /// Seats shown for [passage].
  int affiche(Passage passage) => state.optimiste ?? passage.placesOccupees;

  void modifier(int delta) {
    final p = ref.read(chauffeurAccueilProvider).value?.passage;
    if (p == null) return;
    final actuel = affiche(p);
    final cible = actuel + delta;
    if (cible < 0 || cible > p.capacite) return;
    if (!_enCours) _confirme = actuel;
    _file.add(delta);
    state = PlacesState(optimiste: cible);
    if (!_enCours) unawaited(_vider(p.id));
  }

  void effacerErreur() => state = PlacesState(optimiste: state.optimiste);

  Future<void> _vider(String passageId) async {
    _enCours = true;
    final repo = ref.read(chauffeurRepositoryProvider);
    try {
      while (_file.isNotEmpty) {
        try {
          final places = await repo.modifierPlaces(passageId, _file.first);
          if (!ref.mounted) return;
          _confirme = places;
          _file.removeAt(0);
        } on FileAttenteException catch (e) {
          if (!ref.mounted) return;
          _file.clear();
          state = PlacesState(optimiste: _confirme, erreur: e.error);
          return;
        }
      }
      state = PlacesState(optimiste: _confirme);
    } finally {
      _enCours = false;
      if (ref.mounted) {
        _finLot = DateTime.now();
        unawaited(ref.read(chauffeurAccueilProvider.notifier).rafraichir());
      }
    }
  }
}

final placesControllerProvider =
    NotifierProvider.autoDispose<PlacesController, PlacesState>(
      PlacesController.new,
    );

/// C6 blocked by a `RESERVATION_EN_ATTENTE` refusal that the last snapshot
/// did not show yet (the reservation was made after it was fetched).
@immutable
class DepartRefuse {
  const DepartRefuse({required this.expiration, required this.a});

  /// When the pending reservation expires (error DETAIL), if known.
  final DateTime? expiration;

  /// When the refusal came back.
  final DateTime a;
}

/// Holds the last [DepartRefuse] until a fresher snapshot replaces it.
class DepartRefuseNotifier extends Notifier<DepartRefuse?> {
  @override
  DepartRefuse? build() => null;

  void refuse(DateTime? expiration) =>
      state = DepartRefuse(expiration: expiration, a: DateTime.now());
}

final departRefuseProvider =
    NotifierProvider.autoDispose<DepartRefuseNotifier, DepartRefuse?>(
      DepartRefuseNotifier.new,
    );

/// C6 shows its blocked state: a reservation of the snapshot is not scanned
/// yet, or `confirmer_depart` refused after the snapshot was fetched.
bool departBloque(ChauffeurAccueil a, DepartRefuse? refus) =>
    a.reservationsAScanner.isNotEmpty ||
    (refus != null && a.chargeA.isBefore(refus.a));

/// Whole minutes left before [expiration], rounded down (0 = "less than a
/// minute"), never negative.
int minutesRestantes(DateTime expiration, DateTime now) {
  final s = expiration.difference(now).inSeconds;
  return s <= 0 ? 0 : (s / 60).floor();
}

/// C7 — my departures since local midnight, latest first.
final mesDepartsProvider = FutureProvider.autoDispose<List<Depart>>((ref) {
  final now = DateTime.now();
  return ref
      .read(chauffeurRepositoryProvider)
      .mesDeparts(DateTime(now.year, now.month, now.day));
}, retry: (_, _) => null);
