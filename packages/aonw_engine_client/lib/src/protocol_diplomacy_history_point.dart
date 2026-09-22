part of 'protocol_query.dart';

enum AonwDiplomaticScoreChangeReason {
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
  promiseBroken;

  factory AonwDiplomaticScoreChangeReason.fromJson(Object? source) {
    final name = readString(source, 'diplomatic score reason');
    return values.firstWhere(
      (entry) => entry.name == name,
      orElse: () =>
          throw FormatException('Unknown diplomatic score reason $name.'),
    );
  }
}

final class AonwDiplomacyHistoryPoint {
  const AonwDiplomacyHistoryPoint({
    required this.turn,
    required this.delta,
    required this.scoreAfter,
    required this.reason,
  });

  factory AonwDiplomacyHistoryPoint.fromJson(Object? source) {
    final value = readObject(source, 'diplomacy history point');
    requireKeys(value, const {
      'turn',
      'delta',
      'scoreAfter',
      'reason',
    }, 'diplomacy history point');
    return AonwDiplomacyHistoryPoint(
      turn: readUnsigned(value['turn'], 'history turn'),
      delta: readInt(value['delta'], 'history score delta'),
      scoreAfter: _historyScore(value['scoreAfter']),
      reason: AonwDiplomaticScoreChangeReason.fromJson(value['reason']),
    );
  }

  final int turn;
  final int delta;
  final int scoreAfter;
  final AonwDiplomaticScoreChangeReason reason;
}

int _historyScore(Object? value) {
  final score = readInt(value, 'history score');
  if (score < -100 || score > 100) {
    throw const FormatException('Diplomatic score is outside its bounds.');
  }
  return score;
}
