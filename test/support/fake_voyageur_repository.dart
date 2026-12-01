import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:louage_live/core/device/screen_brightness_service.dart';
import 'package:louage_live/core/l10n/app_localizations_delegates.dart';
import 'package:louage_live/core/l10n/locale_provider.dart';
import 'package:louage_live/core/network/connectivity.dart';
import 'package:louage_live/core/router/app_router.dart';
import 'package:louage_live/core/theme/app_theme.dart';
import 'package:louage_live/features/auth/logic/auth_providers.dart';
import 'package:louage_live/features/chauffeur/data/file_error.dart';
import 'package:louage_live/features/voyageur/data/reservation.dart';
import 'package:louage_live/features/voyageur/data/voyageur_models.dart';
import 'package:louage_live/features/voyageur/data/voyageur_repository.dart';
import 'package:louage_live/features/voyageur/logic/voyageur_providers.dart';
import 'package:louage_live/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, PostgresChangeEvent;

import 'fake_auth_repository.dart';

/// VoyageurRepository without Supabase. Tests drive Realtime through
/// [signals] and the database through the public fields.
class FakeVoyageurRepository implements VoyageurRepository {
  FakeVoyageurRepository({
    List<StationInfo>? stations,
    List<LigneInfo>? lignes,
    List<LouageEnFile>? file,
    List<Remplissage>? historique,
  }) : stationsList = stations ?? testStations,
       lignesList = lignes ?? testLignes,
       file = file ?? testFileSousse(),
       historique = historique ?? testHistorique();

  List<StationInfo> stationsList;
  List<LigneInfo> lignesList;
  List<LouageEnFile> file;
  List<Remplissage> historique;

  /// When set, every read fails with it.
  FileError? error;

  /// When set, `files` waits for it (loading / in-flight fetch tests).
  Completer<void>? filesGate;

  int filesCalls = 0;
  final signals = StreamController<LigneSignal>.broadcast();

  /// My reservations, newest first.
  List<Reservation> reservations = [];
  int dureeMin = 20;

  /// When set, `reserver_place` / `annuler_reservation` fail with it.
  FileError? reserverError;
  FileError? annulerError;
  final reserverCalls = <String>[];
  final annulerCalls = <String>[];
  int mesReservationsCalls = 0;

  /// Realtime of my reservations.
  final reservationSignals = StreamController<LigneSignal>.broadcast();

  /// A Realtime change of reservation [id] (e.g. scanned, expired).
  void changerReservation(String id, EtatReservation etat) {
    final i = reservations.indexWhere((r) => r.id == id);
    final now = DateTime.now().toUtc().toIso8601String();
    final change = {
      'id': id,
      'etat': etat.value,
      if (etat == EtatReservation.confirmee) 'date_confirmation': now,
      if (etat == EtatReservation.annulee) 'date_annulation': now,
    };
    reservations[i] = reservations[i].avecChangement(change);
    reservationSignals.add(ReservationModifiee(row: change));
  }

  final ecouterCalls = <List<String>>[];

  void _maybeFail() {
    if (error case final e?) throw FileAttenteException(e);
  }

  /// A Realtime UPDATE of passage [id] (row as Supabase sends it).
  void update(LouageEnFile l, {String? etat, int? places}) => signals.add(
    PassageModifie(
      type: PostgresChangeEvent.update,
      row: {
        'id': l.passageId,
        'ligne_id': l.ligneId,
        'etat': etat ?? l.etat,
        'places_occupees': places ?? l.placesOccupees,
        'capacite': l.capacite,
        'heure_debut_remplissage': l.heureDebutRemplissage
            ?.toUtc()
            .toIso8601String(),
      },
      commitTimestamp: DateTime.now(),
    ),
  );

  @override
  String? get monId => 'u1';

  @override
  String? get monEmail => 'voyageur2@louage.test';

  @override
  Future<String?> monPrenom() async => 'Amira';

  @override
  Future<List<StationInfo>> stations() async {
    _maybeFail();
    return stationsList;
  }

  @override
  Future<List<LigneInfo>> lignesDeStation(String stationId) async {
    _maybeFail();
    return [
      for (final l in lignesList)
        if (l.stationId == stationId) l,
    ];
  }

