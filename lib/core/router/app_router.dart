import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/admin/presentation/admin_home_screen.dart';
import '../../features/agent/presentation/agent_home_screen.dart';
import '../../features/agent/presentation/agent_placeholder_screen.dart';
import '../../features/agent/presentation/corriger_places_screen.dart';
import '../../features/auth/data/user_role.dart';
import '../../features/auth/logic/auth_providers.dart';
import '../../features/auth/presentation/change_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_error_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/chauffeur/presentation/c7_mes_departs_screen.dart';
import '../../features/chauffeur/presentation/chauffeur_home_screen.dart';
import '../../features/chauffeur/presentation/scan_reservation_screen.dart';
import '../../features/chauffeur/presentation/scanner_screen.dart';
import '../../features/voyageur/presentation/confirmer_screen.dart';
import '../../features/voyageur/presentation/departs_screen.dart';
import '../../features/voyageur/presentation/file_ligne_screen.dart';
import '../../features/voyageur/presentation/mes_reservations_screen.dart';
import '../../features/voyageur/presentation/ticket_screen.dart';
import '../../features/voyageur/presentation/voyageur_home_screen.dart';
import '../../features/voyageur/presentation/voyageur_profil_screen.dart';
import '../../features/voyageur/presentation/voyageur_shell.dart';
import '../../features/voyageur/presentation/widgets/voyageur_widgets.dart';
import '../dev/dev_gallery_screen.dart';

abstract final class AppRoutes {
  static const splash = '/chargement';
  static const login = '/login';
  static const signUp = '/inscription';
  static const profileError = '/erreur-profil';

  /// A8 — forced password change (temporary password set by the admin).
  static const changePassword = '/changer-mdp';
  static const chauffeurScanner = '/chauffeur/scanner';

  /// C7 "Mes départs" (from C1), C5 "Scanner une réservation" (from C4 / C6).
  static const chauffeurDeparts = '/chauffeur/departs';
  static const chauffeurScanReservation = '/chauffeur/scanner-reservation';

  /// Voyageur tabs (bottom navigation): B2 Accueil, B7 Réservations, Profil.
  static const voyageurHome = '/voyageur';
  static const voyageurReservations = '/voyageur/reservations';
  static const voyageurProfil = '/voyageur/profil';

  /// Placeholder (bell of B2).
  static const voyageurNotifications = '/voyageur/notifications';

  /// B3 — departures of a station, optionally towards one city.
  static String voyageurDeparts(String stationId, {String? vers}) => Uri(
    path: '/voyageur/departs/$stationId',
    queryParameters: vers == null ? null : {'vers': vers},
  ).toString();

  /// B4 — one line's queue.
  static String voyageurLigne(String ligneId) => '/voyageur/ligne/$ligneId';

  /// B5 — confirm a seat in the head louage of a line.
  static String voyageurReserver(String ligneId) =>
      '/voyageur/ligne/$ligneId/reserver';

  /// B6 — ticket of a reservation (B8 once expired / cancelled).
  static String voyageurTicket(String reservationId) =>
      '/voyageur/ticket/$reservationId';

  /// D2 — correct the seats of the head louage [passageId].
  static String agentCorriger(String passageId) => '/agent/corriger/$passageId';

  /// Placeholders: D4 add a louage to the queue, D5 new chauffeur.
  static const agentAjouter = '/agent/ajouter';
  static const agentNouveauChauffeur = '/agent/nouveau-chauffeur';

  /// Widget gallery, registered in debug builds only.
  static const devGallery = '/dev/gallery';
}

/// Redirect rules (BNF-6, UI side only — RLS is the real protection):
/// - session/role loading → splash
/// - not signed in → /login, or /inscription (only reachable signed out)
/// - signed in → the home of the user's role (and its sub-pages, e.g.
///   /chauffeur/scanner), and only that one.
/// - signed in with [mustChangePassword] (profils.doit_changer_mdp) →
///   /changer-mdp before any role home; nothing else is reachable.
/// - profile not loadable → error screen (never a default role). A
///   signed-in status without a role is treated the same way.
String? redirectFor(
  AuthStatus status,
  UserRole? role,
  String location, {
  bool mustChangePassword = false,
}) {
  if (status == AuthStatus.signedOut && location == AppRoutes.signUp) {
    return null;
  }
  final target = switch (status) {
    AuthStatus.loading => AppRoutes.splash,
    AuthStatus.signedOut => AppRoutes.login,
    AuthStatus.profileError => AppRoutes.profileError,
    AuthStatus.signedIn => switch (role) {
      null => AppRoutes.profileError,
      _ when mustChangePassword => AppRoutes.changePassword,
      final role => role.homePath,
    },
  };
  final allowed = location == target || location.startsWith('$target/');
  return allowed ? null : target;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(authSessionProvider);
  // B3 / B4 / placeholders open above the voyageur bottom bar.
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) =>
        kDebugMode && state.matchedLocation == AppRoutes.devGallery
        ? null
        : redirectFor(
            session.status,
            session.role,
            state.matchedLocation,
            mustChangePassword: session.mustChangePassword,
          ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileError,
        builder: (context, state) => const ProfileErrorScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => VoyageurShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: UserRole.voyageur.homePath,
                builder: (context, state) => const VoyageurHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'notifications',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => VoyageurPlaceholderScreen(
                      title: (l10n) => l10n.notifications,
                      icon: Icons.notifications_none,
                    ),
                  ),
                  GoRoute(
                    path: 'departs/:stationId',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => DepartsScreen(
                      stationId: state.pathParameters['stationId']!,
                      vers: state.uri.queryParameters['vers'],
                    ),
                  ),
                  GoRoute(
                    path: 'ticket/:reservationId',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => TicketScreen(
                      reservationId: state.pathParameters['reservationId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'ligne/:ligneId',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => FileLigneScreen(
                      ligneId: state.pathParameters['ligneId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'reserver',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => ConfirmerScreen(
                          ligneId: state.pathParameters['ligneId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.voyageurReservations,
                builder: (context, state) => const MesReservationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.voyageurProfil,
                builder: (context, state) => const VoyageurProfilScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: UserRole.chauffeur.homePath,
        builder: (context, state) => const ChauffeurHomeScreen(),
        routes: [
          GoRoute(
            path: 'scanner',
            builder: (context, state) => const ScannerScreen(),
          ),
          GoRoute(
            path: 'departs',
            builder: (context, state) => const MesDepartsScreen(),
          ),
          GoRoute(
            path: 'scanner-reservation',
            builder: (context, state) => const ScanReservationScreen(),
          ),
        ],
      ),
      GoRoute(
        path: UserRole.agent.homePath,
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
      GoRoute(
        path: UserRole.admin.homePath,
        builder: (context, state) => const AdminHomeScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devGallery,
          builder: (context, state) => const DevGalleryScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
