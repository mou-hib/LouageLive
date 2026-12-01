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
import '../logic/agent_providers.dart';

/// Opens "Autoriser le départ" for the head louage [passageId]. Shows a
/// snackbar once the louage has left.
Future<void> ouvrirAutoriserDepart(
  BuildContext context,
  String passageId,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final plate = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => AutoriserDepartSheet(passageId: passageId),
  );
  if (plate != null) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.agentDepartAutorise(PlateText.isolate(plate))),
      ),
    );
  }
}

/// Cancels the reservations not scanned yet and sends the full head louage
/// off (`autoriser_depart`). Pops the plate once done. Follows the board
/// live: if the block clears meanwhile (ticket scanned, reservation
/// expired, louage gone), the sheet closes by itself.
class AutoriserDepartSheet extends ConsumerStatefulWidget {
  const AutoriserDepartSheet({super.key, required this.passageId});

  final String passageId;

  @override
  ConsumerState<AutoriserDepartSheet> createState() =>
      _AutoriserDepartSheetState();
}

class _AutoriserDepartSheetState extends ConsumerState<AutoriserDepartSheet> {
  bool _busy = false;
  bool _fermee = false;
  FileError? _error;

  Future<void> _autoriser(String plate) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(agentRepositoryProvider).autoriserDepart(widget.passageId);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final online = ref.isOnline;
    final accueil = ref.watch(agentAccueilProvider).value;
    final tete = accueil?.tete;
    final aScanner = accueil?.aScanner ?? const [];
    final bloque =
        accueil != null &&
        accueil.departBloque &&
        tete?.passageId == widget.passageId;
    if (!bloque || tete == null) {
      if (!_busy) _fermer();
      return const SizedBox.shrink();
    }
    final n = aScanner.length;
    final expiration = aScanner
        .map((r) => r.expiration)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final apres = tete.placesOccupees - n;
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
              l10n.agentAutoriserTitre(PlateText.isolate(tete.immatriculation)),
              style: LLText.title2.copyWith(color: c.ink),
            ),
            const SizedBox(height: LLSpace.s12),
            for (final r in aScanner)
              LabelValueRow(
                label: l10n.agentRowResaNonScannee,
                value: l10n.agentResaValeur(
                  nomVoyageur(l10n, r.prenom, r.initiale),
                  1,
                ),
              ),
            LabelValueRow(
              label: l10n.agentRowExpireA,
              value: l10n.agentHeure(expiration.toLocal()),
              ltr: true,
              valueKey: const ValueKey('agent-autoriser-expire'),
            ),
            LabelValueRow(
              label: l10n.agentRowPartA,
              value: '$apres/${tete.capacite}',
              ltr: true,
              valueKey: const ValueKey('agent-autoriser-part-a'),
            ),
            const SizedBox(height: LLSpace.s12),
            Text(
              l10n.agentAutoriserTexte(n),
              style: LLText.bodyLg.copyWith(color: c.inkMuted),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: LLSpace.s16),
              LLBanner(
                key: const ValueKey('agent-autoriser-erreur'),
                kind: LLBannerKind.error,
                message: fileErrorMessage(l10n, error, agent: true),
              ),
            ],
            const SizedBox(height: LLSpace.s24),
            LLButton(
              key: const ValueKey('agent-autoriser-confirmer'),
              variant: LLButtonVariant.destructive,
              label: l10n.agentAutoriserConfirmer(n),
              loading: _busy,
              onPressed: online ? () => _autoriser(tete.immatriculation) : null,
            ),
            const SizedBox(height: LLSpace.s8),
            LLButton(
              key: const ValueKey('agent-autoriser-attendre'),
              variant: LLButtonVariant.text,
              label: l10n.agentAttendreVoyageur(n),
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
