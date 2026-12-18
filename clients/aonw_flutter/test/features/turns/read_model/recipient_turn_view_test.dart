import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/turns/read_model/recipient_turn_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('end turn requires lifecycle eligibility even after a skip', () {
    expect(_turn(canEndTurn: false).canEndTurn, isFalse);
    expect(_turn(canEndTurn: true).canEndTurn, isTrue);
    const skipped = PendingUnitTurnSkipView(
      unitId: 'unit',
      restoreMovementUnits: 12,
    );
    for (final eligible in [false, true]) {
      expect(
        _turn(canEndTurn: eligible, pendingAction: skipped).canEndTurn,
        eligible,
      );
    }
  });

  test(
    'unfinished selections take precedence over ending an eligible turn',
    () {
      for (final pending in const [
        PendingResearchSelectionView(),
        PendingCityWorkedHexSelectionView(cityId: 'city'),
        PendingCityExpansionSelectionView(cityId: 'city'),
        PendingWorkerActionSelectionView(unitId: 'worker', improvement: null),
        PendingMerchantTradeRouteSelectionView(unitId: 'merchant'),
        PendingMerchantMoveToCitySelectionView(unitId: 'merchant'),
        PendingAttackTargetingView(unitId: 'warrior', defender: null),
        PendingCommanderMergeSelectionView(unitId: 'commander'),
      ]) {
        expect(
          _turn(canEndTurn: true, pendingAction: pending).canEndTurn,
          isFalse,
          reason: pending.runtimeType.toString(),
        );
      }
    },
  );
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
