import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tarif.dart';
import '../../../core/format/ville.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../data/reservation.dart';
import '../logic/eta.dart';
import '../logic/lignes_live.dart';
import '../logic/reservations.dart';
import 'widgets/ligne_cards.dart';
import 'widgets/reservation_widgets.dart';
import 'widgets/voyageur_widgets.dart';

/// B7 — Mes réservations (tab): the pending one, then the past ones.
class MesReservationsScreen extends ConsumerWidget {
  const MesReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(mesReservationsProvider);
    final data = async.value;

    final Widget body;
    if (data == null && async.hasError) {
      body = LoadErrorView(
        error: async.error!,
        onRetry: () => ref.invalidate(mesReservationsProvider),
      );
    } else if (data == null) {
      body = ListView(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        children: const [LigneCardSkeleton()],
      );
    } else if (data.items.isEmpty) {
      body = StatusView(
        icon: Icons.confirmation_number_outlined,
        title: l10n.reservationsEmptyTitle,
        message: l10n.reservationsEmptyMessage,
        primary: LLButton(
          label: l10n.searchTrip,
          onPressed: () => context.go(AppRoutes.voyageurHome),
        ),
      );
    } else {
      final enCours = data.enCours;
      final passees = data.passees;
      body = RefreshIndicator(
        onRefresh: () =>
            ref.read(mesReservationsProvider.notifier).rafraichir(),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          children: [
            if (enCours != null) ...[
              SectionTitle(l10n.sectionEnCours),
              const SizedBox(height: LLSpace.s12),
              _EnCoursCard(reservation: enCours),
              const SizedBox(height: LLSpace.s32),
            ],
            if (passees.isNotEmpty) ...[
              SectionTitle(l10n.sectionPassees),
              const SizedBox(height: LLSpace.s12),
              for (final r in passees) ...[
                _PasseeRow(key: ValueKey(r.id), reservation: r),
                const SizedBox(height: LLSpace.s8),
              ],
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: LLAppBar(title: l10n.navReservations),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VoyageurOfflineBanner(),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _EnCoursCard extends ConsumerWidget {
  const _EnCoursCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final r = reservation;
    final eta = ref.watch(
      lignesLiveProvider(r.ligneId).select((s) {
        final v = s.value;
        final tete = v?.teteDe(r.ligneId);
        if (v == null || tete?.passageId != r.passageId) return null;
        return (historique: v.historiqueDe(r.ligneId), tete: tete);
      }),
    );
    final est = eta == null
        ? null
        : estimationTete(eta.historique, eta.tete, DateTime.now());
    return Container(
      key: const ValueKey('active-reservation'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(LLRadius.md),
        border: Border.all(color: c.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: LLSize.stripe, color: c.brandRed),
          Padding(
            padding: const EdgeInsetsDirectional.all(LLSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  nomLigne(l10n, r.villeDepart, r.villeArrivee),
                  style: LLText.title3.copyWith(color: c.ink),
                ),
                const SizedBox(height: LLSpace.s8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ExpireChip(expiration: r.dateExpiration),
                ),
                const SizedBox(height: LLSpace.s8),
                Text(
                  l10n.activeReservationMeta(
                    PlateText.isolate(r.immatriculation),
                    est == null ? '—' : l10n.etaTime(est.heure),
                    formatTarif(l10n, r.tarif),
                  ),
                  style: LLText.body.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: LLSpace.s16),
                LLButton(
                  label: l10n.showTicket,
                  icon: Icons.qr_code_2,
                  onPressed: () => context.push(AppRoutes.voyageurTicket(r.id)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasseeRow extends StatelessWidget {
  const _PasseeRow({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final r = reservation;
    final quand = r.dateCreation.toLocal();
    return TapCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nomLigne(l10n, r.villeDepart, r.villeArrivee),
                  style: LLText.label.copyWith(color: c.ink),
                ),
                const SizedBox(height: LLSpace.s4),
                Text(
                  l10n.pastReservationMeta(
                    quand,
                    quand,
                    formatTarif(l10n, r.tarif),
                  ),
                  style: LLText.caption.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: LLSpace.s8),
          StatusChip.reservation(r.etat.value),
        ],
      ),
    );
  }
}
