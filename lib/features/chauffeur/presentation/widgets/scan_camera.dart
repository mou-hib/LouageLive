import 'package:app_settings/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ll_button.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import 'centered_message.dart';

/// Full-screen camera of the chauffeur scanners (C2 station QR, C5 ticket
/// QR): live preview, square scan window, [hint] under the window, and a
/// spinner in the window while [busy]. Keep it mounted: the camera is
/// stopped / started through [controller], not rebuilt.
class ScanCamera extends StatelessWidget {
  const ScanCamera({
    super.key,
    required this.controller,
    required this.onDetect,
    this.hint,
    this.busy = false,
  });

  final MobileScannerController controller;
  final void Function(BarcodeCapture capture) onDetect;
  final String? hint;
  final bool busy;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final window = Rect.fromCenter(
        center: constraints.biggest.center(Offset.zero),
        width: LLSize.scanFrame,
        height: LLSize.scanFrame,
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: controller,
            scanWindow: window,
            onDetect: onDetect,
            errorBuilder: (context, error) =>
                CameraErrorView(error: error, onRetry: controller.start),
          ),
          ScanWindowOverlay(
            controller: controller,
            scanWindow: window,
            borderColor: LLColors.onCamera,
            borderWidth: LLSize.scanFrameBorder,
            borderRadius: BorderRadius.circular(LLRadius.lg),
            color: LLColors.cameraScrim,
          ),
          if (hint case final hint? when !busy)
            PositionedDirectional(
              start: 0,
              end: 0,
              top: window.bottom + LLSpace.s24,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LLSpace.s24,
                ),
                child: Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: LLText.bodyLg.copyWith(color: LLColors.onCamera),
                ),
              ),
            ),
          if (busy)
            Positioned.fromRect(
              rect: window,
              child: const Center(
                child: CircularProgressIndicator(color: LLColors.onCamera),
              ),
            ),
        ],
      );
    },
  );
}

/// Round translucent icon button over the camera.
class CameraRoundButton extends StatelessWidget {
  const CameraRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(LLSize.roundButton),
      backgroundColor: LLColors.cameraButton,
      foregroundColor: LLColors.onCamera,
      shape: const CircleBorder(),
    ),
  );
}

/// Torch on / off; hidden when the phone has none.
class CameraTorchButton extends StatelessWidget {
  const CameraTorchButton({super.key, required this.camera});

  final MobileScannerController camera;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: camera,
      builder: (context, state, _) {
        if (state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        final on = state.torchState == TorchState.on;
        return CameraRoundButton(
          icon: on ? Icons.flash_off : Icons.flash_on,
          tooltip: on ? l10n.torchOff : l10n.torchOn,
          onPressed: camera.toggleTorch,
        );
      },
    );
  }
}

/// Camera refused or unavailable: explain, open the settings, retry.
class CameraErrorView extends StatelessWidget {
  const CameraErrorView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final MobileScannerException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return Material(
      color: LLColors.of(context).surface,
      child: CenteredMessage(
        icon: denied ? Icons.no_photography_outlined : Icons.error_outline,
        tone: StatusTone.error,
        text: denied ? l10n.cameraPermissionDenied : l10n.cameraUnavailable,
        action: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (denied) ...[
              LLButton(
                driver: true,
                icon: Icons.settings,
                label: l10n.openSettings,
                onPressed: () => AppSettings.openAppSettings(),
              ),
              const SizedBox(height: LLSpace.s8),
            ],
            LLButton(
              driver: true,
              variant: LLButtonVariant.outline,
              icon: Icons.refresh,
              label: l10n.retry,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
