import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';

/// Temporary screen of an agent action not built yet (D4 add a louage,
/// D5 new chauffeur).
class AgentPlaceholderScreen extends StatelessWidget {
  const AgentPlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
  });

  final String Function(AppLocalizations l10n) title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: LLAppBar(title: title(l10n)),
      body: SafeArea(
        child: StatusView(
          icon: icon,
          title: l10n.comingSoonTitle,
          message: l10n.comingSoon,
        ),
      ),
    );
  }
}
