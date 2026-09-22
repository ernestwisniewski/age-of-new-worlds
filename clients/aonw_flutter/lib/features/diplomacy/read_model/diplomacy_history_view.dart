import '../../map/read_model/player_map_view.dart';

final class DiplomacyHistoryView {
  DiplomacyHistoryView({
    required this.stamp,
    required this.counterpartPlayerId,
    required this.currentTurn,
    required this.currentScore,
    required this.earlierCursor,
    required List<DiplomacyHistoryPointView> points,
  }) : points = List.unmodifiable(points);
  final SessionStampView stamp;
  final String counterpartPlayerId;
  final int currentTurn;
  final int currentScore;
  final int? earlierCursor;
  final List<DiplomacyHistoryPointView> points;
}

final class DiplomacyHistoryPointView {
  const DiplomacyHistoryPointView({
    required this.turn,
    required this.delta,
    required this.scoreAfter,
    required this.reason,
  });
  final int turn;
  final int delta;
  final int scoreAfter;
  final DiplomaticScoreChangeReasonView reason;
}

enum DiplomaticScoreChangeReasonView {
  manual,
  unitAttack,
  cityAttack,
  declarationOfWar,
  warmongerPenalty,
  proposalAccepted,
  proposalRejected,
  messageResponse,
  commonEnemyCooperation,
  goldGift,
  promiseBroken,
}