  @override
  Future<List<LigneInfo>> lignes(List<String> ids) async {
    _maybeFail();
    return [
      for (final l in lignesList)
        if (ids.contains(l.id)) l,
    ];
  }

  @override
  Future<List<LouageEnFile>> files(List<String> ligneIds) async {
    filesCalls++;
    final snapshot = [
      for (final l in file)
        if (ligneIds.contains(l.ligneId)) l,
    ];
    if (filesGate case final gate?) await gate.future;
    _maybeFail();
    return snapshot;
  }

  @override
  Future<List<Remplissage>> remplissages(
    List<String> ligneIds,
    DateTime depuis,
  ) async {
    _maybeFail();
    return [
      for (final r in historique)
        if (ligneIds.contains(r.ligneId)) r,
    ];
  }

  @override
  Future<int> dureeReservationMin() async {
    _maybeFail();
    return dureeMin;
  }

  @override
  Future<List<Reservation>> mesReservations({int limit = 30}) async {
    mesReservationsCalls++;
    _maybeFail();
    return [...reservations];
  }

  @override
  Future<String> reserverPlace(String passageId) async {
    reserverCalls.add(passageId);
    if (reserverError case final e?) throw FileAttenteException(e);
    final r = testReservation(id: 'r${reserverCalls.length}');
    reservations = [r, ...reservations];
    return r.id;
  }

