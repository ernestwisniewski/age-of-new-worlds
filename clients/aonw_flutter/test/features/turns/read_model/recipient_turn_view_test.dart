import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('end turn availability is supplied by the engine', () {
    expect(_turn(canEndTurn: false).canEndTurn, isFalse);
    expect(_turn(canEndTurn: true).canEndTurn, isTrue);
    expect(
      _turn(
        canEndTurn: true,
        pendingAction: const PendingUnitTurnSkipView(
          unitId: 'unit',
          restoreMovementUnits: 12,
        ),
      ).canEndTurn,
      isTrue,
    );
  });
}

RecipientTurnView _turn({
  required bool canEndTurn,
  RecipientTurnStateView? ownState = RecipientTurnStateView.active,
  bool ownSubmitted = false,
  PendingActionView? pendingAction,
  GameOutcomeConditionView outcome = GameOutcomeConditionView.ongoing,
}) => RecipientTurnView(
  canEndTurn: canEndTurn,
  number: 1,
  ownState: ownState,
  ownSubmitted: ownSubmitted,
  requiredSubmissionCount: 1,
  submittedCount: ownSubmitted ? 1 : 0,
  pendingAction: pendingAction,
  outcome: GameOutcomeView(
    condition: outcome,
    winnerPlayerId: null,
    scoreByPlayerId: const {},
  ),
);
