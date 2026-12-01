import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/language_switch_button.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ll_button.dart';
import '../../../../core/widgets/plate_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/logic/auth_providers.dart';
import '../../../chauffeur/data/passage.dart';
import '../../data/agent_models.dart';

/// Small figure of the board: the number, then what it counts.
class AgentFigure extends StatelessWidget {
  const AgentFigure({
    super.key,
    required this.value,
    required this.label,
    this.valueKey,
  });

  final int value;
  final String label;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(LLSpace.s12),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(LLRadius.md),
        border: Border.all(color: c.border),
      ),
      child: Semantics(
        container: true,
        label: '$value $label',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                key: valueKey,
                textDirection: TextDirection.ltr,
                style: LLText.title1.copyWith(color: c.ink),
              ),
              const SizedBox(height: LLSpace.s4),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: LLText.caption.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// State line of a queue row: "En remplissage · 5/8", "Complet · 8/8",
/// "En attente depuis 07:42".
String etatLouage(AppLocalizations l10n, AgentFileEntree e) => switch (e.etat) {
  EtatPassage.enRemplissage => l10n.agentEtatRemplissage(
    e.placesOccupees,
    e.capacite,
  ),
  EtatPassage.complet => l10n.agentEtatComplet(e.placesOccupees, e.capacite),
  _ => l10n.agentEtatAttente(e.heureEntree.toLocal()),
};

/// "Karim S." — the chauffeur of a louage, as shown to the agent.
String? nomChauffeur(AppLocalizations l10n, AgentFileEntree e) =>
    switch ((e.chauffeurPrenom, e.chauffeurNom)) {
      (final p?, final n?) => l10n.voyageurNom(p, n.substring(0, 1)),
      (final p?, null) => p,
      (null, final n?) => n,
      (null, null) => null,
    };

/// One louage of the agent's queue: rank badge (brandRed for the head),
/// plate, state line, and a ⋮ button opening its actions.
class AgentQueueRow extends StatelessWidget {
  const AgentQueueRow({
    super.key,
    required this.entree,
    required this.onActions,
  });

  final AgentFileEntree entree;

  /// Null disables the ⋮ button (offline).
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final head = entree.rang == 1;
    return Container(
      key: ValueKey('agent-row-${entree.passageId}'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        LLSpace.s12,
        LLSpace.s8,
        LLSpace.s4,
        LLSpace.s8,
      ),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(LLRadius.md),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Semantics(
            label: l10n.queueRankA11y(entree.rang),
            child: ExcludeSemantics(
              child: Container(
                key: head ? const ValueKey('agent-rang-tete') : null,
                width: LLSize.rankBadge,
                height: LLSize.rankBadge,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: head ? c.brandRed : c.neutralTint,
                  borderRadius: BorderRadius.circular(LLRadius.sm),
                ),
                child: Text(
                  '${entree.rang}',
                  textDirection: TextDirection.ltr,
                  style: LLText.title3.copyWith(
                    color: head ? LLColors.onBrandRed : c.ink,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: LLSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PlateText(
                  entree.immatriculation,
                  style: LLText.title3.copyWith(color: c.ink),
                ),
                Text(
                  etatLouage(l10n, entree),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LLText.body.copyWith(
                    color: entree.etat == EtatPassage.complet
                        ? c.seatFull
                        : c.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('agent-actions-${entree.passageId}'),
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.agentActionsA11y(
              PlateText.isolate(entree.immatriculation),
            ),
            onPressed: onActions,
          ),
        ],
      ),
    );
  }
}

/// Amber "Départ bloqué" alert of D1: the head is full but a reservation
/// is not scanned yet.
class DepartBloqueAlerte extends StatelessWidget {
  const DepartBloqueAlerte({
    super.key,
    required this.plate,
    required this.nonScannees,
    required this.expiration,
    required this.onAutoriser,
  });

  final String plate;
  final int nonScannees;

  /// Latest expiry of the reservations not scanned yet.
  final DateTime expiration;

  /// Null disables the button (offline).
  final VoidCallback? onAutoriser;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const ValueKey('agent-depart-bloque'),
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        decoration: BoxDecoration(
          color: c.seatFewTint,
          borderRadius: BorderRadius.circular(LLRadius.md),
          border: Border.all(color: c.seatFew),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: c.seatFew),
                const SizedBox(width: LLSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.agentDepartBloqueTitre,
                        style: LLText.title3.copyWith(color: c.ink),
                      ),
                      PlateText(
                        plate,
                        style: LLText.label.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: LLSpace.s4),
                      Text(
                        l10n.agentDepartBloqueTexte(
                          nonScannees,
                          expiration.toLocal(),
                        ),
                        key: const ValueKey('agent-depart-bloque-texte'),
                        style: LLText.body.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: LLSpace.s12),
            LLButton(
              key: const ValueKey('agent-autoriser'),
              variant: LLButtonVariant.outline,
              label: l10n.agentAutoriserDepart,
              onPressed: onAutoriser,
            ),
          ],
        ),
      ),
    );
  }
}

/// Round avatar with the agent's initials; opens [AgentProfilSheet].
class AgentAvatarButton extends StatelessWidget {
  const AgentAvatarButton({super.key, required this.ligne});

  final AgentLigne ligne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return IconButton(
      key: const ValueKey('agent-avatar'),
      tooltip: l10n.agentProfil,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => AgentProfilSheet(ligne: ligne),
      ),
      icon: Container(
        width: LLSize.avatar,
        height: LLSize.avatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
        child: Text(
          ligne.initiales,
          style: LLText.caption.copyWith(color: c.surface),
        ),
      ),
    );
  }
}

/// The agent's account: name, station, language, logout.
class AgentProfilSheet extends ConsumerWidget {
  const AgentProfilSheet({super.key, required this.ligne});

  final AgentLigne ligne;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final nom = [ligne.prenom, ligne.nom].whereType<String>().join(' ');
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          LLSpace.s24,
          0,
          LLSpace.s24,
          LLSpace.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              nom.isEmpty ? l10n.agentProfil : nom,
              style: LLText.title2.copyWith(color: c.ink),
            ),
            Text(
              l10n.agentSousTitre(ligne.stationNom),
              style: LLText.body.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: LLSpace.s24),
            Row(
              children: [
                Icon(Icons.translate, color: c.inkMuted),
                const SizedBox(width: LLSpace.s12),
                Expanded(
                  child: Text(
                    l10n.languageLabel,
                    style: LLText.bodyLg.copyWith(color: c.ink),
                  ),
                ),
                const LanguageSwitchButton(pill: true),
              ],
            ),
            const SizedBox(height: LLSpace.s24),
            LLButton(
              key: const ValueKey('agent-logout'),
              variant: LLButtonVariant.outline,
              icon: Icons.logout,
              label: l10n.logout,
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(authRepositoryProvider).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}
