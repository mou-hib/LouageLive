import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:louage_live/core/l10n/app_localizations_delegates.dart';
import 'package:louage_live/core/theme/app_theme.dart';
import 'package:louage_live/core/widgets/ll_button.dart';
import 'package:louage_live/features/chauffeur/data/chauffeur_repository.dart';
import 'package:louage_live/features/chauffeur/data/file_error.dart';
import 'package:louage_live/features/chauffeur/data/passage.dart';
import 'package:louage_live/features/chauffeur/data/reservation_passage.dart';
import 'package:louage_live/features/chauffeur/logic/chauffeur_providers.dart';
import 'package:louage_live/features/chauffeur/presentation/c7_mes_departs_screen.dart';
import 'package:louage_live/features/chauffeur/presentation/scan_reservation_screen.dart';
import 'package:louage_live/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/fake_chauffeur_repository.dart';

/// My louage full (8/8) at the head of Tunis → Sousse (12 DT).
FakeChauffeurRepository complet(List<ReservationPassage> reservations) =>
    FakeChauffeurRepository(
      louage: testLouage,
      passage: copyPassage(
        testPassage,
        etat: EtatPassage.complet,
        placesOccupees: 8,
      ),
      file: testFile(rang: 1),
      reservations: reservations,
    );

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

bool _enabled(WidgetTester tester, String key) =>
    tester.widget<LLButton>(find.byKey(ValueKey(key))).onPressed != null;

/// Expiry far enough that "dans N min" is stable during the test.
DateTime _dans(int minutes) =>
    DateTime.now().add(Duration(minutes: minutes, seconds: 30));

