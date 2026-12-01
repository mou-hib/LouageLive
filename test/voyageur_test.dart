import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:louage_live/core/l10n/app_localizations_delegates.dart';
import 'package:louage_live/core/theme/app_theme.dart';
import 'package:louage_live/core/widgets/live_badge.dart';
import 'package:louage_live/core/widgets/louage_card.dart';
import 'package:louage_live/core/widgets/plate_text.dart';
import 'package:louage_live/core/widgets/seat_indicator.dart';
import 'package:louage_live/features/chauffeur/logic/chauffeur_providers.dart'
    show liveStaleAfter;
import 'package:louage_live/features/voyageur/data/voyageur_repository.dart';
import 'package:louage_live/features/voyageur/logic/lignes_live.dart';
import 'package:louage_live/features/voyageur/presentation/confirmer_screen.dart';
import 'package:louage_live/features/voyageur/presentation/departs_screen.dart';
import 'package:louage_live/features/voyageur/presentation/file_ligne_screen.dart';
import 'package:louage_live/features/voyageur/presentation/widgets/ligne_cards.dart';
import 'package:louage_live/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_voyageur_repository.dart';

Finder _plate(String p) => find.text(PlateText.isolate(p));

FilledButton _reserveButton(WidgetTester tester) => tester.widget<FilledButton>(
  find.descendant(
    of: find.byKey(const ValueKey('reserve-button')),
    matching: find.byType(FilledButton),
  ),
);

/// A Realtime event reaches the screen (delivery, then a frame).
Future<void> _frame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// Lets the reconciliation refetch (debounced) run.
Future<void> _reconcile(WidgetTester tester) async {
  await tester.pump(LignesLiveNotifier.reconciliation);
  await tester.pumpAndSettle();
}

Widget _badge(DateTime? lastSign, {bool subscribed = true}) => MaterialApp(
  theme: AppTheme.light(),
  locale: const Locale('fr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: Scaffold(
      body: AutoLiveBadge(
        online: true,
        subscribed: subscribed,
        lastSign: lastSign,
        staleAfter: liveStaleAfter,
      ),
    ),
  ),
);

