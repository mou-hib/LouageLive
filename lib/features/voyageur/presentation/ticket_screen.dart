import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/device/screen_brightness_service.dart';
import '../../../core/format/tarif.dart';
import '../../../core/format/ville.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/dashed_divider.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/ll_skeleton.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../data/reservation.dart';
import '../logic/eta.dart';
import '../logic/lignes_live.dart';
import '../logic/reservations.dart';
import 'widgets/ligne_cards.dart';
import 'widgets/reservation_widgets.dart';
import 'widgets/voyageur_widgets.dart';

/// B6 — my ticket (QR + countdown) while the reservation is pending;
/// B8 once it expired or was cancelled; the success banner, then B7, once
/// the chauffeur scanned it.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.reservationId});

  final String reservationId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  Timer? _versB7;

  @override
  void dispose() {
    _versB7?.cancel();
    super.dispose();
  }

  void _planifierB7() {
    _versB7 ??= Timer(succesVisiblePendant, () {
      if (mounted) context.go(AppRoutes.voyageurReservations);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final async = ref.watch(mesReservationsProvider);
    final data = async.value;
    final r = data?.parId(widget.reservationId);

    if (r?.etat == EtatReservation.confirmee) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _planifierB7());
    }

    final Widget body = switch (r) {
      _ when data == null && async.hasError => LoadErrorView(
        error: async.error!,
        onRetry: () => ref.invalidate(mesReservationsProvider),
      ),
      _ when data == null => ListView(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        children: const [
          LLSkeleton(height: LLSize.skeletonHero, radius: LLRadius.lg),
        ],
      ),
      null => StatusView(
        icon: Icons.confirmation_number_outlined,
        title: l10n.fileErrReservationIntrouvable,
        primary: LLButton(
          label: l10n.backToHome,
          onPressed: () => context.go(AppRoutes.voyageurHome),
        ),
      ),
      final r
          when r.etat == EtatReservation.expiree ||
              r.etat == EtatReservation.annulee =>
        _StatutReservation(reservation: r),
      final r => _Ticket(
        reservation: r,
        horsLigne: data.horsLigne,
        confirmee: r.etat == EtatReservation.confirmee,
      ),
    };

    final ticket =
        r != null && (r.enAttente || r.etat == EtatReservation.confirmee);
    return Scaffold(
      backgroundColor: ticket ? c.surfaceSunken : c.surface,
      appBar: LLAppBar(title: l10n.myTicket),
      body: SafeArea(child: body),
    );
  }
}

/// B6 body. Full screen brightness while it is shown.
class _Ticket extends ConsumerStatefulWidget {
  const _Ticket({
    required this.reservation,
    required this.horsLigne,
    required this.confirmee,
  });

  final Reservation reservation;
  final bool horsLigne;
  final bool confirmee;

  @override
  ConsumerState<_Ticket> createState() => _TicketState();
}

class _TicketState extends ConsumerState<_Ticket> {
  late final ScreenBrightnessService _brightness;
  bool _annulation = false;
  FileError? _erreur;

  @override
  void initState() {
    super.initState();
    _brightness = ref.read(screenBrightnessProvider);
    unawaited(_brightness.max());
  }

  @override
  void dispose() {
    unawaited(_brightness.restore());
    super.dispose();
  }

