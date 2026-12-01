import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tarif.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/seat_indicator.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../data/file_error.dart';
import '../data/passage.dart';
import '../logic/chauffeur_providers.dart';
import 'chauffeur_home_screen.dart';
import 'file_error_message.dart';
import 'widgets/chauffeur_scaffold.dart';
import '../../../core/widgets/label_value_row.dart';

/// C6 — my louage is full (COMPLET).
///
/// a) ready: every reservation scanned → "Confirmer le départ".
/// b) blocked: a reservation is not scanned yet ([departBloque]) → scan it,
///    departure disabled. Switches back to a) on the Realtime refetch when
///    it is scanned. If it expires instead, its seat is freed and the home
///    moves to C4 (7/8).
class CompletView extends ConsumerStatefulWidget {
  const CompletView({super.key, required this.accueil});

  final ChauffeurAccueil accueil;

  @override
  ConsumerState<CompletView> createState() => _CompletViewState();
}

class _CompletViewState extends ConsumerState<CompletView> {
  /// Re-evaluates "expire dans N min".
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(compteAReboursTick, (_) {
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
    final l10n = AppLocalizations.of(context);
    final accueil = widget.accueil;
    final passage = accueil.passage!;
    final plate = accueil.louage!.immatriculation;
    final refus = ref.watch(departRefuseProvider);
    final bloque = departBloque(accueil, refus);
    return ChauffeurScaffold(
      title: ligneDe(l10n, passage),
      subtitle: l10n.headOfQueueSubtitle(PlateText.isolate(plate)),
      board: true,
      live: accueil,
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(chauffeurAccueilProvider.notifier).rafraichir(),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          children: bloque
              ? _bloque(context, accueil, refus)
              : _pret(context, accueil),
        ),
      ),
    );
  }

  /// a) Ready to leave.
  List<Widget> _pret(BuildContext context, ChauffeurAccueil accueil) {
    final l10n = AppLocalizations.of(context);
    final passage = accueil.passage!;
    final scannees = accueil.reservationsScannees;
    final online = ref.isOnline;
    return [
      Card(
        key: const ValueKey('c6-pret'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SeatIndicator(
                  occupied: passage.placesOccupees,
                  capacity: passage.capacite,
                  size: SeatIndicatorSize.board,
                ),
              ),
              const SizedBox(height: LLSpace.s16),
              const StatusChip(state: ChipState.complet),
            ],
          ),
        ),
      ),
      const SizedBox(height: LLSpace.s16),
      Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: LLSpace.s16,
            vertical: LLSpace.s8,
          ),
          child: Column(
            children: [
              LabelValueRow(
                label: l10n.departResaScannees,
                value: scannees == 0
                    ? l10n.departAucuneReservation
                    : '$scannees/$scannees',
                ltr: scannees > 0,
                valueKey: const ValueKey('c6-scannees'),
              ),
              const Divider(height: 1),
              LabelValueRow(
                label: l10n.departPassagers,
                value: l10n.departPassagersValeur(
                  passage.placesOccupees,
                  formatTarif(l10n, passage.placesOccupees * passage.tarif),
                ),
                valueKey: const ValueKey('c6-passagers'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: LLSpace.s16),
      InfoBox(icon: Icons.low_priority, text: l10n.departSuivantEnTete),
      const SizedBox(height: LLSpace.s24),
      LLButton(
        key: const ValueKey('c6-confirmer'),
        driver: true,
        icon: Icons.check,
        label: l10n.confirmDepart,
        onPressed: online ? () => _confirmer(context, accueil) : null,
      ),
    ];
  }

  /// b) Blocked by reservations not scanned yet.
  List<Widget> _bloque(
    BuildContext context,
    ChauffeurAccueil accueil,
    DepartRefuse? refus,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final passage = accueil.passage!;
    final online = ref.isOnline;
    final now = DateTime.now();
    final enAttente = accueil.reservationsAScanner;
    String restant(DateTime exp) =>
        l10n.dansMinutes(minutesRestantes(exp, now));
    final lignes = [
      for (final r in enAttente)
        l10n.departBloqueLigne(
          nomVoyageur(l10n, r.prenom, r.initiale),
          r.expiration.toLocal(),
          restant(r.expiration),
        ),
      // Known only from the RESERVATION_EN_ATTENTE refusal.
      if (enAttente.isEmpty)
        if (refus?.expiration case final exp?)
          l10n.departBloqueLigneSansNom(exp.toLocal(), restant(exp)),
    ];
    return [
      Card(
        key: const ValueKey('c6-bloque'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SeatIndicator(
                    occupied: passage.placesOccupees,
                    capacity: passage.capacite,
                    size: SeatIndicatorSize.large,
                  ),
                ),
              ),
              const SizedBox(width: LLSpace.s8),
              const StatusChip(state: ChipState.complet),
            ],
          ),
        ),
      ),
      const SizedBox(height: LLSpace.s16),
      Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          key: const ValueKey('c6-alerte'),
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          decoration: BoxDecoration(
            color: c.seatFewTint,
            borderRadius: BorderRadius.circular(LLRadius.md),
            border: Border.all(color: c.seatFew),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, color: c.seatFew),
              const SizedBox(width: LLSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.departBloqueTitre(
                        enAttente.isEmpty ? 1 : enAttente.length,
                      ),
                      style: LLText.title3.copyWith(color: c.ink),
                    ),
                    for (final ligne in lignes) ...[
                      const SizedBox(height: LLSpace.s4),
                      Text(ligne, style: LLText.bodyLg.copyWith(color: c.ink)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: LLSpace.s12),
      InfoBox(icon: Icons.support_agent, text: l10n.departBloqueAgent),
      const SizedBox(height: LLSpace.s24),
      LLButton(
        key: const ValueKey('c6-scanner'),
        driver: true,
        icon: Icons.qr_code_scanner,
        label: l10n.scanReservation,
        onPressed: online ? () => ouvrirScanReservation(context, ref) : null,
      ),
      const SizedBox(height: LLSpace.s8),
      LLButton(
        key: const ValueKey('c6-confirmer-desactive'),
        driver: true,
        variant: LLButtonVariant.outline,
        icon: Icons.check,
        label: l10n.confirmDepart,
        onPressed: null,
      ),
    ];
  }

  Future<void> _confirmer(BuildContext context, ChauffeurAccueil a) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _ConfirmerDepartSheet(
          passage: a.passage!,
          plate: a.louage!.immatriculation,
        ),
      );
}

