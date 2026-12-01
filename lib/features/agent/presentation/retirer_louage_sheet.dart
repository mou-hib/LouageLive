import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/label_value_row.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../data/agent_models.dart';
import '../logic/agent_providers.dart';
import 'widgets/agent_widgets.dart';

/// Opens D3 "Retirer … de la file ?" for [passageId]. Shows a snackbar once
/// the louage is out of the queue.
Future<void> ouvrirRetirerLouage(BuildContext context, String passageId) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final plate = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => RetirerLouageSheet(passageId: passageId),
  );
  if (plate != null) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.agentLouageRetire(PlateText.isolate(plate)))),
    );
  }
}

/// D3 — takes a louage out of the queue (`retirer_louage`). Pops the plate
/// once done. Rows follow the board live (position, who moves up); if the
/// louage leaves the queue meanwhile, the sheet closes by itself.
class RetirerLouageSheet extends ConsumerStatefulWidget {
  const RetirerLouageSheet({super.key, required this.passageId});

  final String passageId;

  @override
  ConsumerState<RetirerLouageSheet> createState() => _RetirerLouageSheetState();
}

class _RetirerLouageSheetState extends ConsumerState<RetirerLouageSheet> {
  bool _busy = false;
  bool _fermee = false;
  FileError? _error;

  Future<void> _retirer(String plate) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(agentRepositoryProvider).retirerLouage(widget.passageId);
      _fermee = true;
      if (mounted) Navigator.of(context).pop(plate);
      await ref.read(agentAccueilProvider.notifier).rafraichir();
    } on FileAttenteException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fermer() {
    if (_fermee) return;
    _fermee = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  String _ensuite(
    AppLocalizations l10n,
    AgentFileEntree e,
    AgentFileEntree? s,
  ) => switch (s) {
    null => l10n.agentEnsuiteAucun,
    final s when e.rang == 1 => l10n.agentEnsuiteTete(
      PlateText.isolate(s.immatriculation),
    ),
    final s => l10n.agentEnsuiteAvance(PlateText.isolate(s.immatriculation)),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final online = ref.isOnline;
    final accueil = ref.watch(agentAccueilProvider).value;
    final e = accueil?.entree(widget.passageId);
    if (accueil == null || e == null) {
      if (!_busy) _fermer();
      return const SizedBox.shrink();
    }
    final chauffeur = nomChauffeur(l10n, e);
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
              l10n.agentRetirerTitre(PlateText.isolate(e.immatriculation)),
              style: LLText.title2.copyWith(color: c.ink),
            ),
            const SizedBox(height: LLSpace.s12),
            LabelValueRow(
              label: l10n.agentRowPosition,
              value: l10n.queueRankOrdinal(e.rang),
              valueKey: const ValueKey('agent-retirer-position'),
            ),
            LabelValueRow(
              label: l10n.agentRowEnsuite,
              value: _ensuite(l10n, e, accueil.suivant(e)),
              valueKey: const ValueKey('agent-retirer-ensuite'),
            ),
            LabelValueRow(
              label: l10n.agentRowChauffeurPrevenu,
              value: chauffeur == null
                  ? l10n.agentChauffeurPrevenuNon
                  : l10n.agentChauffeurPrevenuOui(chauffeur),
              valueKey: const ValueKey('agent-retirer-chauffeur'),
            ),
            const SizedBox(height: LLSpace.s12),
            Text(
              l10n.agentRetirerTexte,
              style: LLText.bodyLg.copyWith(color: c.inkMuted),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: LLSpace.s16),
              LLBanner(
                key: const ValueKey('agent-retirer-erreur'),
                kind: LLBannerKind.error,
                message: fileErrorMessage(l10n, error, agent: true),
              ),
            ],
            const SizedBox(height: LLSpace.s24),
            LLButton(
              key: const ValueKey('agent-retirer-confirmer'),
              variant: LLButtonVariant.destructive,
              label: l10n.agentRetirer,
              loading: _busy,
              onPressed: online ? () => _retirer(e.immatriculation) : null,
            ),
            const SizedBox(height: LLSpace.s8),
            LLButton(
              key: const ValueKey('agent-retirer-garder'),
              variant: LLButtonVariant.text,
              label: l10n.agentGarder,
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
