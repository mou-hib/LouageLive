import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/tarif.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../data/reservation_passage.dart';
import '../logic/chauffeur_providers.dart';
import 'file_error_message.dart';
import 'widgets/centered_message.dart';

/// C7 — my departures today: count, passengers, then one row per
/// departure (time, line, seats · reservations, fares collected).
class MesDepartsScreen extends ConsumerWidget {
  const MesDepartsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final departs = ref.watch(mesDepartsProvider);
    return Scaffold(
      appBar: LLAppBar(title: l10n.myDepartures),
      body: SafeArea(
        child: switch (departs) {
          AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(mesDepartsProvider.future),
            child: ListView(
              padding: const EdgeInsetsDirectional.all(LLSpace.s16),
              children: [
                _Resume(departs: value),
                const SizedBox(height: LLSpace.s16),
                if (value.isEmpty)
                  Text(
                    l10n.departsVide,
                    key: const ValueKey('c7-vide'),
                    textAlign: TextAlign.center,
                    style: LLText.bodyLg.copyWith(
                      color: LLColors.of(context).inkMuted,
                    ),
                  )
                else
                  for (final d in value) ...[
                    _DepartTile(depart: d),
                    const SizedBox(height: LLSpace.s12),
                  ],
              ],
            ),
          ),
          AsyncError(:final error) => CenteredMessage(
            icon: Icons.error_outline,
            tone: StatusTone.error,
            text: fileErrorMessage(l10n, fileErrorOf(error)),
            action: LLButton(
              driver: true,
              icon: Icons.refresh,
              label: l10n.retry,
              onPressed: () => ref.invalidate(mesDepartsProvider),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Resume extends StatelessWidget {
  const _Resume({required this.departs});

  final List<Depart> departs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final passagers = departs.fold(0, (n, d) => n + d.placesOccupees);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LLText.overlineCase(context, l10n.departsAujourdhui),
              style: LLText.overline.copyWith(color: c.inkMuted),
            ),
            const SizedBox(height: LLSpace.s4),
            Text(
              l10n.departsCount(departs.length),
              key: const ValueKey('c7-count'),
              style: LLText.title1.copyWith(color: c.ink),
            ),
            Text(
              l10n.passagersCount(passagers),
              key: const ValueKey('c7-passagers'),
              style: LLText.bodyLg.copyWith(color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartTile extends StatelessWidget {
  const _DepartTile({required this.depart});

  final Depart depart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(LLSpace.s16),
        child: Row(
          children: [
            Text(
              l10n.departHeure(depart.heureDepart.toLocal()),
              textDirection: TextDirection.ltr,
              style: LLText.title2.copyWith(color: c.ink),
            ),
            const SizedBox(width: LLSpace.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ligneLabel(depart.stationVille, depart.villeArrivee),
                    style: LLText.title3.copyWith(color: c.ink),
                  ),
                  Text(
                    l10n.departDetail(
                      depart.placesOccupees,
                      depart.capacite,
                      depart.reservations,
                    ),
                    style: LLText.body.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: LLSpace.s8),
            Text(
              formatTarif(l10n, depart.total),
              textDirection: TextDirection.ltr,
              style: LLText.title3.copyWith(color: c.ink),
            ),
          ],
        ),
      ),
    );
  }
}
