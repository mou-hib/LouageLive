import '../../l10n/app_localizations.dart';

/// A city name as stored in the database (French), in the app language:
/// "Sousse" → "سوسة" in Arabic. Unknown cities are shown as stored.
String nomVille(AppLocalizations l10n, String ville) => l10n.villeNom(ville);

/// "Tunis → Sousse" / "تونس ← سوسة".
String nomLigne(AppLocalizations l10n, String depart, String arrivee) =>
    l10n.ligneLabel(nomVille(l10n, depart), nomVille(l10n, arrivee));
