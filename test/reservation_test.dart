import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:louage_live/core/l10n/locale_provider.dart';
import 'package:louage_live/core/theme/app_theme.dart';
import 'package:louage_live/core/widgets/ll_banner.dart';
import 'package:louage_live/core/widgets/plate_text.dart';
import 'package:louage_live/core/widgets/seat_indicator.dart';
import 'package:louage_live/features/chauffeur/data/file_error.dart';
import 'package:louage_live/features/voyageur/data/reservation.dart';
import 'package:louage_live/features/voyageur/logic/reservations.dart';
import 'package:louage_live/features/voyageur/presentation/confirmer_screen.dart';
import 'package:louage_live/features/voyageur/presentation/mes_reservations_screen.dart';
import 'package:louage_live/features/voyageur/presentation/ticket_screen.dart';
import 'package:louage_live/features/voyageur/presentation/widgets/ligne_cards.dart';
import 'package:louage_live/features/voyageur/presentation/widgets/reservation_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'support/fake_voyageur_repository.dart';

Finder _plate(String p) => find.text(PlateText.isolate(p));

bool _enabled(WidgetTester tester, Key key) =>
    tester
        .widget<FilledButton>(
          find.descendant(
            of: find.byKey(key),
            matching: find.byType(FilledButton),
          ),
        )
        .onPressed !=
    null;

/// Delivery of a Realtime event, then a frame.
Future<void> _frame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// B6 has a ticking countdown: settle the navigation by frames, not
/// pumpAndSettle-forever.
Future<void> _settle(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(milliseconds: 100));

