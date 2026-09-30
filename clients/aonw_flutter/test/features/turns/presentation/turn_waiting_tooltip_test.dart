import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/application/turn_action_state.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'turn_action_button_fixture.dart';

void main() {
  testWidgets('submitted simultaneous turn waits for other players', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(turn: _turn(submitted: 2)));
    await tester.pumpAndSettle();
    expect(find.text('WAITING'), findsOneWidget);
    expect(_tooltip(tester), 'Waiting for other players\nReady: 2 of 3');
    expect(_tooltip(tester), isNot(contains('preview-player')));
  });

  testWidgets('all authoritative submissions show resolving turn', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(turn: _turn(submitted: 3)));
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Resolving turn\nReady: 3 of 3');
  });

  testWidgets('unknown submission requirement keeps generic waiting', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(turn: _turn(submitted: 0, required: 0)));
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Waiting for other players');
  });

  testWidgets('query loading describes work instead of turn resolution', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(turn: _turn(submitted: 3), loading: true));
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Loading turn actions\nReady: 3 of 3');
  });

  testWidgets('in flight command keeps submission tooltip', (tester) async {
    await tester.pumpWidget(
      _screen(
        turn: _turn(submitted: 3),
        action: const TurnActionState(inFlight: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Submitting turn\nReady: 3 of 3');
  });

  testWidgets('terminal outcome takes precedence over stale waiting work', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        turn: _turn(submitted: 3, condition: GameOutcomeConditionView.draw),
        loading: true,
        action: const TurnActionState(inFlight: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Draw');
  });

  testWidgets('sequential turn keeps its own finished status', (tester) async {
    await tester.pumpWidget(
      _screen(
        turn: _turn(submitted: 0, required: 1, ownSubmitted: false),
        mode: MatchTurnModeView.sequential,
      ),
    );
    await tester.pumpAndSettle();
    expect(_tooltip(tester), 'Turn finished');
  });
}

Widget _screen({
  required RecipientTurnView turn,
  bool loading = false,
  TurnActionState action = const TurnActionState(),
  MatchTurnModeView mode = MatchTurnModeView.simultaneous,
}) => turnActionButtonTestApp(
  onPrimary: () => fail('Waiting command cannot activate.'),
  onSelect: (_) => fail('Waiting command cannot select turn work.'),
  turn: turn,
  turnMode: mode,
  action: action,
  workLoading: loading,
);

RecipientTurnView _turn({
  required int submitted,
  int required = 3,
  bool ownSubmitted = true,
  GameOutcomeConditionView condition = GameOutcomeConditionView.ongoing,
}) => RecipientTurnView(
  number: 8,
  canEndTurn: false,
  ownState: RecipientTurnStateView.finished,
  ownSubmitted: ownSubmitted,
  requiredSubmissionCount: required,
  submittedCount: submitted,
  pendingAction: null,
  outcome: GameOutcomeView(
    condition: condition,
    winnerPlayerId: null,
    scoreByPlayerId: const {},
  ),
);

String _tooltip(WidgetTester tester) => tester
    .widget<Tooltip>(
      find.ancestor(
        of: find.byKey(const ValueKey('end-turn')),
        matching: find.byType(Tooltip),
      ),
    )
    .message!;
