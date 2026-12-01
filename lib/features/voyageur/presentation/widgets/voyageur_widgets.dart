import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/connectivity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/live_badge.dart';
import '../../../../core/widgets/ll_app_bar.dart';
import '../../../../core/widgets/ll_banner.dart';
import '../../../../core/widgets/ll_button.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chauffeur/logic/chauffeur_providers.dart' show liveStaleAfter;
import '../../../chauffeur/presentation/file_error_message.dart';
import '../../logic/lignes_live.dart';

/// [LiveBadge] of the lines [cle]: rebuilds alone on every heartbeat.
class LignesLiveBadge extends ConsumerWidget {
  const LignesLiveBadge({super.key, required this.cle});

  final String cle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (abonne, signe) = ref.watch(
      lignesLiveProvider(cle)
          .select((s) => (s.value?.abonne ?? false, s.value?.dernierSigne)),
    );
    return AutoLiveBadge(
      online: ref.isOnline,
      subscribed: abonne,
      lastSign: signe,
      staleAfter: liveStaleAfter,
    );
  }
}

/// [LignesLiveBadge] sized for an app bar: leaves room for the title on a
/// small phone.
class AppBarLiveBadge extends StatelessWidget {
  const AppBarLiveBadge({super.key, required this.cle});

  final String cle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: LLSpace.s12),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.32,
        ),
        child: LignesLiveBadge(cle: cle),
      ),
    ),
  );
}

/// Offline banner of the voyageur screens (nothing when online).
class VoyageurOfflineBanner extends ConsumerWidget {
  const VoyageurOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.isOnline) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LLSpace.s16,
        LLSpace.s8,
        LLSpace.s16,
        0,
      ),
      child: LLBanner(
        kind: LLBannerKind.offline,
        message: AppLocalizations.of(context).voyageurOfflineBanner,
      ),
    );
  }
}

/// First load failed: the mapped message and "Réessayer".
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatusView(
      icon: Icons.cloud_off_outlined,
      tone: StatusTone.error,
      title: fileErrorMessage(l10n, fileErrorOf(error)),
      primary: LLButton(label: l10n.retry, onPressed: onRetry),
    );
  }
}

/// Uppercased (French) section title: "MES LIGNES", "ENSUITE DANS LA FILE".
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              LLText.overlineCase(context, text),
              style: LLText.overline.copyWith(color: c.inkMuted),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Amber chip "1 place restante" (1–2 seats left), same shape as
/// StatusChip.
class PlacesRestantesChip extends StatelessWidget {
  const PlacesRestantesChip({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: LLSpace.s8,
        vertical: LLSpace.s4,
      ),
      decoration: BoxDecoration(
        color: c.seatFewTint,
        borderRadius: BorderRadius.circular(LLRadius.sm),
      ),
      child: Text(
        AppLocalizations.of(context).seatsLeftChip(count),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: LLText.caption.copyWith(color: c.seatFew),
      ),
    );
  }
}

/// Raised, bordered, tappable card of the voyageur lists.
class TapCard extends StatelessWidget {
  const TapCard({
    super.key,
    required this.child,
    this.onTap,
    this.strong = false,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// borderStrong instead of border (head-of-queue hero).
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    final radius = BorderRadius.circular(LLRadius.md);
    return Material(
      color: c.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: strong ? c.borderStrong : c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          child: child,
        ),
      ),
    );
  }
}

/// Placeholder screens of the voyageur space (Notifications, Réservations,
/// the reservation of Step 3d).
class VoyageurPlaceholderScreen extends StatelessWidget {
  const VoyageurPlaceholderScreen({
    super.key,
    required this.title,
    this.icon = Icons.hourglass_empty,
  });

  final String Function(AppLocalizations l10n) title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: LLAppBar(title: title(l10n)),
      body: SafeArea(
        child: StatusView(
          icon: icon,
          title: l10n.comingSoonTitle,
          message: l10n.comingSoon,
        ),
      ),
    );
  }
}
