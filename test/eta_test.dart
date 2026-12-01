import 'package:flutter_test/flutter_test.dart';
import 'package:louage_live/features/voyageur/data/voyageur_models.dart';
import 'package:louage_live/features/voyageur/logic/eta.dart';
import 'package:louage_live/features/voyageur/logic/lignes_live.dart';

final now = DateTime(2026, 11, 27, 12);
DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));

Remplissage rem(String id, int debut, int? fin, int places) => Remplissage(
  passageId: id,
  ligneId: 'g1',
  debut: ago(debut),
  fin: fin == null ? null : ago(fin),
  places: places,
);

LouageEnFile louage(int rang, {int places = 0, String? etat, int? debut}) =>
    LouageEnFile(
      passageId: 'p$rang',
      ligneId: 'g1',
      immatriculation: '10$rang TU 100$rang',
      etat: etat ?? (rang == 1 ? 'EN_REMPLISSAGE' : 'EN_ATTENTE'),
      placesOccupees: places,
      capacite: 8,
      rang: rang,
      heureDebutRemplissage: debut == null ? null : ago(debut),
    );

void main() {
  group('estimerDepart', () {
    EstimationDepart? eta(List<Remplissage> h, int places, {DateTime? at}) =>
        estimerDepart(historique: h, placesAPourvoir: places, now: at ?? now);

    test('rate = seats / filling minutes, ETA = seats to fill / rate', () {
      // 8 seats in 10 min + 4 seats in the 10 min since: 12 / 20 = 0.6/min.
      final e = eta([rem('a', 20, 10, 8), rem('b', 10, null, 4)], 4);
      // 4 / 0.6 = 6.67 → 7 min.
      expect(e, EstimationDepart(heure: ago(-7), minutes: 7));
    });

    test('a louage that started before the window counts pro rata', () {
      // 8 seats over 40 min, 20 of them in the window: 4 seats / 20 min.
      final e = eta([rem('a', 50, 10, 8), rem('b', 10, null, 2)], 2);
      // (4 + 2) / (20 + 10) = 0.2/min → 10 min.
      expect(e?.minutes, 10);
    });

    test('filling that ended before the window is ignored', () {
      expect(eta([rem('a', 60, 35, 8)], 3), isNull);
    });

    test('not enough data → null ("—")', () {
      expect(eta(const [], 3), isNull);
      // 1 seat only.
      expect(eta([rem('a', 10, null, 1)], 3), isNull);
      // 3 seats but less than 2 minutes of filling.
      expect(
        eta([
          Remplissage(
            passageId: 'a',
            ligneId: 'g1',
            debut: now.subtract(const Duration(seconds: 90)),
            places: 3,
          ),
        ], 3),
        isNull,
      );
      // A head that took no seat for 20 min: rate 0, no estimate.
      expect(eta([rem('a', 20, null, 0)], 8), isNull);
    });

    test('time spent COMPLET (waiting to leave) is not filling time', () {
      // Full at -20 (8 seats in 5 min), still waiting at the station.
      final e = eta([rem('a', 25, 20, 8)], 8);
      expect(e?.minutes, 5); // 8 / 1.6 per min
    });

    test('nothing left to fill → departure now', () {
      final e = eta([rem('a', 10, null, 8)], 0);
      expect(e, EstimationDepart(heure: now, minutes: 0));
    });

    test('the time is truncated to the minute (stable between snapshots)', () {
      final at = now.add(const Duration(seconds: 30, milliseconds: 7));
      final h = [
        Remplissage(passageId: 'a', ligneId: 'g1', debut: ago(10), places: 5),
      ];
      final e = estimerDepart(historique: h, placesAPourvoir: 3, now: at);
      // 5 seats in 10.0083 min ≈ 0.4996/min → 3 / 0.4996 = 6.005 → 7 min.
      expect(e?.minutes, 7);
      expect(e?.heure, DateTime(2026, 11, 27, 12, 7));
    });
  });

  test('placesAvantDepart: free seats of the head + seats of those ahead', () {
    final file = [louage(1, places: 5), louage(2), louage(3)];
    expect(placesAvantDepart(file, 1), 3);
    expect(placesAvantDepart(file, 2), 11);
    expect(placesAvantDepart(file, 3), 19);
  });

  test('historiqueAvecTete: the head counts with its live seats', () {
    final h = [rem('p0', 25, 15, 8), rem('p1', 10, null, 4)];
    final tete = louage(1, places: 6, debut: 10);
    final out = historiqueAvecTete(h, tete);
    expect(out, hasLength(2));
    expect(out.last.places, 6);
    expect(out.last.fin, isNull);
    // A full head keeps the end time the database gave.
    final full = historiqueAvecTete([
      rem('p1', 10, 2, 8),
    ], louage(1, places: 8, etat: 'COMPLET', debut: 10));
    expect(full.single.fin, ago(2));
  });

  test('LignesLive.estimation, head and rank 2', () {
    final live = LignesLive(
      files: {
        'g1': [louage(1, places: 5, debut: 10), louage(2)],
      },
      historique: [rem('p0', 25, 15, 8), rem('p1', 10, null, 4)],
      chargeA: now,
    );
    // Live head: 5 seats (not the 4 of the history) → 13 / 20 = 0.65/min.
    expect(live.estimation('g1', 1, now)?.minutes, 5); // 3 / 0.65 = 4.6
    expect(live.estimation('g1', 2, now)?.minutes, 17); // 11 / 0.65 = 16.9
    expect(live.estimation('g1', 3, now), isNull);
    expect(live.estimation('other', 1, now), isNull);
  });

  test('cleLignes ignores order and duplicates', () {
    expect(cleLignes(['b', 'a', 'b']), 'a,b');
    expect(cleLignes(const []), '');
  });
}
