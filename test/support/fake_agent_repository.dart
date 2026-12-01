import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:louage_live/core/l10n/app_localizations_delegates.dart';
import 'package:louage_live/core/l10n/locale_provider.dart';
import 'package:louage_live/core/network/connectivity.dart';
import 'package:louage_live/core/router/app_router.dart';
import 'package:louage_live/core/theme/app_theme.dart';
import 'package:louage_live/features/agent/data/agent_models.dart';
import 'package:louage_live/features/agent/data/agent_repository.dart';
import 'package:louage_live/features/agent/logic/agent_providers.dart';
import 'package:louage_live/features/agent/presentation/agent_home_screen.dart';
import 'package:louage_live/features/agent/presentation/agent_placeholder_screen.dart';
import 'package:louage_live/features/agent/presentation/corriger_places_screen.dart';
import 'package:louage_live/features/chauffeur/data/file_error.dart';
import 'package:louage_live/features/chauffeur/data/passage.dart';
import 'package:louage_live/features/chauffeur/data/reservation_passage.dart';
import 'package:louage_live/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AgentRepository without Supabase. The RPCs apply their effect to the
/// public fields like the database would, so a refetch shows the result.
class FakeAgentRepository implements AgentRepository {
  FakeAgentRepository({
    this.ligne = testAgentLigne,
    List<AgentFileEntree>? file,
    this.reservationsTete = const [],
    this.reservationsActivesCount,
    this.departs = 0,
  }) : file = file ?? agentFile();

  AgentLigne? ligne;
  List<AgentFileEntree> file;
  List<ReservationPassage> reservationsTete;

  /// Defaults to the head's active reservations.
  int? reservationsActivesCount;
  int departs;

  /// When set, every read fails with it.
  FileError? error;

  final signals = StreamController<FileSignal>.broadcast();
  final ecouterKeys = <String>[];
  int loads = 0;

  final autoriserCalls = <String>[];
  final corrigerCalls = <(String, int)>[];
  final retirerCalls = <String>[];
  FileError? rpcError;

  void _maybeFail() {
    if (error case final e?) throw FileAttenteException(e);
  }

  void _rpcFail() {
    if (rpcError case final e?) throw FileAttenteException(e);
  }

  @override
  Future<AgentLigne?> maLigne() async {
    loads++;
    _maybeFail();
    return ligne;
  }

  @override
  Future<List<AgentFileEntree>> fileDeLigne(String ligneId) async {
    _maybeFail();
    return file;
  }

  @override
  Future<int> reservationsActives(String ligneId) async {
    _maybeFail();
    return reservationsActivesCount ?? reservationsTete.length;
  }

  @override
  Future<int> departsDepuis(String ligneId, DateTime depuis) async {
    _maybeFail();
    return departs;
  }

  @override
  Future<List<ReservationPassage>> reservationsDuPassage(
    String passageId,
  ) async {
    _maybeFail();
    return reservationsTete;
  }

  /// Head leaves, pending reservations cancelled, the next one moves up.
  void _teteSort() {
    final reste = file.skip(1).toList();
    file = [
      for (final (i, e) in reste.indexed)
        agentEntree(
          id: e.passageId,
          plate: e.immatriculation,
          rang: i + 1,
          etat: i == 0 ? EtatPassage.enRemplissage : e.etat,
          places: e.placesOccupees,
          prenom: e.chauffeurPrenom,
          nom: e.chauffeurNom,
        ),
    ];
    reservationsTete = const [];
    reservationsActivesCount = null;
  }

  @override
  Future<void> autoriserDepart(String passageId) async {
    autoriserCalls.add(passageId);
    _rpcFail();
    _teteSort();
    departs++;
  }

  @override
  Future<void> corrigerPlaces(String passageId, int places) async {
    corrigerCalls.add((passageId, places));
    _rpcFail();
    file = [
      for (final e in file)
        e.passageId == passageId
            ? agentEntree(
                id: e.passageId,
                plate: e.immatriculation,
                rang: e.rang,
                etat: places == e.capacite
                    ? EtatPassage.complet
                    : EtatPassage.enRemplissage,
                places: places,
                prenom: e.chauffeurPrenom,
                nom: e.chauffeurNom,
              )
            : e,
    ];
  }

