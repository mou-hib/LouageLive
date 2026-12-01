import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../logic/reservations.dart';

/// Voyageur bottom navigation: Accueil, Réservations, Profil. Each tab
/// keeps its own stack; B3 to B6 open above the bar.
class VoyageurShell extends ConsumerWidget {
  const VoyageurShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // My reservations stay live for the whole voyageur session (B4, B6,
    // B7 read them), without rebuilding the shell.
    ref.listen(mesReservationsProvider, (_, _) {});
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(top: BorderSide(color: c.border)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          backgroundColor: c.surfaceRaised,
          indicatorColor: c.neutralTint,
          surfaceTintColor: const Color(0x00000000),
          elevation: 0,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.navAccueil,
            ),
            NavigationDestination(
              icon: const Icon(Icons.confirmation_number_outlined),
              selectedIcon: const Icon(Icons.confirmation_number),
              label: l10n.navReservations,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.navProfil,
            ),
          ],
        ),
      ),
    );
  }
}
