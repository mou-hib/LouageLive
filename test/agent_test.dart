import 'package:flutter_test/flutter_test.dart';
import 'package:louage_live/core/widgets/ll_button.dart';
import 'package:louage_live/core/widgets/seat_indicator.dart';
import 'package:louage_live/features/agent/data/agent_models.dart';
import 'package:louage_live/features/agent/data/agent_repository.dart';
import 'package:louage_live/features/chauffeur/data/file_error.dart';
import 'package:louage_live/features/chauffeur/data/passage.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_agent_repository.dart';

const _lri = '\u2066';
const _pdi = '\u2069';
String _iso(String s) => '$_lri$s$_pdi';

String _text(WidgetTester tester, String key) {
  final w = tester.widget(find.byKey(ValueKey(key)));
  return switch (w) {
    Text(:final data?) => data,
    _ => throw StateError('No text for $key'),
  };
}

bool _enabled(WidgetTester tester, String key) =>
    tester.widget<LLButton>(find.byKey(ValueKey(key))).onPressed != null;

final _exp = DateTime(2026, 12, 1, 7, 58);

Future<void> _ouvrirActions(WidgetTester tester, String passageId) async {
  await tester.tap(find.byKey(ValueKey('agent-actions-$passageId')));
  await tester.pumpAndSettle();
}