  @override
  Future<void> annulerReservation(String reservationId) async {
    annulerCalls.add(reservationId);
    if (annulerError case final e?) throw FileAttenteException(e);
    final i = reservations.indexWhere((r) => r.id == reservationId);
    reservations[i] = reservations[i].avecChangement({
      'etat': 'ANNULEE',
      'date_annulation': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Stream<LigneSignal> ecouterReservations(String voyageurId) =>
      reservationSignals.stream;

  @override
  Stream<LigneSignal> ecouterLignes(List<String> ligneIds) {
    ecouterCalls.add(ligneIds);
    return signals.stream;
  }
}

const testStations = [
  StationInfo(
    id: 's2',
    nom: 'Station Sousse',
    ville: 'Sousse',
    destinations: ['Tunis'],
  ),
  StationInfo(
    id: 's1',
    nom: 'Station Moncef Bey',
    ville: 'Tunis',
    destinations: ['Nabeul', 'Sfax', 'Sousse'],
  ),
];

const ligneSousse = LigneInfo(
  id: 'g1',
  stationId: 's1',
  stationNom: 'Station Moncef Bey',
  villeDepart: 'Tunis',
  villeArrivee: 'Sousse',
  tarif: 12,
);

const testLignes = [
  LigneInfo(
    id: 'g3',
    stationId: 's1',
    stationNom: 'Station Moncef Bey',
    villeDepart: 'Tunis',
    villeArrivee: 'Nabeul',
    tarif: 6,
  ),
  LigneInfo(
    id: 'g2',
    stationId: 's1',
    stationNom: 'Station Moncef Bey',
    villeDepart: 'Tunis',
    villeArrivee: 'Sfax',
    tarif: 20,
  ),
  ligneSousse,
  LigneInfo(
    id: 'g4',
    stationId: 's2',
    stationNom: 'Station Sousse',
    villeDepart: 'Sousse',
    villeArrivee: 'Tunis',
    tarif: 12,
  ),
];

/// Tunis → Sousse: head 101 TU 1001 filling ([places]/8, started 10 min
/// ago), then 102 and 103 waiting. Sfax has one louage (7/8, no filling
/// time known: no ETA), Nabeul none.
List<LouageEnFile> testFileSousse({
  int places = 5,
  String etat = 'EN_REMPLISSAGE',
  bool avecDebut = true,
}) {
  final debut = avecDebut
      ? DateTime.now().subtract(const Duration(minutes: 10))
      : null;
  return [
    LouageEnFile(
      passageId: 'p1',
      ligneId: 'g1',
      immatriculation: '101 TU 1001',
      etat: etat,
      placesOccupees: places,
      capacite: 8,
      rang: 1,
      heureDebutRemplissage: debut,
    ),
    const LouageEnFile(
      passageId: 'p2',
      ligneId: 'g1',
      immatriculation: '102 TU 1002',
      etat: 'EN_ATTENTE',
      placesOccupees: 0,
      capacite: 8,
      rang: 2,
    ),
    const LouageEnFile(
      passageId: 'p3',
      ligneId: 'g1',
      immatriculation: '103 TU 1003',
      etat: 'EN_ATTENTE',
      placesOccupees: 0,
      capacite: 8,
      rang: 3,
    ),
    LouageEnFile(
      passageId: 'p4',
      ligneId: 'g2',
      immatriculation: '104 TU 1004',
      etat: 'EN_REMPLISSAGE',
      placesOccupees: 7,
      capacite: 8,
      rang: 1,
    ),
  ];
}

/// A louage of Tunis → Sousse that filled 8 seats between 25 and 15 min
/// ago, plus the current head (5 seats in 10 min): 13 seats / 20 min.
List<Remplissage> testHistorique() {
  final now = DateTime.now();
  return [
    Remplissage(
      passageId: 'p0',
      ligneId: 'g1',
      debut: now.subtract(const Duration(minutes: 25)),
      fin: now.subtract(const Duration(minutes: 15)),
      places: 8,
    ),
    Remplissage(
      passageId: 'p1',
      ligneId: 'g1',
      debut: now.subtract(const Duration(minutes: 10)),
      places: 5,
    ),
  ];
}

/// A reservation of 101 TU 1001 on Tunis → Sousse.
Reservation testReservation({
  String id = 'r1',
  EtatReservation etat = EtatReservation.enAttente,
  Duration expireDans = const Duration(minutes: 18),
  DateTime? creation,
}) {
  final now = DateTime.now();
  return Reservation.fromRow({
    'id': id,
    'code_qr': 'qr-$id',
    'etat': etat.value,
    'date_creation': (creation ?? now.subtract(const Duration(minutes: 2)))
        .toUtc()
        .toIso8601String(),
    'date_expiration': now.add(expireDans).toUtc().toIso8601String(),
    'date_confirmation': null,
    'date_annulation': etat == EtatReservation.annulee
        ? now.toUtc().toIso8601String()
        : null,
    'passage_id': 'p1',
    'passages': {
      'ligne_id': 'g1',
      'louages': {'immatriculation': '101 TU 1001'},
      'lignes': {
        'ville_arrivee': 'Sousse',
        'tarif': 12,
        'stations': {'nom': 'Station Moncef Bey', 'ville': 'Tunis'},
      },
    },
  });
}

/// Records brightness calls instead of touching the screen.
class FakeBrightness implements ScreenBrightnessService {
  final calls = <String>[];

  @override
  Future<void> max() async => calls.add('max');

  @override
  Future<void> restore() async => calls.add('restore');
}

/// The real app (router, auth redirect) signed in as a voyageur, at
/// [location]. Animations are off (the live dot would never settle).
Future<ProviderContainer> pumpVoyageurApp(
  WidgetTester tester,
  FakeVoyageurRepository repo, {
  String location = '/voyageur',
  Locale locale = const Locale('fr'),
  bool online = true,
  Map<String, Object> prefs = const {},
  FakeBrightness? brightness,
  Size phone = const Size(360, 800),
  bool dark = false,
}) async {
  // A phone, not the 800×600 test default (lists build what is visible).
  tester.view.physicalSize = phone * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'locale': locale.languageCode,
    ...prefs,
  });
  final sp = await SharedPreferences.getInstance();
  final auth = FakeAuthRepository();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      authRepositoryProvider.overrideWithValue(auth),
      voyageurRepositoryProvider.overrideWithValue(repo),
      isOnlineProvider.overrideWith((ref) => Stream.value(online)),
      screenBrightnessProvider.overrideWithValue(
        brightness ?? FakeBrightness(),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          locale: ref.watch(localeProvider),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          routerConfig: ref.watch(appRouterProvider),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      ),
    ),
  );
  auth.emit(AuthChangeEvent.initialSession);
  await tester.pumpAndSettle();
  if (location != '/voyageur') {
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }
  return container;
}

/// Current location of the app router.
String locationOf(ProviderContainer c) => c
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .uri
    .toString();

extension GoRouterTest on ProviderContainer {
  GoRouter get router => read(appRouterProvider);
}
