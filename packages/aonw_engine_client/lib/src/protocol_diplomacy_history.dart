part of 'protocol_query.dart';

final class AonwDiplomacyHistoryResult extends AonwQueryResult {
  AonwDiplomacyHistoryResult({
    required this.stamp,
    required this.counterpartPlayerId,
    required this.currentTurn,
    required this.currentScore,
    required this.earlierCursor,
    required List<AonwDiplomacyHistoryPoint> points,
  }) : points = List.unmodifiable(points);

  factory AonwDiplomacyHistoryResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'counterpartPlayerId',
      'currentTurn',
      'currentScore',
      'earlierCursor',
      'points',
    }, 'diplomacy history');
    final counterpart = readString(
      value['counterpartPlayerId'],
      'history counterpart',
    );
    final currentTurn = readUnsigned(
      value['currentTurn'],
      'history current turn',
    );
    final currentScore = _historyScore(value['currentScore']);
    final cursor = value['earlierCursor'] == null
        ? null
        : readUnsigned(value['earlierCursor'], 'history cursor');
    final points = readList(
      value['points'],
      'history points',
      (source, _) => AonwDiplomacyHistoryPoint.fromJson(source),
    );
    if (counterpart.isEmpty ||
        cursor == 0 ||
        points.length > 128 ||
        cursor != null && points.isEmpty) {
      throw const FormatException('Invalid diplomacy history page.');
    }
    var turn = 0;
    for (final point in points) {
      if (point.turn < turn || point.turn > currentTurn) {
        throw const FormatException('Diplomacy history is not chronological.');
      }
      turn = point.turn;
    }
    return AonwDiplomacyHistoryResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      counterpartPlayerId: counterpart,
      currentTurn: currentTurn,
      currentScore: currentScore,
      earlierCursor: cursor,
      points: points,
    );
  }

  final AonwSessionStamp stamp;
  final String counterpartPlayerId;
  final int currentTurn;
  final int currentScore;
  final int? earlierCursor;
  final List<AonwDiplomacyHistoryPoint> points;
}
