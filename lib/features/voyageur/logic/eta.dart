import 'package:flutter/foundation.dart';

import '../data/voyageur_models.dart';

/// Window of past filling the ETA looks at.
const etaFenetre = Duration(minutes: 30);

/// Below this many seats taken in the window, or this much filling time,
/// the rate means nothing: no estimate ("—").
const etaPlacesMin = 2;
const etaDureeMin = Duration(minutes: 2);

/// A departure estimate.
@immutable
class EstimationDepart {
  const EstimationDepart({required this.heure, required this.minutes});

  /// Estimated departure time, to the minute.
  final DateTime heure;

  /// Minutes from now (0 = about to leave).
  final int minutes;

  @override
  bool operator ==(Object other) =>
      other is EstimationDepart &&
      other.heure == heure &&
      other.minutes == minutes;

  @override
  int get hashCode => Object.hash(heure, minutes);
}

/// Client-side departure estimate of a line, used while the backend gives
/// none.
///
/// Rate = seats added per minute of filling over the last [etaFenetre]:
/// each louage that was at the head during the window ([historique])
/// contributes the seats it took and the time it spent filling, both
/// clipped to the window (a louage that filled 8 seats over 20 min, 10 of
/// which fall in the window, counts as 4 seats in 10 min). A louage
/// still filling ends at [now]. Time spent COMPLET waiting to leave is not
/// filling time.
///
/// ETA = now + [placesAPourvoir] / rate, where [placesAPourvoir] is the
/// seats still to fill before the louage leaves (its own free seats, plus
/// every seat of the louages ahead of it).
///
/// Returns null ("—") when the window holds fewer than [etaPlacesMin]
/// seats or less than [etaDureeMin] of filling.
EstimationDepart? estimerDepart({
  required List<Remplissage> historique,
  required int placesAPourvoir,
  required DateTime now,
}) {
  final debutFenetre = now.subtract(etaFenetre);
  var places = 0.0;
  var duree = Duration.zero;
  for (final r in historique) {
    final fin = r.fin ?? now;
    if (!fin.isAfter(r.debut)) continue;
    final debut = r.debut.isAfter(debutFenetre) ? r.debut : debutFenetre;
    final finDansFenetre = fin.isBefore(now) ? fin : now;
    if (!finDansFenetre.isAfter(debut)) continue;
    final dedans = finDansFenetre.difference(debut);
    final part = dedans.inMilliseconds / fin.difference(r.debut).inMilliseconds;
    places += r.places * part;
    duree += dedans;
  }
  if (places < etaPlacesMin || duree < etaDureeMin) return null;
  final parMinute =
      places / (duree.inMilliseconds / Duration.millisecondsPerMinute);
  final minutes = placesAPourvoir <= 0
      ? 0
      : (placesAPourvoir / parMinute).ceil();
  final heure = now.add(Duration(minutes: minutes));
  return EstimationDepart(
    // Truncated to the minute (shown as HH:MM): the same estimate stays
    // equal from one snapshot to the next, so nothing rebuilds for nothing.
    heure: heure.subtract(
      Duration(
        seconds: heure.second,
        milliseconds: heure.millisecond,
        microseconds: heure.microsecond,
      ),
    ),
    minutes: minutes,
  );
}

/// Seats to fill before the louage at [rang] leaves: the free seats of the
/// head plus the full capacity of every louage between (rank ≥ 2 starts
/// empty). [file] is one line's queue, head first.
int placesAvantDepart(List<LouageEnFile> file, int rang) {
  var total = 0;
  for (final l in file) {
    if (l.rang > rang) break;
    total += l.rang == 1 ? l.placesLibres : l.capacite;
  }
  return total;
}

/// The [historique] with the live numbers of the current head: its seats
/// come from the queue (patched by Realtime before any refetch).
List<Remplissage> historiqueAvecTete(
  List<Remplissage> historique,
  LouageEnFile? tete,
) {
  if (tete == null || tete.heureDebutRemplissage == null) return historique;
  Remplissage? connu;
  for (final r in historique) {
    if (r.passageId == tete.passageId) connu = r;
  }
  return [
    for (final r in historique)
      if (r.passageId != tete.passageId) r,
    Remplissage(
      passageId: tete.passageId,
      ligneId: tete.ligneId,
      debut: tete.heureDebutRemplissage!,
      places: tete.placesOccupees,
      // Full: filling ended at heure_complet (unknown until the refetch
      // that follows the Realtime patch: counted up to now meanwhile).
      fin: tete.complet ? connu?.fin : null,
    ),
  ];
}

/// One line's [Remplissage]s, compared by value: widgets can select it and
/// only rebuild when the history really changed.
@immutable
class HistoriqueLigne {
  const HistoriqueLigne(this.items);

  final List<Remplissage> items;

  @override
  bool operator ==(Object other) =>
      other is HistoriqueLigne && listEquals(other.items, items);

  @override
  int get hashCode => Object.hashAll(items);
}

/// Departure estimate of the head louage [tete] at [now].
EstimationDepart? estimationTete(
  HistoriqueLigne historique,
  LouageEnFile? tete,
  DateTime now,
) => tete == null
    ? null
    : estimerDepart(
        historique: historiqueAvecTete(historique.items, tete),
        placesAPourvoir: tete.placesLibres,
        now: now,
      );