void main() {
  group('C6 a) — ready to leave', () {
    testWidgets('8/8 in red, Complet, scanned N/N, passengers · total, '
        'Confirmer le départ enabled', (tester) async {
      final repo = complet([
        testResa(id: 'r1', scannee: true),
        testResa(id: 'r2', scannee: true, prenom: 'Amira', initiale: 'B'),
      ]);
      await pumpChauffeurHome(tester, repo);

      expect(find.byKey(const ValueKey('c6-pret')), findsOneWidget);
      expect(find.byKey(const ValueKey('c6-bloque')), findsNothing);
      expect(_text(tester, 'seat-count'), '8/8');
      expect(
        tester
            .widget<AnimatedDefaultTextStyle>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey('seat-count')),
                    matching: find.byType(AnimatedDefaultTextStyle),
                  )
                  .first,
            )
            .style
            .fontSize,
        LLText.boardCount.fontSize,
      );
      expect(find.text('Complet'), findsOneWidget);
      expect(_text(tester, 'c6-scannees'), '2/2');
      expect(_text(tester, 'c6-passagers'), '\u20668\u2069 · \u206696 DT\u2069');
      expect(
        find.text(
          'Après votre départ, le louage suivant passe automatiquement en tête.',
        ),
        findsOneWidget,
      );
      expect(_enabled(tester, 'c6-confirmer'), isTrue);
    });

    testWidgets('no reservation at all → "Aucune"', (tester) async {
      await pumpChauffeurHome(tester, complet(const []));
      expect(_text(tester, 'c6-scannees'), 'Aucune');
    });

    testWidgets('confirm sheet → confirmer_depart → Bon voyage → C1', (
      tester,
    ) async {
      final repo = complet([testResa(scannee: true)]);
      await pumpChauffeurHome(tester, repo);

      await tester.tap(find.byKey(const ValueKey('c6-confirmer')));
      await tester.pumpAndSettle();
      expect(find.text('Confirmer le départ ?'), findsOneWidget);
      expect(find.textContaining('avec 8 passagers'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('c6-confirmer-oui')));
      await tester.pumpAndSettle();
      expect(repo.departCalls, ['p1']);
      expect(find.text('Bon voyage !'), findsOneWidget);
      expect(find.text('Tunis → Sousse · 8 passagers'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bon-voyage-retour')));
      await tester.pumpAndSettle();
      expect(find.text('Arrivé à la station ?'), findsOneWidget);
    });

    testWidgets('Bon voyage goes back to C1 on its own', (tester) async {
      final repo = complet(const []);
      await pumpChauffeurHome(tester, repo);
      await tester.tap(find.byKey(const ValueKey('c6-confirmer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('c6-confirmer-oui')));
      await tester.pumpAndSettle();
      expect(find.text('Bon voyage !'), findsOneWidget);

      await tester.pump(bonVoyagePendant);
      await tester.pumpAndSettle();
      expect(find.text('Arrivé à la station ?'), findsOneWidget);
    });

    testWidgets('agent authorises the departure (Realtime) → Bon voyage too', (
      tester,
    ) async {
      final repo = complet(const []);
      await pumpChauffeurHome(tester, repo);
      repo.passage = copyPassage(repo.passage!, etat: EtatPassage.parti);
      repo.signals.add(FileSignal.changement);
      await tester.pumpAndSettle();
      expect(find.text('Bon voyage !'), findsOneWidget);
      await tester.pump(bonVoyagePendant);
      await tester.pumpAndSettle();
    });
  });

  group('C6 b) — blocked by a reservation not scanned yet', () {
    testWidgets('compact 8/8, amber alert with name and expiry, agent info, '
        'Scanner enabled, Confirmer disabled', (tester) async {
      final exp = _dans(12);
      final repo = complet([
        testResa(id: 'r1', scannee: true, prenom: 'Amira', initiale: 'B'),
        testResa(id: 'r2', expiration: exp),
      ]);
      await pumpChauffeurHome(tester, repo);

      expect(find.byKey(const ValueKey('c6-bloque')), findsOneWidget);
      expect(find.byKey(const ValueKey('c6-pret')), findsNothing);
      expect(_text(tester, 'seat-count'), '8/8');
      expect(find.text('1 réservation pas encore scannée'), findsOneWidget);
      final hm =
          '${exp.hour.toString().padLeft(2, '0')}:'
          '${exp.minute.toString().padLeft(2, '0')}';
      expect(
        find.text('Mouhib M. · expire à \u2066$hm\u2069 (dans 12 min)'),
        findsOneWidget,
      );
      expect(
        find.text(
          "L'agent de station peut autoriser le départ. "
          'La réservation sera alors annulée.',
        ),
        findsOneWidget,
      );
      expect(_enabled(tester, 'c6-scanner'), isTrue);
      expect(_enabled(tester, 'c6-confirmer-desactive'), isFalse);
      expect(find.byKey(const ValueKey('c6-confirmer')), findsNothing);
    });

    testWidgets('switches to a) when the reservation is scanned (Realtime)', (
      tester,
    ) async {
      final repo = complet([testResa(expiration: _dans(12))]);
      await pumpChauffeurHome(tester, repo);
      expect(find.byKey(const ValueKey('c6-bloque')), findsOneWidget);

      // The chauffeur scans it on another screen / the event arrives.
      repo.reservations = [testResa(scannee: true)];
      repo.signals.add(FileSignal.changement);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('c6-bloque')), findsNothing);
      expect(find.byKey(const ValueKey('c6-pret')), findsOneWidget);
      expect(_text(tester, 'c6-scannees'), '1/1');
      expect(_enabled(tester, 'c6-confirmer'), isTrue);
    });

    testWidgets('when it expires instead, the seat is freed → C4 at 7/8', (
      tester,
    ) async {
      final repo = complet([testResa(expiration: _dans(1))]);
      await pumpChauffeurHome(tester, repo);
      expect(find.byKey(const ValueKey('c6-bloque')), findsOneWidget);

      // pg_cron: EXPIREE, _fixer_places(7) → EN_REMPLISSAGE.
      repo
        ..reservations = const []
        ..passage = copyPassage(
          repo.passage!,
          etat: EtatPassage.enRemplissage,
          placesOccupees: 7,
        );
      repo.signals.add(FileSignal.changement);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('c6-bloque')), findsNothing);
      expect(find.byKey(const ValueKey('c4-libres')), findsOneWidget);
      expect(find.text('1 place libre'), findsOneWidget);
    });

    testWidgets('RPC says RESERVATION_EN_ATTENTE → blocked with the new '
        'reservation after the refetch', (tester) async {
      final repo = complet(const []);
      await pumpChauffeurHome(tester, repo);
      final exp = _dans(19).toUtc();
      repo.departError = FileAttenteException(
        FileError.reservationEnAttente,
        PostgrestException(
          message: 'RESERVATION_EN_ATTENTE',
          code: 'P0001',
          details: exp.toIso8601String(),
        ),
      );
      // Booked after the snapshot was fetched.
      repo.reservations = [
        testResa(prenom: 'Sami', initiale: 'K', expiration: exp),
      ];

      await tester.tap(find.byKey(const ValueKey('c6-confirmer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('c6-confirmer-oui')));
      await tester.pumpAndSettle();

      expect(find.text('Confirmer le départ ?'), findsNothing);
      expect(find.byKey(const ValueKey('c6-bloque')), findsOneWidget);
      expect(find.textContaining('Sami K. · expire à'), findsOneWidget);
    });

    testWidgets('RPC refusal while the refetch fails → blocked from the error '
        'DETAIL alone', (tester) async {
      final repo = complet(const []);
      await pumpChauffeurHome(tester, repo);
      final exp = _dans(19);
      repo.departError = FileAttenteException(
        FileError.reservationEnAttente,
        PostgrestException(
          message: 'RESERVATION_EN_ATTENTE',
          code: 'P0001',
          details: exp.toUtc().toIso8601String(),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('c6-confirmer')));
      await tester.pumpAndSettle();
      repo.error = FileError.reseau; // the refetch fails: snapshot is stale
      await tester.tap(find.byKey(const ValueKey('c6-confirmer-oui')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('c6-bloque')), findsOneWidget);
      expect(find.text('1 réservation pas encore scannée'), findsOneWidget);
      expect(find.textContaining('Expire à'), findsOneWidget);
      expect(find.textContaining('(dans 19 min)'), findsOneWidget);

      // Network back: the fresh snapshot (nothing pending) unblocks C6.
      repo.error = null;
      repo.signals.add(FileSignal.changement);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('c6-pret')), findsOneWidget);
    });

    testWidgets('Arabic: RTL, 8/8 and the time stay LTR', (tester) async {
      await pumpChauffeurHome(
        tester,
        complet([testResa(expiration: _dans(5))]),
        locale: const Locale('ar'),
      );
      expect(
        Directionality.of(
          tester.element(find.byKey(const ValueKey('c6-alerte'))),
        ),
        TextDirection.rtl,
      );
      final count = tester.widget<Text>(
        find.byKey(const ValueKey('seat-count')),
      );
      expect(count.textDirection, TextDirection.ltr);
      expect(find.textContaining('خلال 5 دقائق'), findsOneWidget);
    });
  });

  group('C5 — scan a reservation', () {
    Future<(FakeChauffeurRepository, ProviderContainer)> pumpScanner(
      WidgetTester tester, {
      FileError? scanError,
    }) async {
      final repo = FakeChauffeurRepository(
        louage: testLouage,
        passage: copyPassage(
          testPassage,
          etat: EtatPassage.enRemplissage,
          placesOccupees: 6,
        ),
        file: testFile(rang: 1),
        reservations: [testResa()],
      )..scanError = scanError;
      final container = await makeChauffeurContainer(repo);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const ScanReservationScreen(),
          ),
        ),
      );
      await tester.pump();
      return (repo, container);
    }

    Future<void> scan(WidgetTester tester, String code) async {
      final state = tester.state(find.byType(ScanReservationScreen));
      await (state as dynamic).soumettre(code);
      await tester.pumpAndSettle();
    }

    testWidgets('success: validated sheet with name, 1 seat, 12 DT, '
        'louage stays at N/8', (tester) async {
      final (repo, _) = await pumpScanner(tester);
      await scan(tester, 'abc123');

      expect(repo.scanCalls, ['abc123']);
      expect(find.text('Réservation validée'), findsOneWidget);
      expect(_text(tester, 'c5-voyageur'), 'Mouhib M.');
      expect(_text(tester, 'c5-montant'), '12 DT');
      expect(
        find.text('La place était déjà comptée : le louage reste à \u20666/8\u2069.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('c5-retour')), findsOneWidget);
      expect(find.text('Retour au louage'), findsOneWidget);
    });

    for (final (code, message) in [
      (
        FileError.reservationAutreLouage,
        'Cette réservation est pour un autre louage.',
      ),
      (
        FileError.reservationDejaScannee,
        'Cette réservation a déjà été scannée.',
      ),
      (
        FileError.reservationExpiree,
        'Cette réservation a expiré : elle n\'est plus valable.',
      ),
      (
        FileError.qrReservationInvalide,
        "Ce QR code n'est pas un ticket Louage Live.",
      ),
      (FileError.reservationAnnulee, 'Le voyageur a annulé cette réservation.'),
    ]) {
      testWidgets('${code.name}: message, stays on the camera', (tester) async {
        final (repo, _) = await pumpScanner(tester, scanError: code);
        await scan(tester, 'abc123');

        expect(find.text(message), findsOneWidget);
        expect(find.text('Réservation validée'), findsNothing);
        expect(
          find.text('Placez le QR du ticket du voyageur dans le cadre.'),
          findsOneWidget,
        );

        // The camera keeps seeing the same code: not resent right away…
        await scan(tester, 'abc123');
        expect(repo.scanCalls, hasLength(1));
        // …but another ticket is.
        repo.scanError = null;
        await scan(tester, 'def456');
        expect(repo.scanCalls, ['abc123', 'def456']);
        expect(find.text('Réservation validée'), findsOneWidget);
      });
    }

    test('every scan error code maps to its FileError', () {
      final st = StackTrace.current;
      FileError of(String code) => classifyFileError(
        PostgrestException(message: code, code: 'P0001'),
        st,
      );
      expect(of('QR_RESERVATION_INVALIDE'), FileError.qrReservationInvalide);
      expect(of('RESERVATION_AUTRE_LOUAGE'), FileError.reservationAutreLouage);
      expect(of('RESERVATION_DEJA_SCANNEE'), FileError.reservationDejaScannee);
      expect(of('RESERVATION_EXPIREE'), FileError.reservationExpiree);
      expect(of('RESERVATION_ANNULEE'), FileError.reservationAnnulee);
    });
  });

  group('C7 — my departures', () {
    Future<void> pumpDeparts(
      WidgetTester tester,
      FakeChauffeurRepository repo,
    ) async {
      final container = await makeChauffeurContainer(repo);
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('fr'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const MesDepartsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("today's count, passengers, one row per departure", (
      tester,
    ) async {
      final repo = FakeChauffeurRepository(louage: testLouage)
        ..departs = [
          Depart(
            id: 'd2',
            heureDepart: DateTime(2026, 12, 1, 14, 32),
            stationVille: 'Tunis',
            villeArrivee: 'Sousse',
            placesOccupees: 8,
            capacite: 8,
            tarif: 12,
            reservations: 2,
          ),
          Depart(
            id: 'd1',
            heureDepart: DateTime(2026, 12, 1, 9, 5),
            stationVille: 'Sousse',
            villeArrivee: 'Tunis',
            placesOccupees: 8,
            capacite: 8,
            tarif: 12.5,
            reservations: 0,
          ),
        ];
      await pumpDeparts(tester, repo);

      expect(_text(tester, 'c7-count'), '2 départs');
      expect(_text(tester, 'c7-passagers'), '16 passagers');
      expect(find.text('14:32'), findsOneWidget);
      expect(find.text('Tunis → Sousse'), findsOneWidget);
      expect(find.text('\u20668/8\u2069 · 2 réservations'), findsOneWidget);
      expect(find.text('96 DT'), findsOneWidget);
      expect(find.text('\u20668/8\u2069 · aucune réservation'), findsOneWidget);
      expect(find.text('100 DT'), findsOneWidget);
    });

    testWidgets('no departure today', (tester) async {
      await pumpDeparts(tester, FakeChauffeurRepository(louage: testLouage));
      expect(_text(tester, 'c7-count'), 'Aucun départ');
      expect(find.byKey(const ValueKey('c7-vide')), findsOneWidget);
    });
  });

  group('small phone, FR/AR, light/dark: no overflow', () {
    for (final lang in ['fr', 'ar']) {
      for (final dark in [false, true]) {
        for (final (name, resas) in [
          ('C6 a)', [testResa(scannee: true)]),
          ('C6 b)', [testResa(), testResa(id: 'r2', prenom: 'Abderrahmane')]),
        ]) {
          testWidgets('$name ($lang, dark: $dark)', (tester) async {
            tester.view.physicalSize = const Size(320, 568);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await pumpChauffeurHome(
              tester,
              complet(resas),
              locale: Locale(lang),
              dark: dark,
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
