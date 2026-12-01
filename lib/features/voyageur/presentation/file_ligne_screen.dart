import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tarif.dart';
import '../../../core/format/ville.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/ll_skeleton.dart';
import '../../../core/widgets/louage_card.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/seat_indicator.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../data/voyageur_models.dart';
import '../logic/eta.dart';
import '../logic/lignes_live.dart';
import '../logic/reservations.dart';
import '../logic/voyageur_providers.dart';
import 'widgets/voyageur_widgets.dart';

/// B4 — one line's queue, live: the head louage (seats, ETA, free seats),
/// the louages behind it, and "Réserver une place".
///
/// Every part selects only what it shows from the live snapshot: a +1 on
/// the head rebuilds the hero and the reserve bar, never the rows behind.
class FileLigneScreen extends ConsumerStatefulWidget {
  const FileLigneScreen({super.key, required this.ligneId});

  final String ligneId;

  @override
  ConsumerState<FileLigneScreen> createState() => _FileLigneScreenState();
}

class _FileLigneScreenState extends ConsumerState<FileLigneScreen> {
  @override
  void initState() {
    super.initState();
    // Remembered for "Mes lignes" (B2).
    Future.microtask(
      () => ref.read(lignesRecentesProvider.notifier).ajouter(widget.ligneId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cle = widget.ligneId;
    final (charge, erreur, ligne) = ref.watch(
      lignesLiveProvider(cle).select(
        (s) => (s.hasValue, s.hasValue ? null : s.error, s.value?.lignes[cle]),
      ),
    );

    final Widget body;
    if (erreur != null) {
      body = LoadErrorView(
        error: erreur,
        onRetry: () => ref.invalidate(lignesLiveProvider(cle)),
      );
    } else if (!charge) {
      body = const _Squelette();
    } else if (ligne == null) {
      body = StatusView(icon: Icons.block_outlined, title: l10n.lineNotFound);
    } else {
      body = RefreshIndicator(
        onRefresh: () =>
            ref.read(lignesLiveProvider(cle).notifier).rafraichir(),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          children: [
            _Hero(ligneId: cle),
            const SizedBox(height: LLSpace.s32),
            SectionTitle(l10n.nextInQueue),
            const SizedBox(height: LLSpace.s12),
            _Suivants(ligneId: cle),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: LLAppBar(
        title: ligne == null
            ? ''
            : nomLigne(l10n, ligne.villeDepart, ligne.villeArrivee),
        subtitle: ligne?.stationNom,
        board: true,
        trailing: [if (charge) AppBarLiveBadge(cle: cle)],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const VoyageurOfflineBanner(),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: ligne == null ? null : _BarreReserver(ligne: ligne),
    );
  }
}

class _Squelette extends StatelessWidget {
  const _Squelette();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsetsDirectional.all(LLSpace.s16),
    physics: const NeverScrollableScrollPhysics(),
    children: const [
      LLSkeleton(height: LLSize.skeletonHero, radius: LLRadius.md),
      SizedBox(height: LLSpace.s32),
      LLSkeleton(height: LLSize.skeletonLine, radius: LLRadius.md),
    ],
  );
}

/// The head of the queue (or an empty-queue card).
class _Hero extends ConsumerWidget {
  const _Hero({required this.ligneId});

  final String ligneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tete = ref.watch(
      lignesLiveProvider(ligneId).select((s) => s.value?.teteDe(ligneId)),
    );
    return AnimatedSwitcher(
      duration: LLMotion.base(context),
      switchInCurve: LLMotion.decel,
      switchOutCurve: LLMotion.accel,
      // A new head (the previous one left) cross-fades in; seat changes
      // of the same louage keep the same child and only the dots animate.
      child: tete == null
          ? const _FileVide(key: ValueKey('file-vide'))
          : _HeroCard(
              key: ValueKey(tete.passageId),
              ligneId: ligneId,
              tete: tete,
            ),
    );
  }
}

class _FileVide extends StatelessWidget {
  const _FileVide({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return TapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.noLouageInQueue,
            style: LLText.title3.copyWith(color: c.ink),
          ),
          const SizedBox(height: LLSpace.s8),
          Text(
            l10n.queueEmptyMessage,
            style: LLText.body.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({super.key, required this.ligneId, required this.tete});

  final String ligneId;
  final LouageEnFile tete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return TapCard(
      strong: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // brandRed = head-of-queue badge.
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: LLSpace.s8,
                        vertical: LLSpace.s4,
                      ),
                      decoration: BoxDecoration(
                        color: c.brandRed,
                        borderRadius: BorderRadius.circular(LLRadius.sm),
                      ),
                      child: Text(
                        LLText.overlineCase(context, l10n.queueHead),
                        style: LLText.overline.copyWith(
                          color: LLColors.onBrandRed,
                        ),
                      ),
                    ),
                    const SizedBox(height: LLSpace.s8),
                    PlateText(
                      tete.immatriculation,
                      style: LLText.title2.copyWith(color: c.ink),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: LLSpace.s8),
              Flexible(
                child: StatusChip.passage(
                  tete.etat,
                  occupied: tete.placesOccupees,
                  capacity: tete.capacite,
                ),
              ),
            ],
          ),
          const SizedBox(height: LLSpace.s24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SeatIndicator(
              key: const ValueKey('hero-seats'),
              occupied: tete.placesOccupees,
              capacity: tete.capacite,
              size: SeatIndicatorSize.hero,
            ),
          ),
          const SizedBox(height: LLSpace.s24),
          Divider(height: 1, color: c.border),
          const SizedBox(height: LLSpace.s16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _EtaFigure(ligneId: ligneId)),
              const SizedBox(width: LLSpace.s16),
              Expanded(
                child: _PlacesFigure(ligneId: ligneId, tete: tete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "DÉPART ESTIMÉ": 40px time + "dans ~N min", or "—". Re-reads the clock
/// every 30 s.
class _EtaFigure extends ConsumerStatefulWidget {
  const _EtaFigure({required this.ligneId});

  final String ligneId;

  @override
  ConsumerState<_EtaFigure> createState() => _EtaFigureState();
}

class _EtaFigureState extends ConsumerState<_EtaFigure> {
  late final Timer _horloge;

  @override
  void initState() {
    super.initState();
    _horloge = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _horloge.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.ligneId;
    final (historique, tete) = ref.watch(
      lignesLiveProvider(id).select(
        (s) => (
          s.value?.historiqueDe(id) ?? const HistoriqueLigne([]),
          s.value?.teteDe(id),
        ),
      ),
    );
    final eta = estimationTete(historique, tete, DateTime.now());
    return _Figure(
      label: l10n.etaLabel,
      value: eta == null ? '—' : l10n.etaTime(eta.heure),
      caption: switch (eta) {
        null => l10n.etaNoData,
        EstimationDepart(minutes: 0) => l10n.etaImminent,
        final e => l10n.etaIn(e.minutes),
      },
      valueKey: const ValueKey('eta-value'),
    );
  }
}

class _PlacesFigure extends ConsumerWidget {
  const _PlacesFigure({required this.ligneId, required this.tete});

  final String ligneId;
  final LouageEnFile tete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tarif = ref.watch(
      lignesLiveProvider(ligneId)
          .select((s) => s.value?.lignes[ligneId]?.tarif),
    );
    return _Figure(
      label: l10n.freeSeatsLabel,
      value: '${tete.placesLibres}',
      caption: tarif == null ? '' : formatTarif(l10n, tarif),
      valueKey: const ValueKey('free-seats-value'),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.caption,
    required this.valueKey,
  });

  final String label;
  final String value;
  final String caption;
  final Key valueKey;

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
          // Times and counts stay LTR in Arabic.
          Text(
            value,
            key: valueKey,
            textDirection: TextDirection.ltr,
            style: LLText.boardLg.copyWith(color: c.ink),
          ),
          Text(caption, style: LLText.caption.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}

/// Passage ids of the louages behind the head, compared by value.
@immutable
class _Ids {
  const _Ids(this.ids);

  final List<String> ids;

  @override
  bool operator ==(Object other) => other is _Ids && listEquals(other.ids, ids);

  @override
  int get hashCode => Object.hashAll(ids);
}

/// "ENSUITE DANS LA FILE": ranks 2, 3… One row per louage, each watching
/// only its own entry.
class _Suivants extends ConsumerWidget {
  const _Suivants({required this.ligneId});

  final String ligneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final ids = ref.watch(
      lignesLiveProvider(ligneId).select(
        (s) => _Ids([
          for (final l in s.value?.fileDe(ligneId).skip(1) ?? <LouageEnFile>[])
            l.passageId,
        ]),
      ),
    );
    if (ids.ids.isEmpty) {
      return Text(
        l10n.nextInQueueEmpty,
        style: LLText.body.copyWith(color: c.inkMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final id in ids.ids)
          Padding(
            key: ValueKey(id),
            padding: const EdgeInsetsDirectional.only(bottom: LLSpace.s8),
            child: _Suivant(ligneId: ligneId, passageId: id),
          ),
      ],
    );
  }
}

class _Suivant extends ConsumerWidget {
  const _Suivant({required this.ligneId, required this.passageId});

  final String ligneId;
  final String passageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = ref.watch(
      lignesLiveProvider(ligneId).select(
        (s) => s.value
            ?.fileDe(ligneId)
            .where((l) => l.passageId == passageId)
            .firstOrNull,
      ),
    );
    if (l == null) return const SizedBox.shrink();
    return LouageCard(
      rank: l.rang,
      plate: l.immatriculation,
      state: l.etat,
      occupied: l.placesOccupees,
      capacity: l.capacite,
    );
  }
}

/// Sticky bottom bar: the one black action of B4. Disabled, with the
/// reason above it, while the head is full, the queue is empty or the
/// phone is offline.
class _BarreReserver extends ConsumerWidget {
  const _BarreReserver({required this.ligne});

  final LigneInfo ligne;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final tete = ref.watch(
      lignesLiveProvider(ligne.id).select((s) {
        final t = s.value?.teteDe(ligne.id);
        if (t == null || t.etat == 'EN_ATTENTE') return _Tete.aucune;
        return t.complet ? _Tete.complete : _Tete.ouverte;
      }),
    );
    final online = ref.isOnline;
    // A pending reservation: the button opens its ticket (B6) instead.
    final ticket = ref.watch(
      mesReservationsProvider.select((s) => s.value?.enCours?.id),
    );
    final raison = switch (tete) {
      _ when ticket != null => null,
      _Tete.aucune => l10n.reserveDisabledNoHead,
      _Tete.complete => l10n.reserveDisabledComplet,
      _Tete.ouverte when !online => l10n.reserveDisabledOffline,
      _Tete.ouverte => null,
    };
    return Container(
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
            LLSpace.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (raison != null) ...[
                Text(
                  raison,
                  key: const ValueKey('reserve-reason'),
                  textAlign: TextAlign.center,
                  style: LLText.caption.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: LLSpace.s8),
              ],
              LLButton(
                key: const ValueKey('reserve-button'),
                icon: ticket == null ? null : Icons.qr_code_2,
                label: ticket == null
                    ? l10n.reserveSeat(formatTarif(l10n, ligne.tarif))
                    : l10n.showTicket,
                onPressed: switch ((ticket, raison)) {
                  (final id?, _) => () => context.push(
                    AppRoutes.voyageurTicket(id),
                  ),
                  (null, null) => () => context.push(
                    AppRoutes.voyageurReserver(ligne.id),
                  ),
                  _ => null,
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Tete { aucune, ouverte, complete }
