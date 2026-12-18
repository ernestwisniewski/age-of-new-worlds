import '../../map/read_model/pending_action_view.dart';

enum RecipientTurnStateView { active, finished }

enum GameOutcomeConditionView {
  ongoing,
  conquest,
  domination,
  cultural,
  score,
  resignation,
  draw,
}

final class GameOutcomeView {
  GameOutcomeView({
    required this.condition,
    required this.winnerPlayerId,
    required Map<String, int> scoreByPlayerId,
  }) : scoreByPlayerId = Map.unmodifiable(scoreByPlayerId);

  final GameOutcomeConditionView condition;
  final String? winnerPlayerId;
  final Map<String, int> scoreByPlayerId;

  bool get isTerminal => condition != GameOutcomeConditionView.ongoing;
}

final class RecipientTurnView {
  const RecipientTurnView({
    required bool canEndTurn,
    required this.number,
    required this.ownState,
    required this.ownSubmitted,
    required this.requiredSubmissionCount,
    required this.submittedCount,
    required this.pendingAction,
    required this.outcome,
  }) : _endTurnEligible = canEndTurn;

  final int number;
  final RecipientTurnStateView? ownState;
  final bool ownSubmitted;
  final int requiredSubmissionCount;
  final int submittedCount;
  final PendingActionView? pendingAction;
  final GameOutcomeView outcome;

  final bool _endTurnEligible;

  /// Keep an unfinished selection open. An undoable skip needs no decision.
  bool get canEndTurn =>
      _endTurnEligible &&
      (pendingAction == null || pendingAction is PendingUnitTurnSkipView);
}
