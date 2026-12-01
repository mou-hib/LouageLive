import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/ll_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../logic/lignes_live.dart';
import '../logic/voyageur_providers.dart';
import 'widgets/ligne_cards.dart';
import 'widgets/recherche_card.dart';
import 'widgets/voyageur_widgets.dart';

/// B2 — Accueil: greeting, search (DE / VERS), and "Mes lignes" live.
class VoyageurHomeScreen extends ConsumerWidget {
  const VoyageurHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final prenom = ref.watch(voyageurPrenomProvider).value;
    final recentes = ref.watch(lignesRecentesProvider);
    final cle = cleLignes(recentes);
    final erreur = recentes.isEmpty
        ? null
        : ref.watch(
            lignesLiveProvider(cle).select((s) => s.hasValue ? null : s.error),
          );
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.appTitle,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: LLSpace.s16),
          child: Center(child: LLLogo()),
        ),
        trailing: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: l10n.notifications,
            onPressed: () => context.push(AppRoutes.voyageurNotifications),
          ),
          const SizedBox(width: LLSpace.s4),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VoyageurOfflineBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(stationsProvider);
                  if (recentes.isNotEmpty) {
                    await ref
                        .read(lignesLiveProvider(cle).notifier)
                        .rafraichir();
                  }
                },
                child: ListView(
                  padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                  children: [
                    Text(
                      prenom == null
                          ? l10n.voyageurGreetingNoName
                          : l10n.voyageurGreeting(prenom),
                      style: LLText.title1.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: LLSpace.s16),
                    const RechercheCard(),
                    const SizedBox(height: LLSpace.s32),
                    SectionTitle(
                      l10n.myLines,
                      trailing: recentes.isEmpty
                          ? null
                          : LignesLiveBadge(cle: cle),
                    ),
                    const SizedBox(height: LLSpace.s12),
                    if (recentes.isEmpty)
                      Text(
                        l10n.myLinesEmpty,
                        style: LLText.body.copyWith(color: c.inkMuted),
                      )
                    else if (erreur != null) ...[
                      Text(
                        fileErrorMessage(l10n, fileErrorOf(erreur)),
                        style: LLText.body.copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: LLSpace.s8),
                      LLButton(
                        variant: LLButtonVariant.outline,
                        label: l10n.retry,
                        onPressed: () =>
                            ref.invalidate(lignesLiveProvider(cle)),
                      ),
                    ] else
                      for (final id in recentes) ...[
                        LigneMiniCard(key: ValueKey(id), cle: cle, ligneId: id),
                        const SizedBox(height: LLSpace.s8),
                      ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
