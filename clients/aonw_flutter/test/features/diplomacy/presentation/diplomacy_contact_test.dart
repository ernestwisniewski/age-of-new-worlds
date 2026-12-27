import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

void main() {
  testWidgets(
    'contact selection scopes conversation and history without idle polling',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 1300));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final requests = <(String, bool)>[];
      final tradeRequests = <String>[];
      final actions = <DiplomacyActionView>[];
      Widget app({int revision = 0, bool lost = false}) => LocalizedTestApp(
        home: Scaffold(
          body: DiplomacyPanel(
            actorPlayerId: 'player-1',
            playerNames: const {'player-2': 'Aleksandra', 'player-3': 'Beata'},
            view: _view(lost: lost),
            state: DiplomacyState(history: testDiplomacyHistory()),
            inspectionScope: revision,
            onInspectTradeOffers: tradeRequests.add,
            onInspectHistory: (target, {bool earlier = false}) =>
                requests.add((target, earlier)),
            onAction: actions.add,
          ),
        ),
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(requests, [('player-2', false)]);
      expect(tradeRequests, ['player-2']);
      expect(
        find.byKey(const ValueKey('diplomacy-history-chart')),
        findsOneWidget,
      );
      await tester.pumpWidget(app());
      await tester.pump(const Duration(seconds: 10));
      expect(requests, hasLength(1));
      expect(tradeRequests, hasLength(1));
      await tester.tap(find.byKey(const ValueKey('earlier-diplomacy-history')));
      expect(requests.last, ('player-2', true));
      await tester.tap(find.byKey(const ValueKey('diplomacy-target')));
      await tester.pumpAndSettle();
      expect(requests, hasLength(2));
      expect(tradeRequests, ['player-2']);
      final beata = find.text('Beata');
      await tester.ensureVisible(beata);
      await tester.tap(beata);
      await tester.pump();
      expect(requests.last, ('player-3', false));
      expect(
        find.byKey(const ValueKey('diplomacy-history-chart')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey(('accept-proposal', 'proposal-1'))),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey(('diplomatic-message', 'message-1'))),
        findsNothing,
      );
      await reviewAndConfirmWar(tester, actions, name: 'Beata');
      expect(
        (actions.single as DeclareWarActionView).targetPlayerId,
        'player-3',
      );
      await tester.pumpWidget(app(revision: 1));
      await tester.pump();
      expect(requests.last, ('player-3', false));
      expect(requests, hasLength(4));
      expect(tradeRequests, ['player-2', 'player-3', 'player-3']);
      await tester.pumpWidget(app(revision: 2, lost: true));
      await tester.pump();
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('submit-diplomacy-action')),
            )
            .onPressed,
        isNull,
      );
      expect(requests, hasLength(4));
      expect(tradeRequests, ['player-2', 'player-3', 'player-3']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'history entries are accessible and emit only pagination intent',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.binding.setSurfaceSize(const Size(1000, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: DiplomacyPanel(
              actorPlayerId: 'player-1',
              view: testDiplomacyView(),
              readOnly: true,
              state: DiplomacyState(history: testDiplomacyHistory()),
              onAction: (_) => fail('read only'),
              onInspectHistory: (_, {bool earlier = false}) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show changes'));
      await tester.pumpAndSettle();
      expect(find.text('Declaration of war'), findsOneWidget);
      expect(find.text('Turn 1 · change 4 · score -40'), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
}

DiplomacyView _view({required bool lost}) {
  final source = testDiplomacyView(
    status: DiplomaticRelationStatusView.hostile,
  );
  return DiplomacyView(
    relations: [
      ...source.relations,
      if (!lost)
        const DiplomaticRelationView(
          counterpartPlayerId: 'player-3',
          status: DiplomaticRelationStatusView.neutral,
          relationScore: 0,
          statusExpiresOnTurn: null,
          lastChangedTurn: null,
          lastChangeReason: null,
        ),
    ],
    proposals: source.proposals,
    messages: source.messages,
    resourceTradeAgreements: source.resourceTradeAgreements,
  );
}
