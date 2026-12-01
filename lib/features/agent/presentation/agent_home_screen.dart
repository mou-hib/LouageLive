import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/live_badge.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/ll_skeleton.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/logic/auth_providers.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../data/agent_models.dart';
import '../logic/agent_providers.dart';
import 'autoriser_depart_sheet.dart';
import 'retirer_louage_sheet.dart';
import 'widgets/agent_widgets.dart';

/// D1 — "File de ma ligne": the station agent's board. Live queue of their
/// line, today's figures, the blocked-departure alert, and the actions on
/// each louage. No bottom tab bar.
class AgentHomeScreen extends ConsumerWidget {
  const AgentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(agentAccueilProvider);
    return switch (async) {
      AsyncValue(value: final accueil?) when accueil.ligne == null => _Simple(
        child: StatusView(
          key: const ValueKey('agent-aucune-ligne'),
          icon: Icons.alt_route,
          title: l10n.agentAucuneLigneTitre,
          message: l10n.agentAucuneLigneTexte,
          primary: LLButton(
            variant: LLButtonVariant.outline,
            icon: Icons.logout,
            label: l10n.logout,
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ),
      ),
      AsyncValue(value: final accueil?) => _Tableau(accueil: accueil),
      AsyncValue(error: final error?) => _Simple(
        child: StatusView(
          key: const ValueKey('agent-erreur'),
          icon: Icons.cloud_off,
          tone: StatusTone.error,
          title: fileErrorMessage(l10n, fileErrorOf(error), agent: true),
          primary: LLButton(
            label: l10n.retry,
            onPressed: () => ref.invalidate(agentAccueilProvider),
          ),
          secondary: LLButton(
            variant: LLButtonVariant.text,
            label: l10n.logout,
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ),
      ),
      _ => const _Simple(child: _Chargement()),
    };
  }
}

/// Loading, error and "no line" states: plain app bar.
class _Simple extends StatelessWidget {
  const _Simple({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: LLAppBar(title: AppLocalizations.of(context).agentHomeTitle),
    body: SafeArea(child: child),
  );
}

class _Chargement extends StatelessWidget {
  const _Chargement();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsetsDirectional.all(LLSpace.s16),
    children: [
      const LLSkeleton(height: LLSize.buttonHDriver),
      const SizedBox(height: LLSpace.s24),
      for (var i = 0; i < 3; i++) ...[
        const LLSkeleton(height: LLSize.buttonH, radius: LLRadius.md),
        const SizedBox(height: LLSpace.s8),
      ],
    ],
  );
}

class _Tableau extends ConsumerWidget {
  const _Tableau({required this.accueil});