void main() {
  group('B5 Confirmer', () {
    testWidgets('B4 → B5: summary, hold time from parametres, confirm → B6', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository()..dureeMin = 15;
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ligne/g1');
      await tester.tap(find.text('Réserver une place · 12 DT'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmerScreen), findsOneWidget);

      expect(find.text('Réserver une place'), findsOneWidget); // app bar
      expect(find.text('STATION MONCEF BEY'), findsOneWidget);
      expect(find.text('Tunis → Sousse'), findsOneWidget);
      expect(_plate('101 TU 1001'), findsOneWidget);
      expect(
        tester.widget<SeatIndicator>(find.byType(SeatIndicator)).occupied,
        5,
      );
      expect(find.text('Places réservées'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('À payer au chauffeur'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('b5-fare'))).data,
        '12 DT',
      );
      expect(find.textContaining('gardée 15 minutes'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Paiement en espèces'),
        100,
      );
      expect(
        find.text(
          "Paiement en espèces au chauffeur à l'embarquement. "
          'Une seule réservation à la fois.',
        ),
        findsOneWidget,
      );
      expect(find.text('Annuler'), findsOneWidget);

      await tester.tap(find.text('Confirmer la réservation'));
      await _settle(tester);
      expect(repo.reserverCalls, ['p1']);
      expect(find.byType(TicketScreen), findsOneWidget);
      expect(
        tester.widget<TicketQr>(find.byType(TicketQr)).reservation.codeQr,
        'qr-r1',
      );
    });

    for (final (code, message) in [
      (
        FileError.reservationDejaEnCours,
        'Vous avez déjà une réservation en cours.',
      ),
      (FileError.louageComplet, 'Le louage est déjà complet.'),
      (
        FileError.louagePasEnTete,
        'Seul le louage en tête de file peut être réservé.',
      ),
    ]) {
      testWidgets('backend refusal ${code.name} → error banner', (
        tester,
      ) async {
        final repo = FakeVoyageurRepository()..reserverError = code;
        await pumpVoyageurApp(
          tester,
          repo,
          location: '/voyageur/ligne/g1/reserver',
        );
        await tester.tap(find.text('Confirmer la réservation'));
        await tester.pumpAndSettle();
        final banner = tester.widget<LLBanner>(
          find.byKey(const ValueKey('b5-error')),
        );
        expect(banner.kind, LLBannerKind.error);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(ConfirmerScreen), findsOneWidget);
      });
    }

    testWidgets('full head: confirm disabled with the reason', (tester) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(
          file: testFileSousse(places: 8, etat: 'COMPLET'),
        ),
        location: '/voyageur/ligne/g1/reserver',
      );
      expect(_enabled(tester, const ValueKey('confirm-button')), isFalse);
      expect(
        find.text(
          'Ce louage est complet. Le suivant prend la tête dès son départ.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('B4 with a pending reservation opens its ticket', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ligne/g1');
      expect(find.text('Réserver une place · 12 DT'), findsNothing);
      await tester.tap(find.text('Afficher le ticket'));
      await _settle(tester);
      expect(find.byType(TicketScreen), findsOneWidget);
      expect(find.byType(ConfirmerScreen), findsNothing);
    });
  });

  group('B6 Mon ticket', () {
    testWidgets('QR black on white 200px, countdown, grid, brightness', (
      tester,
    ) async {
      final brightness = FakeBrightness();
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      final c = await pumpVoyageurApp(
        tester,
        repo,
        location: '/voyageur/ticket/r1',
        brightness: brightness,
      );
      await _settle(tester);
      expect(find.text('Mon ticket'), findsOneWidget);
      final qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr.size, 200);
      expect(qr.padding, const EdgeInsets.all(10));
      expect(qr.backgroundColor, LLColors.qrPaper);
      expect(qr.eyeStyle.color, LLColors.qrInk);
      expect(qr.dataModuleStyle.color, LLColors.qrInk);
      expect(LLColors.qrInk, const Color(0xFF000000));
      expect(LLColors.qrPaper, const Color(0xFFFFFFFF));
      expect(tester.getSize(find.byType(QrImageView)), const Size(200, 200));

      expect(
        find.textContaining(RegExp(r'Expire dans \u2066(17|18):\d\d\u2069')),
        findsOneWidget,
      );
      expect(find.text('Montrez ce code au chauffeur'), findsOneWidget);
      expect(_plate('101 TU 1001'), findsOneWidget);
      expect(find.text('12 DT'), findsOneWidget);
      expect(find.text('DÉPART ESTIMÉ'), findsOneWidget);
      expect(brightness.calls, ['max']);

      // The pending ticket is stored on the phone.
      final prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getString('voyageur.ticket.u1'), contains('qr-r1'));

      c.router.go('/voyageur');
      await _settle(tester);
      expect(brightness.calls, ['max', 'restore']);
    });

    testWidgets('opens with no network from the stored ticket', (tester) async {
      final repo = FakeVoyageurRepository()..error = FileError.reseau;
      await pumpVoyageurApp(
        tester,
        repo,
        location: '/voyageur/ticket/r1',
        online: false,
        prefs: {'voyageur.ticket.u1': jsonEncode(testReservation().row)},
      );
      await _settle(tester);
      expect(
        tester.widget<TicketQr>(find.byType(TicketQr)).reservation.codeQr,
        'qr-r1',
      );
      expect(
        find.text(
          'Pas de connexion : ticket enregistré sur le téléphone, il reste '
          'valable.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancel: sheet, keep my seat, then cancel → B8 annulée', (
      tester,
    ) async {
      final brightness = FakeBrightness();
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      final c = await pumpVoyageurApp(
        tester,
        repo,
        location: '/voyageur/ticket/r1',
        brightness: brightness,
      );
      await _settle(tester);
      final cancel = tester.widget<TextButton>(
        find.byKey(const ValueKey('ticket-cancel')),
      );
      expect(
        cancel.style?.foregroundColor?.resolve({}),
        LLColors.light.seatFull,
      );

      await tester.tap(find.byKey(const ValueKey('ticket-cancel')));
      await _settle(tester);
      expect(find.text('Annuler la réservation ?'), findsOneWidget);
      await tester.tap(find.text('Garder ma place'));
      await _settle(tester);
      expect(repo.annulerCalls, isEmpty);

      await tester.tap(find.byKey(const ValueKey('ticket-cancel')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('cancel-confirm')));
      await _settle(tester);
      expect(repo.annulerCalls, ['r1']);
      expect(find.text('Réservation annulée'), findsOneWidget);
      expect(find.textContaining('Réservation annulée à'), findsOneWidget);
      // The same louage still has seats: live card + book again → B5.
      expect(find.text('Ce louage a encore des places'), findsOneWidget);
      expect(find.byType(LigneMiniCard), findsOneWidget);
      expect(brightness.calls, ['max', 'restore']);
      expect(
        c.read(sharedPreferencesProvider).getString('voyageur.ticket.u1'),
        isNull,
      );
      await tester.tap(find.text('Réserver à nouveau'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmerScreen), findsOneWidget);
    });

    testWidgets('Realtime EXPIREE → B8 expirée', (tester) async {
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ticket/r1');
      await _settle(tester);
      repo.changerReservation('r1', EtatReservation.expiree);
      await _frame(tester);
      await _settle(tester);
      expect(find.text('Réservation expirée'), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);
      expect(find.text("Retour à l'accueil"), findsOneWidget);
    });

    testWidgets('Realtime CONFIRMEE → success banner, then B7', (tester) async {
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ticket/r1');
      await _settle(tester);
      repo.changerReservation('r1', EtatReservation.confirmee);
      await _frame(tester);
      expect(
        find.text('Réservation confirmée par le chauffeur. Bon voyage !'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('ticket-cancel')), findsNothing);
      await tester.pump(succesVisiblePendant);
      await _settle(tester);
      expect(find.byType(MesReservationsScreen), findsOneWidget);
      expect(find.text('Confirmée'), findsOneWidget);
    });

    testWidgets('past expiry but still pending: refetch until the cron job '
        'expires it', (tester) async {
      final repo = FakeVoyageurRepository()
        ..reservations = [
          testReservation(expireDans: const Duration(seconds: -5)),
        ];
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ticket/r1');
      await _settle(tester);
      expect(find.textContaining('00:00'), findsOneWidget);
      final calls = repo.mesReservationsCalls;
      await tester.pump(verificationExpiration);
      await _settle(tester);
      expect(repo.mesReservationsCalls, calls + 1);
      repo.reservations = [
        testReservation(
          etat: EtatReservation.expiree,
          expireDans: const Duration(seconds: -20),
        ),
      ];
      await tester.pump(verificationExpiration);
      await _settle(tester);
      expect(find.text('Réservation expirée'), findsOneWidget);
    });

    testWidgets('Arabic: RTL ticket, QR never mirrored, values LTR', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository()..reservations = [testReservation()];
      await pumpVoyageurApp(
        tester,
        repo,
        location: '/voyageur/ticket/r1',
        locale: const Locale('ar'),
      );
      await _settle(tester);
      expect(
        Directionality.of(tester.element(find.byType(TicketScreen))),
        TextDirection.rtl,
      );
      expect(find.text('تونس ← سوسة'), findsOneWidget);
      // The QR paints in an LTR context, with no flip anywhere above it.
      final qr = find.byType(QrImageView);
      expect(Directionality.of(tester.element(qr)), TextDirection.ltr);
      for (final t in tester.widgetList<Transform>(
        find.ancestor(of: qr, matching: find.byType(Transform)),
      )) {
        expect(t.transform.storage[0], greaterThan(0), reason: 'mirrored');
      }
      // Centered on the ticket.
      final screen = tester.getRect(find.byType(TicketScreen));
      expect((tester.getCenter(qr).dx - screen.center.dx).abs(), lessThan(1));
      expect(
        tester.widget<Text>(_plate('101 TU 1001')).textDirection,
        TextDirection.ltr,
      );
      expect(find.textContaining('ينتهي بعد'), findsOneWidget);
    });
  });

  group('B7 Mes réservations', () {
    testWidgets('EN COURS card with countdown and ticket, PASSÉES list', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository()
        ..reservations = [
          testReservation(),
          testReservation(id: 'r0', etat: EtatReservation.confirmee),
          testReservation(id: 'rx', etat: EtatReservation.expiree),
          testReservation(id: 'ra', etat: EtatReservation.annulee),
        ];
      await pumpVoyageurApp(tester, repo, location: '/voyageur/reservations');
      await _settle(tester);
      expect(find.text('EN COURS'), findsOneWidget);
      expect(find.byKey(const ValueKey('active-reservation')), findsOneWidget);
      expect(find.byKey(const ValueKey('expire-chip')), findsOneWidget);
      expect(
        find.textContaining('\u2066101 TU 1001\u2069 · \u2066'),
        findsOneWidget,
      );
      expect(find.text('PASSÉES'), findsOneWidget);
      for (final chip in ['Confirmée', 'Expirée', 'Annulée']) {
        await tester.scrollUntilVisible(find.text(chip), 100);
        expect(find.text(chip), findsOneWidget);
      }
      await tester.scrollUntilVisible(find.text('Afficher le ticket'), -100);

      await tester.tap(find.text('Afficher le ticket'));
      await _settle(tester);
      expect(find.byType(TicketScreen), findsOneWidget);
    });

    testWidgets('empty state → "Rechercher un trajet" goes home', (
      tester,
    ) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/reservations',
      );
      expect(find.text('Aucune réservation'), findsOneWidget);
      await tester.tap(find.text('Rechercher un trajet'));
      await tester.pumpAndSettle();
      expect(find.text('Bonjour Amira'), findsOneWidget);
    });
  });

  group('small phone (320×640), FR/AR, light/dark: no overflow', () {
    for (final ar in [false, true]) {
      for (final dark in [false, true]) {
        final tag = '${ar ? 'ar' : 'fr'}${dark ? ', dark' : ''}';
        Future<FakeVoyageurRepository> pump(
          WidgetTester tester,
          String location, {
          List<Reservation>? reservations,
        }) async {
          final repo = FakeVoyageurRepository()
            ..reservations = reservations ?? [testReservation()];
          await pumpVoyageurApp(
            tester,
            repo,
            location: location,
            locale: Locale(ar ? 'ar' : 'fr'),
            phone: const Size(320, 640),
            dark: dark,
          );
          await _settle(tester);
          return repo;
        }

        testWidgets('B5 ($tag)', (tester) async {
          await pump(tester, '/voyageur/ligne/g1/reserver', reservations: []);
          expect(tester.takeException(), isNull);
        });
        testWidgets('B6 ($tag)', (tester) async {
          await pump(tester, '/voyageur/ticket/r1');
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('ticket-cancel')),
            100,
          );
          expect(tester.takeException(), isNull);
        });
        testWidgets('B7 ($tag)', (tester) async {
          await pump(
            tester,
            '/voyageur/reservations',
            reservations: [
              testReservation(),
              testReservation(id: 'rx', etat: EtatReservation.expiree),
            ],
          );
          expect(tester.takeException(), isNull);
        });
        testWidgets('B8 ($tag)', (tester) async {
          await pump(
            tester,
            '/voyageur/ticket/r1',
            reservations: [testReservation(etat: EtatReservation.annulee)],
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  test('minutesSecondes', () {
    expect(minutesSecondes(const Duration(minutes: 7, seconds: 5)), '07:05');
    expect(minutesSecondes(Duration.zero), '00:00');
  });

  test('a reservation applies a Realtime change and keeps its embeds', () {
    final r = testReservation();
    final next = r.avecChangement({'etat': 'EXPIREE', 'ignored': 1});
    expect(next.etat, EtatReservation.expiree);
    expect(next.immatriculation, '101 TU 1001');
    expect(next.villeArrivee, 'Sousse');
  });
}
