import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/tarif.dart';
import '../../../../core/format/ville.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ll_skeleton.dart';
import '../../../../core/widgets/seat_indicator.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/voyageur_models.dart';
import '../../logic/eta.dart';
import '../../logic/lignes_live.dart';
import 'voyageur_widgets.dart';

/// What a line card shows. Selected from the live snapshot: a card only
/// rebuilds when its own line changes (records compare field by field).
/// The ETA is computed in build from the clock, not selected: a selected
/// value is cached until the provider changes.
typedef _Vue = ({
  LigneInfo? ligne,
  LouageEnFile? tete,
  int enFile,
  HistoriqueLigne historique,
});

_Vue? _vue(AsyncValue<LignesLive> s, String ligneId) {
  final v = s.value;
  if (v == null) return null;
  final file = v.fileDe(ligneId);
  return (
    ligne: v.lignes[ligneId],
    tete: file.firstOrNull,
    enFile: file.length,
    historique: v.historiqueDe(ligneId),
  );
}

extension on _Vue {
  EstimationDepart? get eta => estimationTete(historique, tete, DateTime.now());
}

/// Re-reads the clock every 30 s so an ETA "now + N min" moves on even
/// when no event comes.
mixin _Horloge<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Timer? _horloge;

  @override
  void initState() {
    super.initState();
    _horloge = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _horloge?.cancel();
    super.dispose();
  }
}

/// Loading placeholder of a line card.
class LigneCardSkeleton extends StatelessWidget {
  const LigneCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) =>
      const LLSkeleton(height: LLSize.skeletonLine, radius: LLRadius.md);
}

/// B2 "Mes lignes": route, head louage seats, and the ETA or an amber
/// "1 place restante" chip.
class LigneMiniCard extends ConsumerStatefulWidget {
  const LigneMiniCard({super.key, required this.cle, required this.ligneId});

  final String cle;
  final String ligneId;

  @override
  ConsumerState<LigneMiniCard> createState() => _LigneMiniCardState();
}

class _LigneMiniCardState extends ConsumerState<LigneMiniCard>
    with _Horloge<LigneMiniCard> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final vue = ref.watch(
      lignesLiveProvider(widget.cle).select((s) => _vue(s, widget.ligneId)),
    );
    if (vue == null) return const LigneCardSkeleton();
    final ligne = vue.ligne;
    if (ligne == null) return const SizedBox.shrink(); // line deactivated
    final tete = vue.tete;
    final libres = tete?.placesLibres ?? 0;
    final Widget fin = switch (tete) {
      null => const SizedBox.shrink(),
      final t when t.complet => const StatusChip(state: ChipState.complet),
      _ when libres <= 2 => PlacesRestantesChip(count: libres),
      _ => Text(
        _eta(l10n, vue.eta),
        style: LLText.caption.copyWith(color: c.inkMuted),
      ),
    };
    return TapCard(
      onTap: () => context.push(AppRoutes.voyageurLigne(ligne.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            nomLigne(l10n, ligne.villeDepart, ligne.villeArrivee),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LLText.title3.copyWith(color: c.ink),
          ),
          Text(
            ligne.stationNom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LLText.caption.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: LLSpace.s12),
          Row(
            children: [
              if (tete == null)
                Expanded(
                  child: Text(
                    l10n.noLouageInQueue,
                    style: LLText.body.copyWith(color: c.inkMuted),
                  ),
                )
              else ...[
                SeatIndicator(
                  occupied: tete.placesOccupees,
                  capacity: tete.capacite,
                ),
                const SizedBox(width: LLSpace.s12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: fin,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// B3: one line leaving the station — destination, fare, the head
/// louage's seats and state, then the ETA and how many wait behind it.
class LigneDepartCard extends ConsumerStatefulWidget {
  const LigneDepartCard({super.key, required this.cle, required this.ligneId});

  final String cle;
  final String ligneId;

  @override
  ConsumerState<LigneDepartCard> createState() => _LigneDepartCardState();
}

class _LigneDepartCardState extends ConsumerState<LigneDepartCard>
    with _Horloge<LigneDepartCard> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final vue = ref.watch(
      lignesLiveProvider(widget.cle).select((s) => _vue(s, widget.ligneId)),
    );
    if (vue == null) return const LigneCardSkeleton();
    final ligne = vue.ligne;
    if (ligne == null) return const SizedBox.shrink();
    final tete = vue.tete;
    return TapCard(
      onTap: () => context.push(AppRoutes.voyageurLigne(ligne.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  nomVille(l10n, ligne.villeArrivee),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LLText.title2.copyWith(color: c.ink),
                ),
              ),
              const SizedBox(width: LLSpace.s8),
              Text(
                formatTarif(l10n, ligne.tarif),
                textDirection: TextDirection.ltr,
                style: LLText.title3.copyWith(color: c.ink),
              ),
            ],
          ),
          const SizedBox(height: LLSpace.s12),
          if (tete == null)
            Text(
              l10n.noLouageInQueue,
              style: LLText.body.copyWith(color: c.inkMuted),
            )
          else
            Row(
              children: [
                SeatIndicator(
                  occupied: tete.placesOccupees,
                  capacity: tete.capacite,
                ),
                const SizedBox(width: LLSpace.s12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: StatusChip.passage(
                      tete.etat,
                      occupied: tete.placesOccupees,
                      capacity: tete.capacite,
                    ),
                  ),
                ),
              ],
            ),
          if (tete != null) ...[
            const SizedBox(height: LLSpace.s12),
            Divider(height: 1, color: c.border),
            const SizedBox(height: LLSpace.s12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _eta(l10n, vue.eta),
                    style: LLText.caption.copyWith(color: c.ink),
                  ),
                ),
                if (vue.enFile > 1)
                  Text(
                    l10n.moreInQueue(vue.enFile - 1),
                    style: LLText.caption.copyWith(color: c.inkMuted),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _eta(AppLocalizations l10n, EstimationDepart? eta) => eta == null
    ? l10n.estimatedDepartureUnknown
    : l10n.estimatedDepartureAt(eta.heure);
