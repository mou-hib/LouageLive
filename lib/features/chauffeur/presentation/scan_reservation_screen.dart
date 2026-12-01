import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/format/tarif.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../l10n/app_localizations.dart';
import '../data/file_error.dart';
import '../data/reservation_passage.dart';
import '../logic/chauffeur_providers.dart';
import 'file_error_message.dart';
import '../../../core/widgets/label_value_row.dart';
import 'widgets/scan_camera.dart';

enum _Etape { scan, verification, validee }

/// C5 — scan a voyageur's ticket (`scanner_reservation`). Opened from C4
/// and C6. A refusal shows its message over the camera, which keeps
/// scanning; a success stops the camera and shows the "Réservation
/// validée" sheet. Pops `true` when at least one ticket was validated.
class ScanReservationScreen extends ConsumerStatefulWidget {
  const ScanReservationScreen({super.key});

  @override
  ConsumerState<ScanReservationScreen> createState() =>
      _ScanReservationScreenState();
}

class _ScanReservationScreenState extends ConsumerState<ScanReservationScreen> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  _Etape _etape = _Etape.scan;
  ScanResultat? _resultat;
  FileError? _erreur;
  bool _auMoinsUne = false;

  /// Last refused code and when: the camera keeps seeing it while the
  /// driver reads the message, it is not sent again right away.
  String? _codeRefuse;
  DateTime? _refuseA;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes
        .map((b) => b.rawValue?.trim() ?? '')
        .firstWhere((v) => v.isNotEmpty, orElse: () => '');
    unawaited(soumettre(code));
  }

  /// A scanned code. Public for widget tests (no camera there).
  @visibleForTesting
  Future<void> soumettre(String code) async {
    if (_etape != _Etape.scan || code.isEmpty) return;
    final refuseA = _refuseA;
    if (code == _codeRefuse &&
        refuseA != null &&
        DateTime.now().difference(refuseA) < rescanMemeCodeApres) {
      return;
    }
    setState(() => _etape = _Etape.verification);
    try {
      final resultat = await ref
          .read(chauffeurRepositoryProvider)
          .scannerReservation(code);
      if (!mounted) return;
      unawaited(HapticFeedback.heavyImpact());
      unawaited(_camera.stop());
      setState(() {
        _etape = _Etape.validee;
        _resultat = resultat;
        _erreur = null;
        _auMoinsUne = true;
      });
      unawaited(ref.read(chauffeurAccueilProvider.notifier).rafraichir());
    } on FileAttenteException catch (e) {
      if (!mounted) return;
      setState(() {
        _etape = _Etape.scan;
        _erreur = e.error;
        _codeRefuse = code;
        _refuseA = DateTime.now();
      });
    }
  }

  Future<void> _scannerUneAutre() async {
    setState(() {
      _etape = _Etape.scan;
      _resultat = null;
      _codeRefuse = null;
    });
    await _camera.start();
  }

  void _fermer() => context.pop(_auMoinsUne);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final resultat = _resultat;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.scrim,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ScanCamera(
            controller: _camera,
            onDetect: _onDetect,
            hint: _etape == _Etape.scan ? l10n.scanResaHint : null,
            busy: _etape == _Etape.verification,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(LLSpace.s16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CameraRoundButton(
                    icon: Icons.close,
                    tooltip: l10n.close,
                    onPressed: _fermer,
                  ),
                  const Spacer(),
                  if (_etape == _Etape.scan) CameraTorchButton(camera: _camera),
                ],
              ),
            ),
          ),
          if (_erreur case final erreur? when _etape != _Etape.validee)
            Align(
              alignment: AlignmentDirectional.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(LLSpace.s24),
                  child: LLBanner(
                    key: const ValueKey('c5-erreur'),
                    kind: LLBannerKind.error,
                    message: fileErrorMessage(l10n, erreur),
                    actionLabel: l10n.close,
                    onAction: () => setState(() => _erreur = null),
                  ),
                ),
              ),
            ),
          if (_etape == _Etape.validee && resultat != null)
            Align(
              alignment: AlignmentDirectional.bottomCenter,
              child: _ValideeSheet(
                resultat: resultat,
                onRetour: _fermer,
                onAutre: _scannerUneAutre,
              ),
            ),
        ],
      ),
    );
  }
}

/// "Réservation validée": who, how many seats, how much to collect.
class _ValideeSheet extends StatelessWidget {
  const _ValideeSheet({
    required this.resultat,
    required this.onRetour,
    required this.onAutre,
  });

  final ScanResultat resultat;
  final VoidCallback onRetour;
  final VoidCallback onAutre;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Material(
        color: c.surfaceRaised,
        borderRadius: const BorderRadiusDirectional.vertical(
          top: Radius.circular(LLRadius.lg),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LLSpace.s24,
              LLSpace.s12,
              LLSpace.s24,
              LLSpace.s16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: LLSize.sheetHandleW,
                    height: LLSize.sheetHandleH,
                    decoration: BoxDecoration(
                      color: c.border,
                      borderRadius: BorderRadius.circular(LLRadius.full),
                    ),
                  ),
                ),
                const SizedBox(height: LLSpace.s16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    liveRegion: true,
                    child: _SuccesChip(label: l10n.scanResaValidee),
                  ),
                ),
                const SizedBox(height: LLSpace.s12),
                LabelValueRow(
                  label: l10n.scanResaVoyageur,
                  value: nomVoyageur(l10n, resultat.prenom, resultat.initiale),
                  valueKey: const ValueKey('c5-voyageur'),
                ),
                const Divider(height: 1),
                LabelValueRow(
                  label: l10n.scanResaPlaces,
                  value: '${resultat.places}',
                  ltr: true,
                ),
                const Divider(height: 1),
                LabelValueRow(
                  label: l10n.scanResaAEncaisser,
                  value: formatTarif(l10n, resultat.tarif),
                  ltr: true,
                  valueKey: const ValueKey('c5-montant'),
                ),
                const SizedBox(height: LLSpace.s12),
                Text(
                  l10n.scanResaDejaComptee(
                    resultat.placesOccupees,
                    resultat.capacite,
                  ),
                  style: LLText.bodyLg.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: LLSpace.s24),
                LLButton(
                  key: const ValueKey('c5-retour'),
                  driver: true,
                  icon: Icons.arrow_back,
                  label: l10n.backToLouage,
                  onPressed: onRetour,
                ),
                const SizedBox(height: LLSpace.s8),
                LLButton(
                  driver: true,
                  variant: LLButtonVariant.text,
                  icon: Icons.qr_code_scanner,
                  label: l10n.scanAnotherReservation,
                  onPressed: onAutre,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Green "✓ Réservation validée" chip.
class _SuccesChip extends StatelessWidget {
  const _SuccesChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: LLSpace.s12,
        vertical: LLSpace.s8,
      ),
      decoration: BoxDecoration(
        color: c.successTint,
        borderRadius: BorderRadius.circular(LLRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: c.success),
          const SizedBox(width: LLSpace.s8),
          Flexible(
            child: Text(label, style: LLText.title3.copyWith(color: c.success)),
          ),
        ],
      ),
    );
  }
}
