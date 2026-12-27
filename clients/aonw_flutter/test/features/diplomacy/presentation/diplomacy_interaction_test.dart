import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/diplomacy/application/diplomacy_state.dart';
import 'package:aonw_flutter/features/diplomacy/presentation/diplomacy_overlay.dart';
import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import 'diplomacy_fixture.dart';

void main() {
  testWidgets('expired requests leave no response controls', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1024, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(testDiplomacyView(), currentTurn: 8));
    expect(
      find.byKey(const ValueKey(('diplomacy-filter', 'replies'))),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey(('accept-proposal', 'proposal-1'))),
      findsNothing,
    );
    expect(find.text('Response window closed'), findsOneWidget);
    expect(find.text('Conciliatory'), findsNothing);
    expect(find.text('You receive 7 gold if you accept.'), findsNothing);
  });

  testWidgets('outgoing truce terms only charge gold on acceptance', (
    tester,
  ) async {
    final source = testDiplomacyView(
      status: DiplomaticRelationStatusView.hostile,
    );
    final view = DiplomacyView(
      relations: source.relations,
      proposals: const [
        DiplomaticProposalView(
          id: 'out',
          fromPlayerId: 'player-1',
          toPlayerId: 'player-2',
          kind: DiplomaticProposalKindView.truce,
          createdTurn: 2,
          expiresOnTurn: 6,
          goldPayment: 13,
        ),
      ],
      messages: const [],
      resourceTradeAgreements: const [],
    );
    await tester.pumpWidget(_app(view, currentTurn: 5));
    expect(find.text('You pay 13 gold if they accept.'), findsOneWidget);
    expect(find.text('Expires on turn 6 (1 turn)'), findsOneWidget);
    expect(
      find.byKey(const ValueKey(('accept-proposal', 'out'))),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey(('diplomacy-filter', 'replies'))),
      findsNothing,
    );
  });

  testWidgets('a treaty countdown follows the match even without history', (
    tester,
  ) async {
    for (final (turn, expected) in [
      (5, 'Expires on turn 8 (3 turns)'),
      (7, 'Expires on turn 8 (1 turn)'),
      (8, 'Expires on turn 8'),
    ]) {
      await tester.pumpWidget(_app(testDiplomacyView(), currentTurn: turn));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey(('diplomatic-relation', 'player-2'))),
          matching: find.text(expected),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('empty panel can close and the first contact loads once', (
    tester,
  ) async {
    var closed = 0;
    final requests = <String>[];
    Widget app(DiplomacyView view) =>
        _app(view, onClose: () => closed++, inspect: requests.add);
    await tester.pumpWidget(app(const DiplomacyView.empty()));
    await tester.pumpAndSettle();
    expect(find.text('No contacts'), findsOneWidget);
    expect(find.byKey(const ValueKey('diplomacy-action')), findsNothing);
    expect(requests, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, 1);

    final source = testDiplomacyView(
      status: DiplomaticRelationStatusView.hostile,
    );
    await tester.pumpWidget(
      app(
        DiplomacyView(
          relations: source.relations,
          messages: const [],
          proposals: const [],
          resourceTradeAgreements: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requests, ['player-2']);
    expect(find.text('No contacts'), findsNothing);
    expect(find.text('Proposals'), findsNothing);
    expect(find.text('Private messages'), findsNothing);
    expect(find.text('Resource agreements'), findsNothing);
    final submit = find.byKey(const ValueKey('submit-diplomacy-action'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    expect(
      find.descendant(of: submit, matching: find.text('Send')),
      findsOneWidget,
    );
  });

  testWidgets(
    'chart inspects a local change without issuing an order or query',
    (tester) async {
      final requests = <String>[];
      await tester.pumpWidget(_app(testDiplomacyView(), inspect: requests.add));
      await tester.pumpAndSettle();
      final plot = tester.getRect(
        find.byKey(const ValueKey('diplomacy-history-chart')),
      );
      expect(find.text('Turn 7 · change 4 · score 12'), findsOneWidget);
      await tester.tapAt(plot.centerLeft + const Offset(6, 10));
      await tester.pumpAndSettle();
      expect(find.text('Declaration of war'), findsOneWidget);
      expect(find.text('Turn 1 · change 4 · score -40'), findsOneWidget);
      await tester.tapAt(plot.centerRight - const Offset(6, 0));
      await tester.pumpAndSettle();
      expect(find.text('Turn 7 · change 4 · score 12'), findsOneWidget);
      expect(requests, ['player-2']);
    },
  );

  testWidgets(
    'proposal precedes a new action and unfinished messages come first',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 1500));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final source = testDiplomacyView();
      await tester.pumpWidget(
        _app(
          DiplomacyView(
            relations: source.relations,
            proposals: source.proposals,
            resourceTradeAgreements: source.resourceTradeAgreements,
            messages: [_pastMessage(0), ...source.messages],
          ),
        ),
      );
      final offer = find.byKey(
        const ValueKey(('accept-proposal', 'proposal-1')),
      );
      final action = find.byKey(const ValueKey('diplomacy-action'));
      expect(
        tester.getRect(offer).bottom,
        lessThan(tester.getRect(action).top),
      );
      final pending = find.byKey(
        const ValueKey(('diplomatic-message', 'message-1')),
      );
      final past = find.byKey(const ValueKey(('diplomatic-message', 'past-0')));
      expect(
        tester.getRect(pending).bottom,
        lessThanOrEqualTo(tester.getRect(past).top),
      );
      expect(find.textContaining('Relation change: 0'), findsNothing);
    },
  );

  testWidgets('gift draft survives scrolling through long conversations', (
    tester,
  ) async {
    final source = testDiplomacyView(
      status: DiplomaticRelationStatusView.hostile,
    );
    await tester.pumpWidget(
      _app(
        DiplomacyView(
          relations: source.relations,
          proposals: const [],
          resourceTradeAgreements: const [],
          messages: [for (var i = 0; i < 20; i++) _pastMessage(i)],
        ),
      ),
    );
    final action = find.byKey(const ValueKey('diplomacy-action'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gold gift').last);
    await tester.pumpAndSettle();
    final amount = find.byKey(const ValueKey('diplomacy-amount'));
    await tester.enterText(amount, '9');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final end = find.byKey(const ValueKey(('diplomatic-message', 'past-19')));
    final list = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(end, 240, scrollable: list);
    await tester.scrollUntilVisible(action, -240, scrollable: list);
    expect(tester.widget<TextField>(amount).controller!.text, '9');
  });
}

Widget _app(
  DiplomacyView view, {
  int? currentTurn,
  VoidCallback? onClose,
  ValueChanged<String>? inspect,
}) => LocalizedTestApp(
  theme: AonwTheme.dark,
  home: Scaffold(
    body: DiplomacyPanel(
      actorPlayerId: 'player-1',
      currentTurn: currentTurn,
      playerNames: const {'player-1': 'Ernest', 'player-2': 'Aleksandra'},
      view: view,
      state: DiplomacyState(history: testDiplomacyHistory()),
      onClose: onClose,
      onInspectHistory: inspect == null
          ? null
          : (target, {bool earlier = false}) => inspect(target),
      onAction: (_) => fail('Only explicit commands may change a relationship'),
    ),
  ),
);

DiplomaticMessageView _pastMessage(int index) => DiplomaticMessageView(
  id: 'past-$index',
  fromPlayerId: 'player-1',
  toPlayerId: 'player-2',
  topic: DiplomaticMessageTopicView.peacefulPraise,
  category: DiplomaticMessageCategoryView.praise,
  createdTurn: 1,
  expiresOnTurn: 4,
  response: DiplomaticMessageResponseView.conciliatory,
  awaitingResponse: false,
  respondedTurn: 2,
  relationScoreDelta: 4,
  relationScoreAfter: 6,
  promiseDueTurn: null,
  promiseBroken: false,
);