void main() {
  group('D1 — File de ma ligne', () {
    testWidgets('board app bar, three figures, one row per louage, '
        'red badge on the head, add / new chauffeur buttons', (tester) async {
      final repo = FakeAgentRepository(
        reservationsTete: [agentResa(expiration: _exp, scannee: true)],
        reservationsActivesCount: 2,
        departs: 4,
      );
      await pumpAgent(tester, repo);

      expect(find.text('Tunis → Sousse'), findsOneWidget);
      expect(find.text('Agent · Station Moncef Bey'), findsOneWidget);
      expect(find.byKey(const ValueKey('ll-app-bar-stripe')), findsOneWidget);
      expect(find.text('En direct'), findsNothing); // not subscribed yet
      expect(find.byKey(const ValueKey('agent-avatar')), findsOneWidget);
      expect(find.text('AG'), findsOneWidget);

      expect(_text(tester, 'agent-fig-louages'), '3');
      expect(find.text('louages en file'), findsOneWidget);
      expect(_text(tester, 'agent-fig-reservations'), '2');
      expect(find.text('réservations actives'), findsOneWidget);
      expect(_text(tester, 'agent-fig-departs'), '4');
      expect(find.text('départs aujourd\'hui'), findsOneWidget);

      for (final id in ['p1', 'p2', 'p3']) {
        expect(find.byKey(ValueKey('agent-row-$id')), findsOneWidget);
        expect(find.byKey(ValueKey('agent-actions-$id')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('agent-rang-tete')), findsOneWidget);
      expect(find.text('En remplissage · ${_iso('5/8')}'), findsOneWidget);
      expect(find.textContaining('En attente depuis'), findsNWidgets(2));
      // Not blocked: the head is not full.
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsNothing);

      expect(find.text('Ajouter un louage à la file'), findsOneWidget);
      expect(find.text('Nouveau chauffeur'), findsOneWidget);
      expect(repo.ecouterKeys, ['g1|p1']);
    });

    testWidgets('Realtime: subscribed → "En direct"; an event refetches', (
      tester,
    ) async {
      final repo = FakeAgentRepository();
      await pumpAgent(tester, repo);
      repo.signals.add(FileSignal.connecte);
      // The live dot pulses forever: pump frames instead of settling.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('En direct'), findsOneWidget);

      repo.file = agentFile().skip(1).toList();
      final loads = repo.loads;
      repo.signals.add(FileSignal.changement);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.loads, greaterThan(loads));
      expect(find.byKey(const ValueKey('agent-row-p1')), findsNothing);
      expect(_text(tester, 'agent-fig-louages'), '2');
    });

    testWidgets('empty queue', (tester) async {
      await pumpAgent(tester, FakeAgentRepository(file: const []));
      expect(find.byKey(const ValueKey('agent-file-vide')), findsOneWidget);
      expect(_text(tester, 'agent-fig-louages'), '0');
      expect(find.text('louage en file'), findsOneWidget);
    });

    testWidgets('no active line → message + logout', (tester) async {
      await pumpAgent(tester, FakeAgentRepository(ligne: null));
      expect(find.byKey(const ValueKey('agent-aucune-ligne')), findsOneWidget);
      expect(find.text('Aucune ligne attribuée'), findsOneWidget);
    });

    testWidgets('load error → message and retry', (tester) async {
      final repo = FakeAgentRepository()..error = FileError.reseau;
      await pumpAgent(tester, repo);
      expect(find.byKey(const ValueKey('agent-erreur')), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('agent-row-p1')), findsOneWidget);
    });

    testWidgets('D4 / D5 placeholders', (tester) async {
      await pumpAgent(tester, FakeAgentRepository());
      await tester.tap(find.byKey(const ValueKey('agent-ajouter-louage')));
      await tester.pumpAndSettle();
      expect(find.text('Bientôt disponible'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-nouveau-chauffeur')));
      await tester.pumpAndSettle();
      expect(find.text('Bientôt disponible'), findsOneWidget);
    });

    testWidgets('profile avatar → name, station, language, logout', (
      tester,
    ) async {
      await pumpAgent(tester, FakeAgentRepository());
      await tester.tap(find.byKey(const ValueKey('agent-avatar')));
      await tester.pumpAndSettle();
      expect(find.text('Anis Gharbi'), findsOneWidget);
      expect(find.text('Langue'), findsOneWidget);
      expect(find.byKey(const ValueKey('agent-logout')), findsOneWidget);
    });

    testWidgets('actions sheet: head → Corriger + Retirer; others → Retirer', (
      tester,
    ) async {
      await pumpAgent(tester, FakeAgentRepository());
      await _ouvrirActions(tester, 'p1');
      expect(
        find.byKey(const ValueKey('agent-action-corriger')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('agent-action-retirer')),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await _ouvrirActions(tester, 'p2');
      expect(find.byKey(const ValueKey('agent-action-corriger')), findsNothing);
      expect(
        find.byKey(const ValueKey('agent-action-retirer')),
        findsOneWidget,
      );
    });

    testWidgets('offline: banner, ⋮ and Autoriser disabled', (tester) async {
      await pumpAgent(tester, agentBloque(_exp), online: false);
      expect(
        find.text(
          'Pas de connexion. Les chiffres affichés peuvent être anciens.',
        ),
        findsOneWidget,
      );
      expect(_enabled(tester, 'agent-autoriser'), isFalse);
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('agent-actions-p1')))
            .onPressed,
        isNull,
      );
    });
  });

  group('Départ bloqué → Autoriser le départ', () {
    testWidgets('alert: plate, "1 réservation n\'est pas scannée…", outline '
        'button', (tester) async {
      await pumpAgent(tester, agentBloque(_exp));
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsOneWidget);
      expect(find.text('Départ bloqué'), findsOneWidget);
      expect(
        _text(tester, 'agent-depart-bloque-texte'),
        '1 réservation n\'est pas scannée. Elle expire à ${_iso('07:58')}.',
      );
      expect(
        tester
            .widget<LLButton>(find.byKey(const ValueKey('agent-autoriser')))
            .variant,
        LLButtonVariant.outline,
      );
      expect(find.text('Complet · ${_iso('8/8')}'), findsOneWidget);
    });

    testWidgets('no alert when the full head has only scanned reservations', (
      tester,
    ) async {
      await pumpAgent(
        tester,
        FakeAgentRepository(
          file: agentFile(teteEtat: EtatPassage.complet, places: 8),
          reservationsTete: [agentResa(expiration: _exp, scannee: true)],
        ),
      );
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsNothing);
    });

    testWidgets('sheet rows; "Attendre le voyageur" does nothing', (
      tester,
    ) async {
      final repo = agentBloque(_exp);
      await pumpAgent(tester, repo);
      await tester.tap(find.byKey(const ValueKey('agent-autoriser')));
      await tester.pumpAndSettle();

      expect(
        find.text('Autoriser le départ de ${_iso('101 TU 1001')} ?'),
        findsOneWidget,
      );
      expect(find.text('Réservation non scannée'), findsOneWidget);
      expect(find.text('Mouhib M. · 1 place'), findsOneWidget);
      expect(_text(tester, 'agent-autoriser-expire'), '07:58');
      expect(_text(tester, 'agent-autoriser-part-a'), '7/8');
      expect(
        find.text(
          'La réservation est annulée et le voyageur reçoit une notification. '
          'Cette action ne peut pas être annulée.',
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<LLButton>(
              find.byKey(const ValueKey('agent-autoriser-confirmer')),
            )
            .variant,
        LLButtonVariant.destructive,
      );
      expect(find.text('Annuler la réservation et autoriser'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('agent-autoriser-attendre')));
      await tester.pumpAndSettle();
      expect(repo.autoriserCalls, isEmpty);
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsOneWidget);
    });

    testWidgets('confirm → autoriser_depart → snackbar, the next louage '
        'moves to the front', (tester) async {
      final repo = agentBloque(_exp);
      await pumpAgent(tester, repo);
      await tester.tap(find.byKey(const ValueKey('agent-autoriser')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-autoriser-confirmer')));
      await tester.pumpAndSettle();

      expect(repo.autoriserCalls, ['p1']);
      expect(
        find.text(
          '${_iso('101 TU 1001')} est parti. Le louage suivant passe en tête.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsNothing);
      expect(find.byKey(const ValueKey('agent-row-p1')), findsNothing);
      expect(_text(tester, 'agent-fig-louages'), '2');
      expect(_text(tester, 'agent-fig-departs'), '1');
      // 102 TU 1002 is now the head (red badge, filling).
      final tete = find.ancestor(
        of: find.byKey(const ValueKey('agent-rang-tete')),
        matching: find.byKey(const ValueKey('agent-row-p2')),
      );
      expect(tete, findsOneWidget);
      expect(repo.ecouterKeys.last, 'g1|p2');
    });

    testWidgets('a refusal stays in the sheet as a banner', (tester) async {
      final repo = agentBloque(_exp)..rpcError = FileError.accesRefuse;
      await pumpAgent(tester, repo);
      await tester.tap(find.byKey(const ValueKey('agent-autoriser')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-autoriser-confirmer')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('agent-autoriser-erreur')),
        findsOneWidget,
      );
      expect(
        find.text('Ce louage n\'est pas sur votre ligne.'),
        findsOneWidget,
      );
    });

    testWidgets('the ticket gets scanned meanwhile → the sheet closes', (
      tester,
    ) async {
      final repo = agentBloque(_exp);
      await pumpAgent(tester, repo);
      await tester.tap(find.byKey(const ValueKey('agent-autoriser')));
      await tester.pumpAndSettle();
      repo.reservationsTete = [agentResa(expiration: _exp, scannee: true)];
      repo.signals.add(FileSignal.changement);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Réservation non scannée'), findsNothing);
      expect(find.byKey(const ValueKey('agent-depart-bloque')), findsNothing);
    });
  });

  group('D3 — Retirer', () {
    testWidgets('head: rows Position / Ensuite / Chauffeur prévenu, then '
        'retirer_louage', (tester) async {
      final repo = FakeAgentRepository();
      await pumpAgent(tester, repo);
      await _ouvrirActions(tester, 'p1');
      await tester.tap(find.byKey(const ValueKey('agent-action-retirer')));
      await tester.pumpAndSettle();

      expect(
        find.text('Retirer ${_iso('101 TU 1001')} de la file ?'),
        findsOneWidget,
      );
      expect(_text(tester, 'agent-retirer-position'), '1er');
      expect(
        _text(tester, 'agent-retirer-ensuite'),
        '${_iso('102 TU 1002')} passe en tête',
      );
      expect(_text(tester, 'agent-retirer-chauffeur'), 'Oui · Karim S.');
      expect(find.text('Garder dans la file'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('agent-retirer-confirmer')));
      await tester.pumpAndSettle();
      expect(repo.retirerCalls, ['p1']);
      expect(
        find.text('${_iso('101 TU 1001')} a été retiré de la file.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('agent-row-p1')), findsNothing);
    });

    testWidgets('middle / last rows: who moves up, chauffeur without account', (
      tester,
    ) async {
      await pumpAgent(tester, FakeAgentRepository());
      await _ouvrirActions(tester, 'p2');
      await tester.tap(find.byKey(const ValueKey('agent-action-retirer')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'agent-retirer-position'), '2e');
      expect(
        _text(tester, 'agent-retirer-ensuite'),
        '${_iso('103 TU 1003')} avance d\'une place',
      );
      await tester.tap(find.byKey(const ValueKey('agent-retirer-garder')));
      await tester.pumpAndSettle();

      await _ouvrirActions(tester, 'p3');
      await tester.tap(find.byKey(const ValueKey('agent-action-retirer')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'agent-retirer-ensuite'), 'Aucun louage derrière');
      expect(_text(tester, 'agent-retirer-chauffeur'), 'Non (sans compte)');
    });

    testWidgets('refusal → banner in agent wording', (tester) async {
      final repo = FakeAgentRepository()
        ..rpcError = FileError.passageDejaTermine;
      await pumpAgent(tester, repo);
      await _ouvrirActions(tester, 'p2');
      await tester.tap(find.byKey(const ValueKey('agent-action-retirer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-retirer-confirmer')));
      await tester.pumpAndSettle();
      expect(find.text('Ce louage n\'est plus dans la file.'), findsOneWidget);
    });
  });

  group('D2 — Corriger les places', () {
    Future<FakeAgentRepository> ouvrir(
      WidgetTester tester, {
      int places = 8,
      int reservations = 1,
    }) async {
      final repo = FakeAgentRepository(
        file: agentFile(
          teteEtat: places == 8
              ? EtatPassage.complet
              : EtatPassage.enRemplissage,
          places: places,
        ),
        reservationsTete: [
          for (var i = 0; i < reservations; i++)
            agentResa(id: 'r$i', expiration: _exp, scannee: true),
        ],
      );
      await pumpAgent(tester, repo);
      await _ouvrirActions(tester, 'p1');
      await tester.tap(find.byKey(const ValueKey('agent-action-corriger')));
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('plate title, two figures, SeatIndicator, 80px keys, '
        'Enregistrer disabled while unchanged', (tester) async {
      await ouvrir(tester);
      expect(find.text(_iso('101 TU 1001')), findsOneWidget);
      expect(find.byKey(const ValueKey('ll-app-bar-stripe')), findsNothing);
      expect(find.text('DANS L\'APP'), findsOneWidget);
      expect(find.text('COMPTÉ SUR PLACE'), findsOneWidget);
      expect(_text(tester, 'agent-dans-app'), '8/8');
      expect(_text(tester, 'agent-compte'), '8/8');
      expect(find.byType(SeatIndicator), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('seat-stepper-minus'))),
        const Size.square(80),
      );
      expect(find.text('Enregistrer ${_iso('8/8')}'), findsOneWidget);
      expect(_enabled(tester, 'agent-enregistrer'), isFalse);
      expect(
        _text(tester, 'agent-corriger-aide'),
        'Comptez les voyageurs assis dans le louage. Minimum 1 : une '
        'réservation est déjà comptée.',
      );
    });

    testWidgets('−1 → 7/8 → Enregistrer 7/8 → corriger_places, back to D1', (
      tester,
    ) async {
      final repo = await ouvrir(tester);
      await tester.tap(find.byKey(const ValueKey('seat-stepper-minus')));
      await tester.pump();
      expect(_text(tester, 'agent-compte'), '7/8');
      expect(_text(tester, 'agent-dans-app'), '8/8');
      expect(_enabled(tester, 'agent-enregistrer'), isTrue);
      await tester.tap(find.byKey(const ValueKey('agent-enregistrer')));
      await tester.pumpAndSettle();

      expect(repo.corrigerCalls, [('p1', 7)]);
      expect(find.text('Places corrigées : ${_iso('7/8')}.'), findsOneWidget);
      expect(find.text('En remplissage · ${_iso('7/8')}'), findsOneWidget);
    });

    testWidgets('back to the same value → disabled again; min = reservations, '
        'max = 8', (tester) async {
      await ouvrir(tester, places: 3, reservations: 2);
      expect(_text(tester, 'agent-compte'), '3/8');
      await tester.tap(find.byKey(const ValueKey('seat-stepper-minus')));
      await tester.pump();
      expect(_text(tester, 'agent-compte'), '2/8');
      // 2 reservations counted: cannot go lower.
      expect(
        tester
            .widget<OutlinedButton>(
              find.descendant(
                of: find.byKey(const ValueKey('seat-stepper-minus')),
                matching: find.byType(OutlinedButton),
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const ValueKey('seat-stepper-plus')));
      await tester.pump();
      expect(_enabled(tester, 'agent-enregistrer'), isFalse);
      for (var i = 0; i < 8; i++) {
        await tester.tap(find.byKey(const ValueKey('seat-stepper-plus')));
        await tester.pump();
      }
      expect(_text(tester, 'agent-compte'), '8/8');
    });

    testWidgets('PLACES_SOUS_RESERVATIONS → banner', (tester) async {
      final repo = await ouvrir(tester);
      repo.rpcError = FileError.placesSousReservations;
      await tester.tap(find.byKey(const ValueKey('seat-stepper-minus')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('agent-enregistrer')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('agent-corriger-erreur')),
        findsOneWidget,
      );
      expect(
        find.text('Impossible : moins de places que de réservations.'),
        findsOneWidget,
      );
    });

    testWidgets('the louage leaves meanwhile → "plus en tête"', (tester) async {
      final repo = await ouvrir(tester);
      repo.file = agentFile().skip(1).toList();
      repo.signals.add(FileSignal.changement);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('agent-corriger-plus-en-tete')),
        findsOneWidget,
      );
      await tester.tap(find.text('Retour à la file'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('agent-row-p2')), findsOneWidget);
    });
  });

  test('AgentLigne.initiales', () {
    expect(testAgentLigne.initiales, 'AG');
    const sansNom = AgentLigne(
      ligneId: 'g',
      stationNom: 's',
      stationVille: 'v',
      villeArrivee: 'a',
    );
    expect(sansNom.initiales, '?');
  });

  group('small phone (320×640), FR/AR, light/dark: no overflow', () {
    for (final locale in const [Locale('fr'), Locale('ar')]) {
      for (final dark in [false, true]) {
        final name = '(${locale.languageCode}${dark ? ', dark' : ''})';
        Future<void> small(WidgetTester tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
        }

        testWidgets('D1 blocked + sheets $name', (tester) async {
          await small(tester);
          final repo = agentBloque(_exp);
          await pumpAgent(tester, repo, locale: locale, dark: dark);
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('agent-autoriser')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final attendre = find.byKey(
            const ValueKey('agent-autoriser-attendre'),
          );
          await tester.ensureVisible(attendre);
          await tester.pumpAndSettle();
          await tester.tap(attendre);
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('agent-actions-p3')),
            100,
            scrollable: find
                .descendant(
                  of: find.byType(RefreshIndicator),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await _ouvrirActions(tester, 'p3');
          await tester.tap(find.byKey(const ValueKey('agent-action-retirer')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('D2 $name', (tester) async {
          await small(tester);
          final repo = agentBloque(_exp);
          await pumpAgent(
            tester,
            repo,
            locale: locale,
            dark: dark,
            initial: '/agent/corriger/p1',
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(SeatIndicator), findsOneWidget);
        });
      }
    }
  });

  test('AgentFileEntree.fromRow', () {
    final e = AgentFileEntree.fromRow({
      'passage_id': 'p',
      'louage_id': 'l',
      'immatriculation': '1 TU 1',
      'etat': 'COMPLET',
      'places_occupees': 8,
      'capacite': 8,
      'rang': 1,
      'heure_entree': '2026-12-01T06:40:00+00:00',
    });
    expect(e.tete, isTrue);
    expect(e.aChauffeur, isFalse);
    expect(e.withChauffeur(' Karim ', '').chauffeurPrenom, 'Karim');
  });
}
