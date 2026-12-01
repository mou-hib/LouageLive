import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Neutral information box (icon + bodyLg text).
class InfoBox extends StatelessWidget {
  const InfoBox({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(LLSpace.s16),
      decoration: BoxDecoration(
        color: c.neutralTint,
        borderRadius: BorderRadius.circular(LLRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.ink),
          const SizedBox(width: LLSpace.s12),
          Expanded(
            child: Text(text, style: LLText.bodyLg.copyWith(color: c.ink)),
          ),
        ],
      ),
    );
  }
}