void main() {
  group('AutoLiveBadge', () {
    testWidgets('live under 30 s without events, stale after', (tester) async {
      await tester.pumpWidget(
        _badge(DateTime.now().subtract(const Duration(seconds: 29))),
      );
      expect(find.text('En direct'), findsOneWidget);
      await tester.pumpWidget(
        _badge(DateTime.now().subtract(const Duration(seconds: 31))),
      );
      expect(find.text('En direct'), findsNothing);
      expect(find.text('Mis à jour il y a 31 s'), findsOneWidget);
      await tester.pumpWidget(_badge(DateTime.now(), subscribed: false));
      expect(find.text('En direct'), findsNothing);
    });
  });

  group('B2 Accueil', () {
    testWidgets('header, greeting, search defaults, empty "Mes lignes"', (
      tester,
    ) async {
      await pumpVoyageurApp(tester, FakeVoyageurRepository());

      expect(find.text('Louage Live'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      expect(find.text('Bonjour Amira'), findsOneWidget);
      // DE defaults to Moncef Bey even though it is not the first station.
      expect(find.text('Station Moncef Bey'), findsOneWidget);
      expect(find.text('Toutes les destinations'), findsOneWidget);
      expect(find.text('MES LIGNES'), findsOneWidget);
      expect(
        find.text('Les lignes que vous consultez apparaîtront ici, en direct.'),
        findsOneWidget,
      );
      // Bottom navigation.
      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Réservations'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('VERS + swap, then "Voir les départs" opens B3 filtered', (
      tester,
    ) async {
      await pumpVoyageurApp(tester, FakeVoyageurRepository());
      final swap = find.byKey(const ValueKey('search-swap'));
      // No city chosen: nothing to swap with.
      expect(tester.widget<IconButton>(swap).onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('search-to')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sousse').last);
      await tester.pumpAndSettle();
      expect(find.text('Sousse'), findsOneWidget);

      await tester.tap(swap);
      await tester.pumpAndSettle();
      expect(find.text('Station Sousse'), findsOneWidget);
      expect(find.text('Tunis'), findsOneWidget);

      await tester.tap(swap);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voir les départs'));
      await tester.pumpAndSettle();
      final b3 = tester.widget<DepartsScreen>(find.byType(DepartsScreen));
      expect((b3.stationId, b3.vers), ('s1', 'Sousse'));
      expect(find.byType(LigneDepartCard), findsOneWidget);
    });

    testWidgets('"Mes lignes": compact live cards, amber chip for few seats', (
      tester,
    ) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        prefs: {
          'voyageur.lignes_recentes.u1': ['g1', 'g2'],
        },
      );
      expect(find.byType(LigneMiniCard), findsNWidgets(2));
      expect(find.text('Tunis → Sousse'), findsOneWidget);
      // 5/8 with data: an ETA. 7/8: "1 place restante".
      expect(find.textContaining('Départ estimé'), findsOneWidget);
      expect(find.text('1 place restante'), findsOneWidget);
      expect(find.byType(LiveBadge), findsOneWidget);
    });

    testWidgets('bell opens the notifications placeholder', (tester) async {
      await pumpVoyageurApp(tester, FakeVoyageurRepository());
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Bientôt disponible'), findsOneWidget);
    });

    testWidgets('tabs: Réservations placeholder, Profil with logout', (
      tester,
    ) async {
      await pumpVoyageurApp(tester, FakeVoyageurRepository());
      await tester.tap(find.text('Réservations'));
      await tester.pumpAndSettle();
      expect(find.text('Aucune réservation'), findsOneWidget);
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Se déconnecter'), findsOneWidget);
      expect(find.text('voyageur2@louage.test'), findsOneWidget);
    });
  });

  group('B3 Résultats', () {
    testWidgets('skeletons while loading, then one card per line', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository()..filesGate = Completer<void>();
      await pumpVoyageurApp(tester, repo);
      await _goNoSettle(tester, '/voyageur/departs/s1');
      expect(find.byType(LigneCardSkeleton), findsWidgets);
      expect(find.text('Départs · Station Moncef Bey'), findsOneWidget);

      repo.filesGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LigneCardSkeleton), findsNothing);
      expect(find.byType(LigneDepartCard), findsNWidgets(3));
      expect(
        find.text('3 lignes depuis Tunis. Seul le louage en tête se remplit.'),
        findsOneWidget,
      );
      // Sousse: 12 DT, head 5/8 "En remplissage", 2 behind it.
      expect(find.text('Sousse'), findsOneWidget);
      expect(find.text('12 DT'), findsOneWidget);
      expect(find.text('En remplissage'), findsOneWidget);
      expect(find.text('\u2066+2\u2069 en file'), findsOneWidget);
      // Sfax 7/8: "Presque complet", no ETA data → "—".
      expect(find.text('Presque complet'), findsOneWidget);
      expect(find.text('Départ estimé \u2066—\u2069'), findsOneWidget);
      // Nabeul: no louage.
      expect(find.text('Aucun louage en file'), findsOneWidget);
      // One Realtime channel for the three lines.
      expect(repo.ecouterCalls.single.toSet(), {'g1', 'g2', 'g3'});
    });

    testWidgets('empty state when the station has no line to the city', (
      tester,
    ) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/departs/s1?vers=Gafsa',
      );
      expect(find.text('Aucune ligne'), findsOneWidget);
      expect(find.byType(LigneDepartCard), findsNothing);
    });

    testWidgets('a +1 on one line updates only that card, in place', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository();
      await pumpVoyageurApp(tester, repo, location: '/voyageur/departs/s1');
      SeatIndicator seats(String ligneId) => tester.widget<SeatIndicator>(
        find.descendant(
          of: find.byKey(ValueKey(ligneId)),
          matching: find.byType(SeatIndicator),
        ),
      );
      final sfaxBefore = seats('g2');
      final loads = repo.filesCalls;

      repo.update(repo.file.first, places: 6);
      await _frame(tester);
      // Shown at once, before any refetch.
      expect(seats('g1').occupied, 6);
      expect(repo.filesCalls, loads);
      // The Sfax card did not rebuild (same widget instance).
      expect(identical(seats('g2'), sfaxBefore), isTrue);

      repo.file = testFileSousse(places: 6);
      await _reconcile(tester);
      expect(repo.filesCalls, loads + 1);
      expect(seats('g1').occupied, 6);
      expect(identical(seats('g2'), sfaxBefore), isTrue);
    });
  });

  group('B4 File d\'une ligne', () {
    testWidgets('hero, figures, next louages, reserve bar', (tester) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/ligne/g1',
      );
      expect(find.byType(FileLigneScreen), findsOneWidget);
      expect(find.text('Tunis → Sousse'), findsOneWidget);
      expect(find.byKey(const ValueKey('ll-app-bar-stripe')), findsOneWidget);
      expect(find.text('EN TÊTE DE FILE'), findsOneWidget);
      expect(_plate('101 TU 1001'), findsOneWidget);
      expect(find.text('En remplissage'), findsOneWidget);

      final hero = tester.widget<SeatIndicator>(
        find.byKey(const ValueKey('hero-seats')),
      );
      expect(hero.size, SeatIndicatorSize.hero);
      final count = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('hero-seats')),
          matching: find.byKey(const ValueKey('seat-count')),
        ),
      );
      expect(count.data, '5/8');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byKey(const ValueKey('hero-seats')),
          matching: find.byKey(const ValueKey('seat-count')),
        ),
      );
      expect(paragraph.text.style?.fontSize, 64);
      expect(LLText.boardXl.fontSize, 64);

      // 13 seats in 20 min → 3 free seats in 5 min.
      expect(find.text('DÉPART ESTIMÉ'), findsOneWidget);
      expect(find.text('dans ~\u20665\u2069 min'), findsOneWidget);
      expect(find.text('PLACES LIBRES'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('free-seats-value')))
            .data,
        '3',
      );
      expect(find.text('12 DT'), findsOneWidget);

      expect(find.text('ENSUITE DANS LA FILE'), findsOneWidget);
      expect(find.byType(LouageCard), findsNWidgets(2));
      expect(_plate('102 TU 1002'), findsOneWidget);
      expect(_plate('103 TU 1003'), findsOneWidget);

      expect(_reserveButton(tester).onPressed, isNotNull);
      expect(find.text('Réserver une place · 12 DT'), findsOneWidget);
      await tester.tap(find.text('Réserver une place · 12 DT'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmerScreen), findsOneWidget);
    });

    testWidgets('opening B4 adds the line to "Mes lignes"', (tester) async {
      final c = await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/ligne/g1',
      );
      c.router.go('/voyageur');
      await tester.pumpAndSettle();
      expect(find.byType(LigneMiniCard), findsOneWidget);
    });

    testWidgets('COMPLET head: reserve disabled with the reason', (
      tester,
    ) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(
          file: testFileSousse(places: 8, etat: 'COMPLET'),
        ),
        location: '/voyageur/ligne/g1',
      );
      expect(find.text('Complet'), findsOneWidget);
      expect(_reserveButton(tester).onPressed, isNull);
      expect(
        find.text(
          'Ce louage est complet. Le suivant prend la tête dès son départ.',
        ),
        findsOneWidget,
      );
      expect(find.text('Départ imminent'), findsOneWidget);
    });

    testWidgets('no data for an ETA → "—"', (tester) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(
          historique: const [],
          file: testFileSousse(avecDebut: false),
        ),
        location: '/voyageur/ligne/g1',
      );
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('eta-value'))).data,
        '—',
      );
      expect(find.text('Pas encore assez de données'), findsOneWidget);
    });

    testWidgets('live: +1 in place, the rows behind are not rebuilt; head '
        'leaves → the next one moves up', (tester) async {
      final repo = FakeVoyageurRepository();
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ligne/g1');
      final rowsBefore = tester.widgetList<LouageCard>(find.byType(LouageCard));
      final loads = repo.filesCalls;

      repo.update(repo.file.first, places: 8, etat: 'COMPLET');
      await _frame(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('free-seats-value')))
            .data,
        '0',
      );
      expect(_reserveButton(tester).onPressed, isNull);
      expect(repo.filesCalls, loads);
      final rowsAfter = tester.widgetList<LouageCard>(find.byType(LouageCard));
      for (final (a, b) in _zip(rowsBefore, rowsAfter)) {
        expect(identical(a, b), isTrue);
      }

      // The head leaves (PARTI): 102 is now head, 103 is rank 2.
      repo.update(repo.file.first, etat: 'PARTI');
      await tester.pumpAndSettle();
      expect(_plate('101 TU 1001'), findsNothing);
      expect(find.byType(LouageCard), findsOneWidget);
      expect(tester.widget<LouageCard>(find.byType(LouageCard)).rank, 2);
      expect(_plate('103 TU 1003'), findsOneWidget);
    });

    testWidgets('a fetch that started before a live event is dropped', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository();
      final c = await pumpVoyageurApp(
        tester,
        repo,
        location: '/voyageur/ligne/g1',
      );
      // A pull-to-refresh starts with the old count (5)...
      repo.filesGate = Completer<void>();
      final refresh = c.read(lignesLiveProvider('g1').notifier).rafraichir();
      await tester.pump();
      // ...then the chauffeur's +1 arrives (6) before it returns.
      repo.update(repo.file.first, places: 6);
      await _frame(tester);
      String freeSeats() => tester
          .widget<Text>(find.byKey(const ValueKey('free-seats-value')))
          .data!;
      expect(freeSeats(), '2');

      repo.file = testFileSousse(places: 6);
      repo.filesGate!.complete();
      repo.filesGate = null;
      await refresh;
      await tester.pump();
      // Never back to 3 free seats for an instant.
      expect(freeSeats(), '2');
      await _reconcile(tester);
      expect(freeSeats(), '2');
    });

    testWidgets('LiveBadge: live once subscribed; refetch on reconnect', (
      tester,
    ) async {
      final repo = FakeVoyageurRepository();
      await pumpVoyageurApp(tester, repo, location: '/voyageur/ligne/g1');
      expect(find.text('En direct'), findsNothing);
      repo.signals.add(const LigneConnectee());
      await _frame(tester);
      expect(find.text('En direct'), findsOneWidget);

      repo.signals.add(const LigneDeconnectee());
      await _frame(tester);
      expect(find.text('En direct'), findsNothing);

      final loads = repo.filesCalls;
      repo.signals.add(const LigneConnectee());
      await _frame(tester);
      expect(repo.filesCalls, loads + 1);
      expect(find.text('En direct'), findsOneWidget);
    });

    testWidgets('offline: banner, reserve disabled', (tester) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/ligne/g1',
        online: false,
      );
      expect(
        find.text(
          'Pas de connexion. Les places affichées peuvent être anciennes.',
        ),
        findsOneWidget,
      );
      expect(_reserveButton(tester).onPressed, isNull);
    });

    testWidgets('Arabic: RTL title, LTR plates and times, dots fill from the '
        'right', (tester) async {
      await pumpVoyageurApp(
        tester,
        FakeVoyageurRepository(),
        location: '/voyageur/ligne/g1',
        locale: const Locale('ar'),
      );
      final screen = find.byType(FileLigneScreen);
      expect(Directionality.of(tester.element(screen)), TextDirection.rtl);
      expect(find.text('تونس ← سوسة'), findsOneWidget);

      final plate = tester.widget<Text>(_plate('101 TU 1001'));
      expect(plate.textDirection, TextDirection.ltr);
      for (final key in ['eta-value', 'free-seats-value']) {
        expect(
          tester.widget<Text>(find.byKey(ValueKey(key))).textDirection,
          TextDirection.ltr,
          reason: key,
        );
      }

      Finder dot(int i) => find.descendant(
        of: find.byKey(const ValueKey('hero-seats')),
        matching: find.byKey(ValueKey('seat-$i')),
      );
      // Seat 0 (first filled) is the right-most of the first row.
      expect(
        tester.getCenter(dot(0)).dx,
        greaterThan(tester.getCenter(dot(1)).dx),
      );
      expect(
        tester.getCenter(dot(1)).dx,
        greaterThan(tester.getCenter(dot(3)).dx),
      );
      // And the first seat sits on the right side of the screen.
      final first = tester.getRect(dot(0));
      final body = tester.getRect(screen);
      expect(body.right - first.right, lessThan(first.left - body.left));
    });
  });
}

/// Navigates without pumpAndSettle (skeletons pulse forever).
Future<ProviderContainer> _goNoSettle(
  WidgetTester tester,
  String location,
) async {
  final c = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  c.router.go(location);
  await tester.pump();
  await tester.pump();
  return c;
}

/// Pairs two iterables (equal length).
Iterable<(A, B)> _zip<A, B>(Iterable<A> a, Iterable<B> b) sync* {
  final ib = b.iterator;
  for (final x in a) {
    ib.moveNext();
    yield (x, ib.current);
  }
}
