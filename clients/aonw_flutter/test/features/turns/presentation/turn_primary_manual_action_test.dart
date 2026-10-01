import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'turn_action_button_fixture.dart';

void main() {
  testWidgets('local choice changes the empty command without inventing work', (
    tester,
  ) async {
    var calls = 0;
    final local = ValueNotifier(true);
    addTearDown(local.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: local,
        builder: (_, active, _) => turnActionButtonTestApp(
          onPrimary: () => calls++,
          onSelect: (_) =>
              fail('Local choices do not add engine menu entries.'),
          targets: const [],
          hasPrimaryManualDecision: active,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ACTION'), findsOneWidget);
    expect(find.byTooltip('Action required'), findsOneWidget);
    expect(find.byKey(const ValueKey('turn-action-menu')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('end-turn')));
    await tester.pumpAndSettle();
    expect(calls, 1);

    local.value = false;
    await tester.pumpAndSettle();
    expect(find.text('END TURN'), findsOneWidget);
    expect(find.text('ACTION'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final reason in ['loading', 'inFlight', 'submitted']) {
    testWidgets('$reason waiting takes priority over a local choice', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        turnActionButtonTestApp(
          onPrimary: () => calls++,
          onSelect: (_) => calls++,
          targets: const [],
          hasPrimaryManualDecision: true,
          primaryManualDecisionTooltip: 'Choose the destination city.',
          workLoading: reason == 'loading',
          action: TurnActionState(inFlight: reason == 'inFlight'),
          turn: _turn(submitted: reason == 'submitted'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('WAITING'), findsOneWidget);
      expect(find.text('ACTION'), findsNothing);
      expect(find.byTooltip('Choose the destination city.'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('end-turn')));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(tester.takeException(), isNull);
    });
  }
}

RecipientTurnView _turn({required bool submitted}) => RecipientTurnView(
  canEndTurn: true,
  number: 8,
  ownState: RecipientTurnStateView.active,
  ownSubmitted: submitted,
  requiredSubmissionCount: 1,
  submittedCount: submitted ? 1 : 0,
  pendingAction: null,
  outcome: GameOutcomeView(
    condition: GameOutcomeConditionView.ongoing,
    winnerPlayerId: null,
    scoreByPlayerId: const {},
  ),
);