  @override
  Future<void> retirerLouage(String passageId) async {
    retirerCalls.add(passageId);
    _rpcFail();
    if (file.firstOrNull?.passageId == passageId) {
      _teteSort();
      return;
    }
    final reste = file.where((e) => e.passageId != passageId).toList();
    file = [
      for (final (i, e) in reste.indexed)
        agentEntree(
          id: e.passageId,
          plate: e.immatriculation,
          rang: i + 1,
          etat: e.etat,
          places: e.placesOccupees,
          prenom: e.chauffeurPrenom,
          nom: e.chauffeurNom,
        ),
    ];
  }

  @override
  Stream<FileSignal> ecouter({required String ligneId, String? tetePassageId}) {
    ecouterKeys.add('$ligneId|$tetePassageId');
    return signals.stream;
  }
}

const testAgentLigne = AgentLigne(
  ligneId: 'g1',
  stationNom: 'Station Moncef Bey',
  stationVille: 'Tunis',
  villeArrivee: 'Sousse',
  prenom: 'Anis',
  nom: 'Gharbi',
);

AgentFileEntree agentEntree({
  required String id,
  required String plate,
  required int rang,
  EtatPassage etat = EtatPassage.enAttente,
  int places = 0,
  String? prenom,
  String? nom,
}) => AgentFileEntree(
  passageId: id,
  louageId: 'louage-$id',
  immatriculation: plate,
  etat: etat,
  placesOccupees: places,
  capacite: 8,
  rang: rang,
  heureEntree: DateTime(2026, 12, 1, 7, 40 + rang),
).withChauffeur(prenom, nom);

/// Head p1 (101 TU 1001, Karim Saïdi) in [teteEtat] with [places], then
/// p2 (102 TU 1002, Nabil Hammami) and p3 (103 TU 1003, no account).
List<AgentFileEntree> agentFile({
  EtatPassage teteEtat = EtatPassage.enRemplissage,
  int places = 5,
}) => [
  agentEntree(
    id: 'p1',
    plate: '101 TU 1001',
    rang: 1,
    etat: teteEtat,
    places: places,
    prenom: 'Karim',
    nom: 'Saïdi',
  ),
  agentEntree(
    id: 'p2',
    plate: '102 TU 1002',
    rang: 2,
    prenom: 'Nabil',
    nom: 'Hammami',
  ),
  agentEntree(id: 'p3', plate: '103 TU 1003', rang: 3),
];

/// A reservation of the head, expiring at [expiration].
ReservationPassage agentResa({
  String id = 'r1',
  bool scannee = false,
  required DateTime expiration,
  String? prenom = 'Mouhib',
  String? initiale = 'M',
}) => ReservationPassage(
  id: id,
  scannee: scannee,
  expiration: expiration,
  prenom: prenom,
  initiale: initiale,
);

/// Head full (8/8) with one reservation of Mouhib M. not scanned yet.
FakeAgentRepository agentBloque(DateTime expiration) => FakeAgentRepository(
  file: agentFile(teteEtat: EtatPassage.complet, places: 8),
  reservationsTete: [agentResa(expiration: expiration)],
);

/// Pumps the agent's screens behind a GoRouter shaped like the app's
/// (`/agent`, `/agent/corriger/:id`, placeholders).
Future<ProviderContainer> pumpAgent(
  WidgetTester tester,
  FakeAgentRepository repo, {
  Locale locale = const Locale('fr'),
  bool online = true,
  bool dark = false,
  String initial = '/agent',
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      agentRepositoryProvider.overrideWithValue(repo),
      isOnlineProvider.overrideWith((ref) => Stream.value(online)),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/agent',
        builder: (context, state) => const AgentHomeScreen(),
        routes: [
          GoRoute(
            path: 'corriger/:passageId',
            builder: (context, state) => CorrigerPlacesScreen(
              passageId: state.pathParameters['passageId']!,
            ),
          ),
          GoRoute(
            path: 'ajouter',
            builder: (context, state) => AgentPlaceholderScreen(
              title: (l10n) => l10n.agentAjouterLouage,
              icon: Icons.add_road,
            ),
          ),
          GoRoute(
            path: 'nouveau-chauffeur',
            builder: (context, state) => AgentPlaceholderScreen(
              title: (l10n) => l10n.agentNouveauChauffeur,
              icon: Icons.person_add_alt,
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  // Same paths as the app's router.
  expect(AppRoutes.agentCorriger('x'), '/agent/corriger/x');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
