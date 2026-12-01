import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ll_app_bar.dart';
import '../../../core/widgets/ll_banner.dart';
import '../../../core/widgets/ll_button.dart';
import '../../../core/widgets/plate_text.dart';
import '../../../core/widgets/seat_indicator.dart';
import '../../../core/widgets/seat_stepper.dart';
import '../../../core/widgets/status_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/user_role.dart';
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/presentation/file_error_message.dart';
import '../data/agent_models.dart';
import '../logic/agent_providers.dart';

/// D2 — the agent counts the passengers on site and sets the head louage's
/// seats to that exact value (`corriger_places`). Never below the
/// reservations already counted, never above the capacity.
class CorrigerPlacesScreen extends ConsumerStatefulWidget {
  const CorrigerPlacesScreen({super.key, required this.passageId});

  final String passageId;

  @override
  ConsumerState<CorrigerPlacesScreen> createState() =>
      _CorrigerPlacesScreenState();
}

class _CorrigerPlacesScreenState extends ConsumerState<CorrigerPlacesScreen> {
  /// The count entered on site; null = not touched yet (follows the app).
  int? _compte;
  bool _busy = false;
  FileError? _error;

  void _retour() =>
      context.canPop() ? context.pop() : context.go(UserRole.agent.homePath);

  Future<void> _enregistrer(AgentFileEntree tete, int places) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(agentRepositoryProvider)
          .corrigerPlaces(tete.passageId, places);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.agentPlacesCorrigees(places, tete.capacite)),
        ),
      );
      _retour();
      await ref.read(agentAccueilProvider.notifier).rafraichir();
    } on FileAttenteException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(agentAccueilProvider);
    final accueil = async.value;
    final e = accueil?.entree(widget.passageId);
    if (accueil == null) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.agentCorrigerPlaces),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (e == null || !e.tete) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.agentCorrigerPlaces),
        body: SafeArea(
          child: StatusView(
            key: const ValueKey('agent-corriger-plus-en-tete'),
            icon: Icons.directions_car_outlined,
            title: l10n.agentPlusEnTeteTitre,
            message: l10n.agentPlusEnTeteTexte,
            primary: LLButton(label: l10n.agentRetourFile, onPressed: _retour),
          ),
        ),
      );
    }
    return _Formulaire(
      tete: e,
      min: accueil.reservationsTete.length,
      compte: _compte ?? e.placesOccupees,
      busy: _busy,
      error: _error,
      onChanged: (v) => setState(() {
        _compte = v;
        _error = null;
      }),
      onEnregistrer: (v) => _enregistrer(e, v),
    );
  }
}

class _Formulaire extends ConsumerWidget {
  const _Formulaire({
    required this.tete,
    required this.min,
    required this.compte,
    required this.busy,
    required this.error,
    required this.onChanged,
    required this.onEnregistrer,
  });

  final AgentFileEntree tete;

  /// Reservations counted in the seats (EN_ATTENTE + CONFIRMEE).
  final int min;
  final int compte;
  final bool busy;
  final FileError? error;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onEnregistrer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = LLColors.of(context);
    final online = ref.isOnline;
    final cap = tete.capacite;
    final change = compte != tete.placesOccupees;
    return Scaffold(
      appBar: LLAppBar(title: PlateText.isolate(tete.immatriculation)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!online)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LLSpace.s16,
                  LLSpace.s8,
                  LLSpace.s16,
                  0,
                ),
                child: LLBanner(
                  kind: LLBannerKind.offline,
                  message: l10n.chauffeurOfflineBanner,
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.all(LLSpace.s16),
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _Chiffre(
                            label: l10n.agentDansLApp,
                            value: '${tete.placesOccupees}/$cap',
                            valueKey: const ValueKey('agent-dans-app'),
                            muted: true,
                          ),
                        ),
                        const SizedBox(width: LLSpace.s12),
                        Expanded(
                          child: _Chiffre(
                            label: l10n.agentCompteSurPlace,
                            value: '$compte/$cap',
                            valueKey: const ValueKey('agent-compte'),
                            muted: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpace.s32),
                  SeatStepper(
                    value: compte,
                    min: min,
                    max: cap,
                    keySize: LLSize.stepperAgent,
                    onChanged: busy ? null : onChanged,
                    center: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: LLSpace.s8,
                      ),
                      child: SeatIndicator(occupied: compte, capacity: cap),
                    ),
                  ),
                  const SizedBox(height: LLSpace.s16),
                  Text(
                    l10n.agentCorrigerAide(min),
                    key: const ValueKey('agent-corriger-aide'),
                    style: LLText.body.copyWith(color: c.inkMuted),
                  ),
                  if (error case final error?) ...[
                    const SizedBox(height: LLSpace.s16),
                    LLBanner(
                      key: const ValueKey('agent-corriger-erreur'),
                      kind: LLBannerKind.error,
                      message: fileErrorMessage(l10n, error, agent: true),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(LLSpace.s16),
              child: LLButton(
                key: const ValueKey('agent-enregistrer'),
                label: l10n.agentEnregistrer(compte, cap),
                loading: busy,
                onPressed: change && online
                    ? () => onEnregistrer(compte)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "DANS L'APP 8/8" (muted) / "COMPTÉ SUR PLACE 7/8" (ink border).
class _Chiffre extends StatelessWidget {
  const _Chiffre({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.muted,
  });

  final String label;
  final String value;
  final Key valueKey;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = LLColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(LLSpace.s16),
      decoration: BoxDecoration(
        color: muted ? c.surfaceSunken : c.surfaceRaised,
        borderRadius: BorderRadius.circular(LLRadius.md),
        border: Border.all(
          color: muted ? c.border : c.ink,
          width: muted ? 1 : 2,
        ),
      ),
      child: Semantics(
        container: true,
        liveRegion: !muted,
        label: '$label $value',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LLText.overlineCase(context, label),
                style: LLText.overline.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: LLSpace.s8),
              Text(
                value,
                key: valueKey,
                textDirection: TextDirection.ltr,
                style: LLText.boardLg.copyWith(
                  color: muted ? c.inkMuted : c.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