  Future<void> _annuler() async {
    final ok = await _confirmerAnnulation(context);
    if (ok != true || !mounted) return;
    setState(() {
      _annulation = true;
      _erreur = null;
    });
    try {
      await ref
          .read(mesReservationsProvider.notifier)
          .annuler(widget.reservation.id);
    } on FileAttenteException catch (e) {
      if (mounted) setState(() => _erreur = e.error);
    } finally {
      if (mounted) setState(() => _annulation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final r = widget.reservation;
    final eta = ref.watch(
      lignesLiveProvider(r.ligneId).select((s) {
        final v = s.value;
        final tete = v?.teteDe(r.ligneId);
        if (v == null || tete?.passageId != r.passageId) return null;
        return (historique: v.historiqueDe(r.ligneId), tete: tete);
      }),
    );
    final etaTexte = switch (eta) {
      final e? => switch (estimationTete(
        e.historique,
        e.tete,
        DateTime.now(),
      )) {
        final est? => l10n.etaTime(est.heure),
        null => '—',
      },
      null => '—',
    };

    return ListView(
      padding: const EdgeInsetsDirectional.all(LLSpace.s16),
      children: [
        if (widget.confirmee) ...[
          LLBanner(
            key: const ValueKey('ticket-confirmed'),
            kind: LLBannerKind.ok,
            message: l10n.reservationConfirmedBanner,
          ),
          const SizedBox(height: LLSpace.s12),
        ] else if (widget.horsLigne) ...[
          LLBanner(
            kind: LLBannerKind.offline,
            message: l10n.ticketOfflineBanner,
          ),
          const SizedBox(height: LLSpace.s12),
        ],
        if (_erreur case final e?) ...[
          LLBanner(
            kind: LLBannerKind.error,
            message: fileErrorMessage(l10n, e),
          ),
          const SizedBox(height: LLSpace.s12),
        ],
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(LLRadius.lg),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ink header + 6px red stripe.
              Container(
                color: c.ink,
                padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LLText.overlineCase(context, r.stationNom),
                      style: LLText.overline.copyWith(color: c.surface),
                    ),
                    const SizedBox(height: LLSpace.s4),
                    Text(
                      nomLigne(l10n, r.villeDepart, r.villeArrivee),
                      key: const ValueKey('ticket-route'),
                      style: LLText.title2.copyWith(color: c.surface),
                    ),
                  ],
                ),
              ),
              Container(height: LLSize.stripe, color: c.brandRed),
              const SizedBox(height: LLSpace.s24),
              Center(child: TicketQr(reservation: r)),
              const SizedBox(height: LLSpace.s16),
              if (r.enAttente)
                Center(child: ExpireChip(expiration: r.dateExpiration)),
              const SizedBox(height: LLSpace.s8),
              Text(
                l10n.showToDriver,
                textAlign: TextAlign.center,
                style: LLText.body.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: LLSpace.s24),
              const DashedDivider(),
              Padding(
                padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Case(
                            label: l10n.rowLouage,
                            child: PlateText(
                              r.immatriculation,
                              style: LLText.label.copyWith(color: c.ink),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _Case(
                            label: l10n.etaLabel,
                            child: _Valeur(
                              etaTexte,
                              key: const ValueKey('ticket-eta'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LLSpace.s16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Case(
                            label: l10n.ticketPlaces,
                            child: const _Valeur('1'),
                          ),
                        ),
                        Expanded(
                          child: _Case(
                            label: l10n.ticketAPayer,
                            child: _Valeur(formatTarif(l10n, r.tarif)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (r.enAttente) ...[
          const SizedBox(height: LLSpace.s16),
          TextButton(
            key: const ValueKey('ticket-cancel'),
            style: TextButton.styleFrom(foregroundColor: c.seatFull),
            onPressed: _annulation ? null : _annuler,
            child: Text(l10n.cancelReservation),
          ),
        ],
      ],
    );
  }
}

class _Case extends StatelessWidget {
  const _Case({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LLText.overlineCase(context, label),
            style: LLText.overline.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: LLSpace.s4),
          child,
        ],
      ),
    );
  }
}

class _Valeur extends StatelessWidget {
  const _Valeur(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textDirection: TextDirection.ltr,
    style: LLText.title3.copyWith(color: LLColors.of(context).ink),
  );
}

/// Bottom sheet: what cancelling does, destructive confirm, keep.
Future<bool?> _confirmerAnnulation(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final c = LLColors.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LLSpace.s24,
              0,
              LLSpace.s24,
              LLSpace.s16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.cancelSheetTitle,
                  style: LLText.title2.copyWith(color: c.ink),
                ),
                const SizedBox(height: LLSpace.s8),
                Text(
                  l10n.cancelSheetBody,
                  style: LLText.bodyLg.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: LLSpace.s24),
                LLButton(
                  key: const ValueKey('cancel-confirm'),
                  variant: LLButtonVariant.destructive,
                  label: l10n.cancelReservation,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: LLSpace.s8),
                LLButton(
                  variant: LLButtonVariant.text,
                  label: l10n.keepMySeat,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        );
      },
    );

/// B8 — the reservation expired or was cancelled.
class _StatutReservation extends ConsumerWidget {
  const _StatutReservation({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final r = reservation;
    final expiree = r.etat == EtatReservation.expiree;
    final heure = (expiree ? r.dateExpiration : r.dateAnnulation)?.toLocal();
    // The same louage, still at the head with seats left?
    final ouvert =
        r.ligneId.isNotEmpty &&
        ref.watch(
          lignesLiveProvider(r.ligneId).select((s) {
            final t = s.value?.teteDe(r.ligneId);
            return t != null &&
                t.passageId == r.passageId &&
                t.etat == 'EN_REMPLISSAGE' &&
                !t.complet;
          }),
        );
    return StatusView(
      icon: expiree ? Icons.timer_off_outlined : Icons.event_busy_outlined,
      tone: StatusTone.error,
      title: expiree
          ? l10n.reservationExpiredTitle
          : l10n.reservationCancelledTitle,
      message: switch (heure) {
        null => null,
        final h when expiree => l10n.reservationExpiredAt(h),
        final h => l10n.reservationCancelledAt(h),
      },
      extra: ouvert
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.sameLouageStillOpen,
                  style: LLText.label.copyWith(color: c.ink),
                ),
                const SizedBox(height: LLSpace.s8),
                LigneMiniCard(cle: r.ligneId, ligneId: r.ligneId),
              ],
            )
          : null,
      primary: r.ligneId.isEmpty
          ? null
          : LLButton(
              key: const ValueKey('book-again'),
              label: l10n.bookAgain,
              onPressed: () => context.pushReplacement(
                ouvert
                    ? AppRoutes.voyageurReserver(r.ligneId)
                    : AppRoutes.voyageurLigne(r.ligneId),
              ),
            ),
      secondary: LLButton(
        variant: LLButtonVariant.text,
        label: l10n.backToHome,
        onPressed: () => context.go(AppRoutes.voyageurHome),
      ),
    );
  }
}
