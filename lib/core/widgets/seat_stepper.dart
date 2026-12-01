import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Seat counter: two square keys (112px for the driver, [keySize] otherwise),
/// −1 (outlined) on the start side and +1 (action) on the end side, the
/// value (or [center]) between them. One tap = one step with a haptic tick;
/// no long-press auto-repeat (on purpose: seats are counted one by one).
class SeatStepper extends StatelessWidget {
  const SeatStepper({
    super.key,
    required this.value,
    this.min = 0,
    required this.max,
    required this.onChanged,
    this.valueStyle,
    this.keySize = LLSize.stepperDriver,
    this.center,
  });

  final int value;
  final int min;
  final int max;

  /// Null disables both keys.
  final ValueChanged<int>? onChanged;

  /// Style of the value between the keys (default [LLText.boardXl]). It is
  /// scaled down if it would not fit between the two keys.
  final TextStyle? valueStyle;

  /// Side of each key.
  final double keySize;

  /// Shown between the keys instead of the value (e.g. a SeatIndicator).
  /// The value is still announced to screen readers.
  final Widget? center;

  void _step(int delta) {
    HapticFeedback.lightImpact();
    onChanged!((value + delta).clamp(min, max));
  }

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    final l10n = AppLocalizations.of(context);
    final canDec = onChanged != null && value > min;
    final canInc = onChanged != null && value < max;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Key(
          key: const ValueKey('seat-stepper-minus'),
          label: '−1',
          semanticsLabel: l10n.seatStepperRemove,
          size: keySize,
          filled: false,
          onTap: canDec ? () => _step(-1) : null,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            label: l10n.seatStepperValueA11y(value),
            child: ExcludeSemantics(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child:
                    center ??
                    Text(
                      '$value',
                      key: const ValueKey('seat-stepper-value'),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: (valueStyle ?? LLText.boardXl).copyWith(
                        color: c.ink,
                      ),
                    ),
              ),
            ),
          ),
        ),
        _Key(
          key: const ValueKey('seat-stepper-plus'),
          label: '+1',
          semanticsLabel: l10n.seatStepperAdd,
          size: keySize,
          filled: true,
          onTap: canInc ? () => _step(1) : null,
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.size,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final double size;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    final enabled = onTap != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LLRadius.lg),
    );
    final style = ButtonStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(size)),
      minimumSize: WidgetStatePropertyAll(Size.square(size)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      shape: WidgetStatePropertyAll(shape),
      textStyle: WidgetStatePropertyAll(
        size < LLSize.stepperDriver ? LLText.title1 : LLText.boardLg,
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final text = Text(label, textDirection: TextDirection.ltr);
    final button = filled
        ? FilledButton(
            style: style.copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (s) => !enabled
                    ? c.neutralTint
                    : s.contains(WidgetState.pressed)
                    ? c.actionPressed
                    : c.action,
              ),
              foregroundColor: WidgetStatePropertyAll(
                enabled ? c.onAction : c.inkMuted,
              ),
            ),
            onPressed: onTap,
            child: text,
          )
        : OutlinedButton(
            style: style.copyWith(
              foregroundColor: WidgetStatePropertyAll(
                enabled ? c.ink : c.inkMuted,
              ),
              side: WidgetStatePropertyAll(
                BorderSide(
                  color: enabled ? c.borderStrong : c.border,
                  width: 1.5,
                ),
              ),
            ),
            onPressed: onTap,
            child: text,
          );
    return Semantics(
      label: semanticsLabel,
      button: true,
      excludeSemantics: true,
      enabled: enabled,
      onTap: onTap,
      child: button,
    );
  }
}
