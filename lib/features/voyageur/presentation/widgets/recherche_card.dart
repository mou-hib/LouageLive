import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/ville.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/ll_button.dart';
import '../../../../core/widgets/ll_skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chauffeur/presentation/file_error_message.dart';
import '../../data/voyageur_models.dart';
import '../../logic/voyageur_providers.dart';

/// B2 search: "DE" (station), "VERS" (arrival city, optional), a swap
/// button, and the black "Voir les départs".
class RechercheCard extends ConsumerStatefulWidget {
  const RechercheCard({super.key});

  @override
  ConsumerState<RechercheCard> createState() => _RechercheCardState();
}

class _RechercheCardState extends ConsumerState<RechercheCard> {
  String? _stationId;
  String? _vers;

  StationInfo? _station(List<StationInfo> stations) {
    for (final s in stations) {
      if (s.id == _stationId) return s;
    }
    return stationInitiale(stations);
  }

  /// A station in [ville] (to leave from there after a swap).
  StationInfo? _stationDans(List<StationInfo> stations, String ville) {
    for (final s in stations) {
      if (s.ville == ville) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final async = ref.watch(stationsProvider);
    final stations = async.value;
    if (stations == null) {
      if (async.hasError) {
        return _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                fileErrorMessage(l10n, fileErrorOf(async.error!)),
                style: LLText.body.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: LLSpace.s12),
              LLButton(
                variant: LLButtonVariant.outline,
                label: l10n.retry,
                onPressed: () => ref.invalidate(stationsProvider),
              ),
            ],
          ),
        );
      }
      return const LLSkeleton(
        height: LLSize.skeletonSearch,
        radius: LLRadius.md,
      );
    }
    final station = _station(stations);
    final vers = station != null && station.destinations.contains(_vers)
        ? _vers
        : null;
    final retour = vers == null ? null : _stationDans(stations, vers);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Champ(
                      key: const ValueKey('search-from'),
                      label: l10n.searchFrom,
                      value: station?.nom ?? '',
                      icon: Icons.trip_origin,
                      onTap: () => _choisirStation(stations, station),
                    ),
                    Divider(height: LLSpace.s16, color: c.border),
                    _Champ(
                      key: const ValueKey('search-to'),
                      label: l10n.searchTo,
                      value: vers == null
                          ? l10n.searchToAll
                          : nomVille(l10n, vers),
                      muted: vers == null,
                      icon: Icons.place_outlined,
                      onTap: station == null
                          ? null
                          : () => _choisirVers(station, vers),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: LLSpace.s8),
              IconButton.outlined(
                key: const ValueKey('search-swap'),
                tooltip: l10n.searchSwap,
                icon: const Icon(Icons.swap_vert),
                onPressed: station == null || retour == null
                    ? null
                    : () => setState(() {
                        _stationId = retour.id;
                        _vers = retour.destinations.contains(station.ville)
                            ? station.ville
                            : null;
                      }),
              ),
            ],
          ),
          const SizedBox(height: LLSpace.s16),
          LLButton(
            label: l10n.seeDepartures,
            onPressed: station == null
                ? null
                : () => context.push(
                    AppRoutes.voyageurDeparts(station.id, vers: vers),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _choisirStation(
    List<StationInfo> stations,
    StationInfo? actuelle,
  ) async {
    final l10n = AppLocalizations.of(context);
    final choix = await _choisir<StationInfo>(
      context,
      title: l10n.chooseStation,
      options: [
        for (final s in stations)
          (s, s.nom, nomVille(l10n, s.ville), s.id == actuelle?.id),
      ],
    );
    if (choix case (final s?,) when mounted) {
      setState(() {
        _stationId = s.id;
        if (!s.destinations.contains(_vers)) _vers = null;
      });
    }
  }

  Future<void> _choisirVers(StationInfo station, String? actuelle) async {
    final l10n = AppLocalizations.of(context);
    final choix = await _choisir<String>(
      context,
      title: l10n.chooseDestination,
      options: [
        (null, l10n.searchToAll, null, actuelle == null),
        for (final v in station.destinations)
          (v, nomVille(l10n, v), null, v == actuelle),
      ],
    );
    if (choix case (final v,) when mounted) setState(() => _vers = v);
  }
}

/// Bottom sheet list. Returns null when dismissed, `(value,)` when an
/// option was picked (value itself may be null: "Toutes les destinations").
Future<(T?,)?> _choisir<T>(
  BuildContext context, {
  required String title,
  required List<(T?, String, String?, bool)> options,
}) => showModalBottomSheet<(T?,)>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) {
    final c = LLColors.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                LLSpace.s24,
                0,
                LLSpace.s24,
                LLSpace.s8,
              ),
              child: Text(title, style: LLText.title3.copyWith(color: c.ink)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (value, label, sub, selected) in options)
                    ListTile(
                      contentPadding: const EdgeInsetsDirectional.symmetric(
                        horizontal: LLSpace.s24,
                      ),
                      title: Text(label),
                      subtitle: sub == null ? null : Text(sub),
                      trailing: selected
                          ? Icon(Icons.check, color: c.ink)
                          : null,
                      selected: selected,
                      onTap: () => Navigator.of(context).pop((value,)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(LLSpace.s16),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(LLRadius.md),
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

/// One tappable field: overline label + value.
class _Champ extends StatelessWidget {
  const _Champ({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Semantics(
      button: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LLRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LLSize.tapMin),
          child: Row(
            children: [
              Icon(icon, color: c.inkMuted),
              const SizedBox(width: LLSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      LLText.overlineCase(context, label),
                      style: LLText.overline.copyWith(color: c.inkMuted),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LLText.bodyLg.copyWith(
                        color: muted ? c.inkMuted : c.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