/// "Confirmer le départ ?" — calls `confirmer_depart`. On success the
/// refetch shows "Bon voyage"; a RESERVATION_EN_ATTENTE refusal closes the
/// sheet and puts C6 in its blocked state; other refusals stay here.
class _ConfirmerDepartSheet extends ConsumerStatefulWidget {
  const _ConfirmerDepartSheet({required this.passage, required this.plate});

  final Passage passage;
  final String plate;

  @override
  ConsumerState<_ConfirmerDepartSheet> createState() =>
      _ConfirmerDepartSheetState();
}

class _ConfirmerDepartSheetState extends ConsumerState<_ConfirmerDepartSheet> {
  bool _busy = false;
  FileError? _error;

  Future<void> _confirmer() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final accueil = ref.read(chauffeurAccueilProvider.notifier);
    try {
      await ref
          .read(chauffeurRepositoryProvider)
          .confirmerDepart(widget.passage.id);
      if (mounted) Navigator.of(context).pop();
      await accueil.rafraichir();
    } on FileAttenteException catch (e) {
      if (!mounted) return;
      if (e.error == FileError.reservationEnAttente) {
        ref.read(departRefuseProvider.notifier).refuse(e.expiration);
        Navigator.of(context).pop();
        unawaited(accueil.rafraichir());
        return;
      }
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final online = ref.isOnline;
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
              l10n.confirmDepartTitle,
              style: LLText.title2.copyWith(color: c.ink),
            ),
            const SizedBox(height: LLSpace.s8),
            Text(
              l10n.confirmDepartBody(
                PlateText.isolate(widget.plate),
                ligneDe(l10n, widget.passage),
                widget.passage.placesOccupees,
              ),
              style: LLText.bodyLg.copyWith(color: c.inkMuted),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: LLSpace.s16),
              LLBanner(
                key: const ValueKey('c6-confirmer-erreur'),
                kind: LLBannerKind.error,
                message: fileErrorMessage(l10n, error),
              ),
            ],
            const SizedBox(height: LLSpace.s24),
            LLButton(
              key: const ValueKey('c6-confirmer-oui'),
              driver: true,
              icon: Icons.check,
              label: l10n.confirmDepart,
              loading: _busy,
              onPressed: online ? _confirmer : null,
            ),
            const SizedBox(height: LLSpace.s8),
            LLButton(
              driver: true,
              variant: LLButtonVariant.text,
              label: l10n.cancel,
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
