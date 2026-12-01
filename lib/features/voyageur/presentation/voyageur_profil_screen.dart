import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/language_switch_button.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/logic/auth_providers.dart';
import '../logic/voyageur_providers.dart';

/// Profil tab: the former voyageur home (account, language, logout) in the
/// "Louage blanc" style.
class VoyageurProfilScreen extends ConsumerWidget {
  const VoyageurProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final prenom = ref.watch(voyageurPrenomProvider).value;
    final email = ref.watch(voyageurRepositoryProvider).monEmail;
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.navProfil,
        trailing: [
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.palette_outlined),
              tooltip: l10n.galleryOpen,
              onPressed: () => context.push(AppRoutes.devGallery),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LLSpace.s16),
          children: [
            if (prenom != null)
              Text(prenom, style: LLText.title1.copyWith(color: c.ink)),
            if (email != null)
              Text(
                email,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.start,
                style: LLText.body.copyWith(color: c.inkMuted),
              ),
            const SizedBox(height: LLSpace.s24),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: LLSpace.s16,
                vertical: LLSpace.s8,
              ),
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                borderRadius: BorderRadius.circular(LLRadius.md),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.translate, color: c.inkMuted),
                  const SizedBox(width: LLSpace.s12),
                  Expanded(
                    child: Text(
                      l10n.languageLabel,
                      style: LLText.bodyLg.copyWith(color: c.ink),
                    ),
                  ),
                  const LanguageSwitchButton(pill: true),
                ],
              ),
            ),
            const SizedBox(height: LLSpace.s32),
            LLButton(
              variant: LLButtonVariant.outline,
              icon: Icons.logout,
              label: l10n.logout,
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
