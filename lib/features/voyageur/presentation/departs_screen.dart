import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/ville.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../logic/lignes_live.dart';
import '../logic/voyageur_providers.dart';
import 'widgets/ligne_cards.dart';
import 'widgets/voyageur_widgets.dart';

/// B3 — departures of a station (optionally towards one city): one live
/// card per line.
class DepartsScreen extends ConsumerWidget {
  const DepartsScreen({super.key, required this.stationId, this.vers});

  final String stationId;

  /// Arrival city; null = every line of the station.
  final String? vers;

  /// Skeleton cards shown while loading.
  static const _squelettes = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(lignesDeStationProvider(stationId));
    final lignes = [
      for (final l in async.value ?? const [])
        if (vers == null || l.villeArrivee == vers) l,
    ];
    final cle = cleLignes([for (final l in lignes) l.id]);
    // The station of the title: from its lines, or the station list (a
    // station without any line).
    final station = switch (async.value?.firstOrNull) {
      final l? => (nom: l.stationNom, ville: l.villeDepart),
      null => switch (ref
          .watch(stationsProvider)
          .value
          ?.where((s) => s.id == stationId)
          .firstOrNull) {
        final s? => (nom: s.nom, ville: s.ville),
        null => null,
      },
    };

    final Widget body;
    if (async.value == null && async.hasError) {
      body = LoadErrorView(
        error: async.error!,
        onRetry: () => ref.invalidate(lignesDeStationProvider(stationId)),
      );
    } else if (async.value == null) {
      body = const _Squelettes(count: _squelettes);
    } else if (lignes.isEmpty) {
      body = StatusView(
        icon: Icons.directions_bus_outlined,
        title: l10n.departuresEmptyTitle,
        message: l10n.departuresEmptyMessage,
      );
    } else {
      body = _Liste(
        cle: cle,
        ids: [for (final l in lignes) l.id],
        ville: station?.ville,
      );
    }

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.departuresTitle(station?.nom ?? ''),
        board: true,
        trailing: [if (lignes.isNotEmpty) AppBarLiveBadge(cle: cle)],
      ),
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

class _Liste extends ConsumerWidget {
  const _Liste({required this.cle, required this.ids, required this.ville});

  final String cle;
  final List<String> ids;
  final String? ville;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final erreur = ref.watch(
      lignesLiveProvider(cle).select((s) => s.hasValue ? null : s.error),
    );
    if (erreur != null) {
      return LoadErrorView(
        error: erreur,
        onRetry: () => ref.invalidate(lignesLiveProvider(cle)),
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(lignesLiveProvider(cle).notifier).rafraichir(),
      child: ListView(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        children: [
          if (ville case final v?)
            Text(
              l10n.departuresSummary(ids.length, nomVille(l10n, v)),
              style: LLText.body.copyWith(color: c.inkMuted),
            ),
          const SizedBox(height: LLSpace.s16),
          for (final id in ids) ...[
            LigneDepartCard(key: ValueKey(id), cle: cle, ligneId: id),
            const SizedBox(height: LLSpace.s12),
          ],
        ],
      ),
    );
  }
}

class _Squelettes extends StatelessWidget {
  const _Squelettes({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsetsDirectional.all(LLSpace.s16),
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < count; i++) ...[
        const LigneCardSkeleton(),
        const SizedBox(height: LLSpace.s12),
      ],
    ],
  );
}
