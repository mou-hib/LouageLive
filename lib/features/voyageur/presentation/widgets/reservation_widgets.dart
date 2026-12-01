import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/reservation.dart';
import '../../logic/reservations.dart';

/// "Expire dans mm:ss" in the seatFew colours, ticking every second.
class ExpireChip extends StatefulWidget {
  const ExpireChip({super.key, required this.expiration});

  final DateTime expiration;

  @override
  State<ExpireChip> createState() => _ExpireChipState();
}

class _ExpireChipState extends State<ExpireChip> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    var left = widget.expiration.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    return Container(
      key: const ValueKey('expire-chip'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: LLSpace.s12,
        vertical: LLSpace.s4,
      ),
      decoration: BoxDecoration(
        color: c.seatFewTint,
        borderRadius: BorderRadius.circular(LLRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: LLSize.checklistIcon,
            color: c.seatFew,
          ),
          const SizedBox(width: LLSpace.s4),
          Flexible(
            child: Text(
              AppLocalizations.of(context).expiresIn(minutesSecondes(left)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LLText.label.copyWith(color: c.seatFew),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label on the start, value on the end (B5 summary rows).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: LLSize.tapMin),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: LLText.body.copyWith(color: c.inkMuted)),
          ),
          const SizedBox(width: LLSpace.s12),
          value,
        ],
      ),
    );
  }
}

/// The ticket QR: always black on white, [LLSize.qr] with its quiet zone,
/// never mirrored (forced LTR in an Arabic layout).
class TicketQr extends StatelessWidget {
  const TicketQr({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: AppLocalizations.of(context).qrA11y,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: QrImageView(
        key: const ValueKey('ticket-qr'),
        data: reservation.codeQr,
        size: LLSize.qr,
        padding: const EdgeInsets.all(LLSize.qrQuietZone),
        backgroundColor: LLColors.qrPaper,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: LLColors.qrInk,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: LLColors.qrInk,
        ),
      ),
    ),
  );
}
