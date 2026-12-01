import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';

/// "Label ........ value" row of the chauffeur sheets and cards (C5, C6).
/// [ltr] keeps numbers, fares and counts left-to-right in Arabic.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.ltr = false,
    this.valueKey,
  });

  final String label;
  final String value;
  final bool ltr;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: LLSpace.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: LLText.bodyLg.copyWith(color: c.inkMuted),
            ),
          ),
          const SizedBox(width: LLSpace.s12),
          Flexible(
            child: Text(
              value,
              key: valueKey,
              textAlign: TextAlign.end,
              textDirection: ltr ? TextDirection.ltr : null,
              style: LLText.title3.copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Mouhib M." — what the chauffeur may know of a voyageur.
String nomVoyageur(AppLocalizations l10n, String? prenom, String? initiale) =>
    switch ((prenom, initiale)) {
      (final p?, final i?) => l10n.voyageurNom(p, i),
      (final p?, null) => p,
      (null, _) => l10n.voyageurSansNom,
    };
