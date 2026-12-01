import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_provider.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/voyageur_models.dart';
import '../data/voyageur_repository.dart';

final voyageurRepositoryProvider = Provider<VoyageurRepository>(
  (ref) => VoyageurRepository(ref.watch(supabaseClientProvider)),
);

/// Station selected in "DE" when the voyageur opens the app.
const stationParDefaut = 'Moncef Bey';

/// How many lines "Mes lignes" (B2) remembers.
const lignesRecentesMax = 4;

/// First name for "Bonjour `prénom`" (null = not filled in).
final voyageurPrenomProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(voyageurRepositoryProvider).monPrenom(),
  retry: (_, _) => null,
);

/// Active stations, for the "DE" field of B2.
final stationsProvider = FutureProvider.autoDispose<List<StationInfo>>(
  (ref) => ref.watch(voyageurRepositoryProvider).stations(),
  retry: (_, _) => null,
);

/// [stationParDefaut] if active, otherwise the first station.
StationInfo? stationInitiale(List<StationInfo> stations) {
  for (final s in stations) {
    if (s.nom.contains(stationParDefaut)) return s;
  }
  return stations.firstOrNull;
}

/// Active lines of a station (B3), sorted by arrival city.
final lignesDeStationProvider = FutureProvider.autoDispose
    .family<List<LigneInfo>, String>(
      (ref, stationId) =>
          ref.watch(voyageurRepositoryProvider).lignesDeStation(stationId),
      retry: (_, _) => null,
    );

/// Lines the voyageur opened on B4, latest first ("Mes lignes" on B2).
/// Stored on the phone per account, so the next person signing in on the
/// same phone never sees them.
class LignesRecentesNotifier extends Notifier<List<String>> {
  String? get _key => switch (ref.read(voyageurRepositoryProvider).monId) {
    final id? => 'voyageur.lignes_recentes.$id',
    null => null,
  };

  @override
  List<String> build() {
    final key = _key;
    if (key == null) return const [];
    return ref.read(sharedPreferencesProvider).getStringList(key) ?? const [];
  }

  Future<void> ajouter(String ligneId) async {
    final next = [
      ligneId,
      ...state.where((id) => id != ligneId),
    ].take(lignesRecentesMax).toList();
    if (next.join() == state.join()) return;
    state = next;
    if (_key case final key?) {
      await ref.read(sharedPreferencesProvider).setStringList(key, next);
    }
  }
}

final lignesRecentesProvider =
    NotifierProvider.autoDispose<LignesRecentesNotifier, List<String>>(
      LignesRecentesNotifier.new,
    );