  final AgentAccueil accueil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final ligne = accueil.ligne!;
    final online = ref.isOnline;
    final tete = accueil.tete;
    final aScanner = accueil.aScanner;
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.ligneLabel(ligne.stationVille, ligne.villeArrivee),
        subtitle: l10n.agentSousTitre(ligne.stationNom),
        board: true,
        trailing: [
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.3,
              ),
              child: AutoLiveBadge(
                online: online,
                subscribed: accueil.abonne,
                lastSign: accueil.dernierSigne,
                staleAfter: agentLiveStaleAfter,
              ),
            ),
          ),
          AgentAvatarButton(ligne: ligne),
          const SizedBox(width: LLSpace.s4),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!online)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LLSpace.s16,
                  LLSpace.s8,
                  LLSpace.s16,
                  0,
                ),
                child: LLBanner(
                  kind: LLBannerKind.offline,
                  message: l10n.chauffeurOfflineBanner,
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(agentAccueilProvider.notifier).rafraichir(),
                child: ListView(
                  padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: AgentFigure(
                              value: accueil.file.length,
                              label: l10n.agentFigLouages(accueil.file.length),
                              valueKey: const ValueKey('agent-fig-louages'),
                            ),
                          ),
                          const SizedBox(width: LLSpace.s8),
                          Expanded(
                            child: AgentFigure(
                              value: accueil.reservationsActives,
                              label: l10n.agentFigReservations(
                                accueil.reservationsActives,
                              ),
                              valueKey: const ValueKey(
                                'agent-fig-reservations',
                              ),
                            ),
                          ),
                          const SizedBox(width: LLSpace.s8),
                          Expanded(
                            child: AgentFigure(
                              value: accueil.departsAujourdhui,
                              label: l10n.agentFigDeparts(
                                accueil.departsAujourdhui,
                              ),
                              valueKey: const ValueKey('agent-fig-departs'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (accueil.departBloque && tete != null) ...[
                      const SizedBox(height: LLSpace.s16),
                      DepartBloqueAlerte(
                        plate: tete.immatriculation,
                        nonScannees: aScanner.length,
                        expiration: aScanner
                            .map((r) => r.expiration)
                            .reduce((a, b) => a.isAfter(b) ? a : b),
                        onAutoriser: online
                            ? () =>
                                  ouvrirAutoriserDepart(context, tete.passageId)
                            : null,
                      ),
                    ],
                    const SizedBox(height: LLSpace.s24),
                    Text(
                      l10n.queueTitle,
                      style: LLText.title3.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: LLSpace.s12),
                    if (accueil.file.isEmpty)
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: LLSpace.s16,
                        ),
                        child: Text(
                          l10n.agentFileVide,
                          key: const ValueKey('agent-file-vide'),
                          style: LLText.bodyLg.copyWith(color: c.inkMuted),
                        ),
                      ),
                    for (final e in accueil.file) ...[
                      AgentQueueRow(
                        entree: e,
                        onActions: online ? () => _actions(context, e) : null,
                      ),
                      const SizedBox(height: LLSpace.s8),
                    ],
                    const SizedBox(height: LLSpace.s16),
                    LLButton(
                      key: const ValueKey('agent-ajouter-louage'),
                      icon: Icons.add,
                      label: l10n.agentAjouterLouage,
                      onPressed: () => context.push(AppRoutes.agentAjouter),
                    ),
                    const SizedBox(height: LLSpace.s8),
                    LLButton(
                      key: const ValueKey('agent-nouveau-chauffeur'),
                      variant: LLButtonVariant.text,
                      icon: Icons.person_add_alt,
                      label: l10n.agentNouveauChauffeur,
                      onPressed: () =>
                          context.push(AppRoutes.agentNouveauChauffeur),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ⋮ of a row: "Corriger les places" (head only), "Retirer de la file".
  Future<void> _actions(BuildContext context, AgentFileEntree e) async {
    final action = await showModalBottomSheet<_Action>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final c = LLColors.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LLSpace.s24,
                  0,
                  LLSpace.s24,
                  LLSpace.s8,
                ),
                child: PlateText(
                  e.immatriculation,
                  style: LLText.title2.copyWith(color: c.ink),
                ),
              ),
              if (e.tete)
                ListTile(
                  key: const ValueKey('agent-action-corriger'),
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: LLSpace.s24,
                  ),
                  leading: const Icon(Icons.event_seat_outlined),
                  title: Text(l10n.agentCorrigerPlaces),
                  onTap: () => Navigator.of(context).pop(_Action.corriger),
                ),
              ListTile(
                key: const ValueKey('agent-action-retirer'),
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LLSpace.s24,
                ),
                leading: Icon(Icons.remove_circle_outline, color: c.seatFull),
                title: Text(
                  l10n.agentRetirer,
                  style: LLText.bodyLg.copyWith(color: c.seatFull),
                ),
                onTap: () => Navigator.of(context).pop(_Action.retirer),
              ),
              const SizedBox(height: LLSpace.s8),
            ],
          ),
        );
      },
    );
    if (!context.mounted) return;
    switch (action) {
      case _Action.corriger:
        await context.push(AppRoutes.agentCorriger(e.passageId));
      case _Action.retirer:
        await ouvrirRetirerLouage(context, e.passageId);
      case null:
        break;
    }
  }
}

enum _Action { corriger, retirer }
