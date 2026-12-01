import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tarif.dart';
import '../../../core/format/ville.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/info_box.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/ll_skeleton.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/seat_indicator.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../logic/eta.dart';
import '../logic/lignes_live.dart';
import '../logic/reservations.dart';
import 'widgets/reservation_widgets.dart';
import 'widgets/voyageur_widgets.dart';

/// B5 — confirm a seat in the head louage of [ligneId] (`reserver_place`).
/// The backend enforces every rule; this screen only shows its errors.
class ConfirmerScreen extends ConsumerStatefulWidget {
  const ConfirmerScreen({super.key, required this.ligneId});

  final String ligneId;

  @override
  ConsumerState<ConfirmerScreen> createState() => _ConfirmerScreenState();
}

class _ConfirmerScreenState extends ConsumerState<ConfirmerScreen> {
  bool _envoi = false;
  FileError? _erreur;

  Future<void> _confirmer(String passageId) async {
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      final id = await ref
          .read(mesReservationsProvider.notifier)
          .reserver(passageId);
      if (!mounted) return;
      context.pushReplacement(AppRoutes.voyageurTicket(id));
    } on FileAttenteException catch (e) {
      if (!mounted) return;
      setState(() {
        _envoi = false;
        _erreur = e.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final id = widget.ligneId;
    final live = ref.watch(lignesLiveProvider(id));
    final v = live.value;
    final ligne = v?.lignes[id];
    final tete = v?.teteDe(id);
    final duree = ref.watch(dureeReservationProvider).value;
    final enCours = ref.watch(
      mesReservationsProvider.select((s) => s.value?.enCours?.id),
    );
    final online = ref.isOnline;

    final Widget body;
    Widget? barre;
    if (v == null && live.hasError) {
      body = LoadErrorView(
        error: live.error!,
        onRetry: () => ref.invalidate(lignesLiveProvider(id)),
      );
    } else if (v == null) {
      body = ListView(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        children: const [
          LLSkeleton(height: LLSize.skeletonHero, radius: LLRadius.md),
        ],
      );
    } else if (ligne == null) {
      body = StatusView(icon: Icons.block_outlined, title: l10n.lineNotFound);
    } else {
      final ouvert =
          tete != null && tete.etat == 'EN_REMPLISSAGE' && !tete.complet;
      final eta = estimationTete(v.historiqueDe(id), tete, DateTime.now());
      final raison = switch (tete) {
        null => l10n.reserveDisabledNoHead,
        _ when !ouvert => l10n.reserveDisabledComplet,
        _ when !online => l10n.reserveDisabledOffline,
        _ => null,
      };
      body = ListView(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        children: [
          // Summary card: header, 6px red stripe, rows.
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(LLRadius.md),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LLText.overlineCase(context, ligne.stationNom),
                        style: LLText.overline.copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: LLSpace.s4),
                      Text(
                        nomLigne(l10n, ligne.villeDepart, ligne.villeArrivee),
                        style: LLText.title2.copyWith(color: c.ink),
                      ),
                    ],
                  ),
                ),
                Container(height: LLSize.stripe, color: c.brandRed),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: LLSpace.s16,
                    vertical: LLSpace.s8,
                  ),
                  child: Column(
                    children: [
                      InfoRow(
                        label: l10n.rowLouage,
                        value: PlateText(
                          tete?.immatriculation ?? '—',
                          style: LLText.label.copyWith(color: c.ink),
                        ),
                      ),
                      InfoRow(
                        label: l10n.rowPlacesOccupees,
                        value: tete == null
                            ? const Text('—')
                            : SeatIndicator(
                                occupied: tete.placesOccupees,
                                capacity: tete.capacite,
                              ),
                      ),
                      InfoRow(
                        label: l10n.etaLabel,
                        value: Text(
                          eta == null ? '—' : l10n.etaTime(eta.heure),
                          textDirection: TextDirection.ltr,
                          style: LLText.label.copyWith(color: c.ink),
                        ),
                      ),
                      InfoRow(
                        label: l10n.rowPlacesReservees,
                        value: Text(
                          '1',
                          textDirection: TextDirection.ltr,
                          style: LLText.label.copyWith(color: c.ink),
                        ),
                      ),
                      Divider(height: LLSpace.s8, color: c.border),
                      InfoRow(
                        label: l10n.rowAPayer,
                        value: Text(
                          formatTarif(l10n, ligne.tarif),
                          key: const ValueKey('b5-fare'),
                          textDirection: TextDirection.ltr,
                          style: LLText.title3.copyWith(color: c.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LLSpace.s16),
          InfoBox(
            icon: Icons.schedule,
            text: duree == null
                ? l10n.reservationHoldInfoNoN
                : l10n.reservationHoldInfo(duree),
          ),
          const SizedBox(height: LLSpace.s12),
          Text(
            l10n.reservationRules,
            style: LLText.caption.copyWith(color: c.inkMuted),
          ),
        ],
      );
      // Sticky bar: the error and the one black action stay in reach.
      barre = Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: BorderDirectional(top: BorderSide(color: c.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              LLSpace.s16,
              LLSpace.s12,
              LLSpace.s16,
              LLSpace.s8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_erreur case final e?) ...[
                  LLBanner(
                    key: const ValueKey('b5-error'),
                    kind: LLBannerKind.error,
                    message: fileErrorMessage(l10n, e),
                  ),
                  if (e == FileError.reservationDejaEnCours && enCours != null)
                    LLButton(
                      variant: LLButtonVariant.text,
                      label: l10n.showTicket,
                      onPressed: () => context.pushReplacement(
                        AppRoutes.voyageurTicket(enCours),
                      ),
                    ),
                  const SizedBox(height: LLSpace.s12),
                ] else if (raison != null) ...[
                  LLBanner(kind: LLBannerKind.warn, message: raison),
                  const SizedBox(height: LLSpace.s12),
                ],
                LLButton(
                  key: const ValueKey('confirm-button'),
                  label: l10n.confirmReservation,
                  loading: _envoi,
                  onPressed: raison != null
                      ? null
                      : () => _confirmer(tete!.passageId),
                ),
                const SizedBox(height: LLSpace.s8),
                LLButton(
                  variant: LLButtonVariant.text,
                  label: l10n.cancel,
                  onPressed: _envoi ? null : () => context.pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: LLAppBar(title: l10n.reserveTitle),
      bottomNavigationBar: barre,
      body: SafeArea(
        bottom: barre == null,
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
