import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/network/connectivity.dart';
import '../../chauffeur/data/file_error.dart';
import '../data/reservation.dart';
import '../data/voyageur_repository.dart';
import 'voyageur_providers.dart';

/// After a scan, B6 shows its success banner this long before B7.
const succesVisiblePendant = Duration(seconds: 2);

/// Expiry runs in pg_cron once a minute: while a reservation is past its
/// expiry but still EN_ATTENTE, refetch this often until it flips.
const verificationExpiration = Duration(seconds: 15);

/// Hold time of a reservation in minutes (`parametres`), for B5.
final dureeReservationProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(voyageurRepositoryProvider).dureeReservationMin(),
  retry: (_, _) => null,
);

/// My reservations, newest first.
@immutable
class MesReservations {
  const MesReservations({this.items = const [], this.horsLigne = false});

  final List<Reservation> items;

  /// Built from the ticket stored on the phone (no network at launch).
  final bool horsLigne;

  /// The pending reservation (at most one: rule R1).
  Reservation? get enCours => items.where((r) => r.enAttente).firstOrNull;

  List<Reservation> get passees => [
    for (final r in items)
      if (!r.enAttente) r,
  ];

  Reservation? parId(String id) => items.where((r) => r.id == id).firstOrNull;

  MesReservations avec(List<Reservation> items) =>
      MesReservations(items: items, horsLigne: horsLigne);
}

/// My reservations, live: one fetch, then Realtime on my `reservations`
/// rows. A change is applied at once (B6 → B8 or B7 without waiting), then
/// the list is refetched.
///
/// The pending reservation is stored on the phone (per account) so its
/// ticket opens with no network; the stored copy is used only when the
/// first fetch fails.
class MesReservationsNotifier extends AsyncNotifier<MesReservations> {
  StreamSubscription<LigneSignal>? _sub;
  Timer? _expiration;
  Future<void>? _enCours;
  bool _encore = false;

  VoyageurRepository get _repo => ref.read(voyageurRepositoryProvider);

  String? get _cacheKey => switch (_repo.monId) {
    final id? => 'voyageur.ticket.$id',
    null => null,
  };

  @override
  Future<MesReservations> build() async {
    ref.onDispose(() {
      _expiration?.cancel();
      unawaited(_sub?.cancel());
      _sub = null;
    });
    ref.listen(isOnlineProvider, (previous, next) {
      if (previous?.value == false && next.value == true) {
        unawaited(rafraichir());
      }
    });
    final uid = _repo.monId;
    if (uid != null) {
      _sub = _repo
          .ecouterReservations(uid)
          .listen(_onSignal, onError: (Object _) {});
    }
    MesReservations data;
    try {
      data = MesReservations(items: await _repo.mesReservations());
      _memoriser(data);
    } on FileAttenteException {
      final cache = _lireCache();
      if (cache == null) rethrow;
      data = MesReservations(items: [cache], horsLigne: true);
    }
    _surveillerExpiration(data);
    return data;
  }

  /// Refetches now. Coalesced: one fetch in flight, at most one queued.
  Future<void> rafraichir() {
    if (_enCours case final running?) {
      _encore = true;
      return running;
    }
    final run = _boucle();
    _enCours = run;
    return run.whenComplete(() => _enCours = null);
  }

  /// Books a seat in [passageId]; returns the reservation id once my list
  /// holds it. Throws [FileAttenteException] with the backend's code.
  Future<String> reserver(String passageId) async {
    final id = await _repo.reserverPlace(passageId);
    await rafraichir();
    return id;
  }

  /// Cancels [reservationId]. Throws [FileAttenteException].
  Future<void> annuler(String reservationId) async {
    await _repo.annulerReservation(reservationId);
    _appliquer({
      'id': reservationId,
      'etat': EtatReservation.annulee.value,
      'date_annulation': DateTime.now().toUtc().toIso8601String(),
    });
    unawaited(rafraichir());
  }

  Future<void> _boucle() async {
    do {
      _encore = false;
      try {
        final items = await _repo.mesReservations();
        if (!ref.mounted) return;
        final data = MesReservations(items: items);
        state = AsyncData(data);
        _memoriser(data);
        _surveillerExpiration(data);
      } on FileAttenteException catch (e, st) {
        if (!ref.mounted) return;
        if (state.value == null) state = AsyncError(e, st);
      }
    } while (_encore && ref.mounted);
  }

  void _onSignal(LigneSignal signal) {
    if (!ref.mounted) return;
    switch (signal) {
      case LigneConnectee():
        unawaited(rafraichir()); // events may have been missed meanwhile
      case ReservationModifiee(:final row):
        _appliquer(row);
        unawaited(rafraichir());
      case LigneVivante() || LigneDeconnectee() || PassageModifie():
        return;
    }
  }

  /// A change of one of my reservations, applied before the refetch.
  void _appliquer(Map<String, dynamic> change) {
    final v = state.value;
    final id = change['id'];
    if (v == null || id is! String) return;
    final i = v.items.indexWhere((r) => r.id == id);
    if (i < 0) return; // a new reservation: the refetch brings it
    final items = [...v.items];
    try {
      items[i] = items[i].avecChangement(change);
    } on FormatException {
      return;
    }
    final data = v.avec(items);
    state = AsyncData(data);
    _memoriser(data);
  }

  /// Refetch at expiry (a missed event), then every
  /// [verificationExpiration] until the cron job has expired it.
  void _surveillerExpiration(MesReservations data) {
    _expiration?.cancel();
    final r = data.enCours;
    if (r == null) return;
    final left = r.resteAvant(DateTime.now());
    _expiration = Timer(
      left == Duration.zero ? verificationExpiration : left,
      () => unawaited(rafraichir()),
    );
  }

  void _memoriser(MesReservations data) {
    final key = _cacheKey;
    if (key == null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final r = data.enCours;
    if (r == null) {
      unawaited(prefs.remove(key));
    } else {
      unawaited(prefs.setString(key, jsonEncode(r.row)));
    }
  }

  Reservation? _lireCache() {
    final key = _cacheKey;
    if (key == null) return null;
    final raw = ref.read(sharedPreferencesProvider).getString(key);
    if (raw == null) return null;
    try {
      return Reservation.fromRow(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }
}

/// Kept alive by the voyageur shell while signed in as a voyageur.
final mesReservationsProvider =
    AsyncNotifierProvider.autoDispose<MesReservationsNotifier, MesReservations>(
      MesReservationsNotifier.new,
      retry: (_, _) => null,
    );

/// "mm:ss" of a countdown.
String minutesSecondes(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
