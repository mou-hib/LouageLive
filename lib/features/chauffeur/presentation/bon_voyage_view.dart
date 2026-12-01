import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../logic/chauffeur_providers.dart';
import 'chauffeur_home_screen.dart';
import 'widgets/chauffeur_scaffold.dart';

/// Just left (PARTI): "Bon voyage !", then C1 after [bonVoyagePendant] or
/// on "Retour à l'accueil".
class BonVoyageView extends ConsumerStatefulWidget {
  const BonVoyageView({super.key, required this.accueil});

  final ChauffeurAccueil accueil;

  @override
  ConsumerState<BonVoyageView> createState() => _BonVoyageViewState();
}

class _BonVoyageViewState extends ConsumerState<BonVoyageView> {
  late final Timer _retour;

  @override
  void initState() {
    super.initState();
    _retour = Timer(bonVoyagePendant, _fermer);
  }

  @override
  void dispose() {
    _retour.cancel();
    super.dispose();
  }

  void _fermer() {
    if (mounted) ref.read(chauffeurAccueilProvider.notifier).fermerBonVoyage();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final passage = widget.accueil.passage!;
    return ChauffeurScaffold(
      title: l10n.chauffeurHomeTitle,
      body: StatusView(
        icon: Icons.check_circle_outline,
        tone: StatusTone.success,
        title: l10n.bonVoyageTitre,
        message: l10n.bonVoyageMessage(
          ligneDe(l10n, passage),
          passage.placesOccupees,
        ),
        extra: InfoBox(icon: Icons.low_priority, text: l10n.bonVoyageSuivant),
        primary: LLButton(
          key: const ValueKey('bon-voyage-retour'),
          driver: true,
          label: l10n.backToHome,
          onPressed: _fermer,
        ),
      ),
    );
  }
}
