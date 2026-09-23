import 'package:aonw_engine_client/src/protocol_json.dart';

enum AonwVictoryGoal {
  none,
  conquest,
  expandTerritory,
  holdTerritory,
  collectArtifacts,
  holdArtifacts,
  awaitScore,
  ready,
}

enum AonwDominationThreatLevel { approaching, holding, imminent }

final class AonwVictoryGuidance {
  const AonwVictoryGuidance({
    required this.goal,
    required this.remaining,
    required this.threat,
  });
  static const empty = AonwVictoryGuidance(
    goal: AonwVictoryGoal.none,
    remaining: 0,
    threat: null,
  );
  factory AonwVictoryGuidance.fromJson(Object? source) {
    final value = readObject(source, 'victory guidance');
    requireKeys(value, const {
      'goal',
      'remaining',
      'threat',
    }, 'victory guidance');
    final goal = _enumValue(value['goal'], AonwVictoryGoal.values);
    final remaining = readUnsigned(
      value['remaining'],
      'victory goal remaining',
    );
    final countValid = switch (goal) {
      AonwVictoryGoal.none ||
      AonwVictoryGoal.conquest ||
      AonwVictoryGoal.ready => remaining == 0,
      AonwVictoryGoal.awaitScore => true,
      _ => remaining > 0,
    };
    if (!countValid)
      throw const FormatException('Inconsistent victory goal count.');
    return AonwVictoryGuidance(
      goal: goal,
      remaining: remaining,
      threat: value['threat'] == null
          ? null
          : AonwDominationThreat.fromJson(value['threat']),
    );
  }
  final AonwVictoryGoal goal;
  final int remaining;
  final AonwDominationThreat? threat;
}

final class AonwDominationThreat {
  const AonwDominationThreat({
    required this.playerId,
    required this.level,
    required this.missingControlHexes,
    required this.remainingHoldTurns,
  });
  factory AonwDominationThreat.fromJson(Object? source) {
    final value = readObject(source, 'domination threat');
    requireKeys(value, const {
      'playerId',
      'level',
      'missingControlHexes',
      'remainingHoldTurns',
    }, 'domination threat');
    final level = _enumValue(value['level'], AonwDominationThreatLevel.values);
    final missing = readUnsigned(
      value['missingControlHexes'],
      'threat missing hexes',
    );
    if ((level == AonwDominationThreatLevel.approaching) != (missing > 0)) {
      throw const FormatException('Inconsistent domination threat count.');
    }
    return AonwDominationThreat(
      playerId: readString(value['playerId'], 'threat player'),
      level: level,
      missingControlHexes: missing,
      remainingHoldTurns: readUnsigned(
        value['remainingHoldTurns'],
        'threat remaining turns',
      ),
    );
  }
  final String playerId;
  final AonwDominationThreatLevel level;
  final int missingControlHexes;
  final int remainingHoldTurns;
}

T _enumValue<T extends Enum>(Object? source, List<T> values) {
  final name = readString(source, 'victory guidance value');
  return values.firstWhere(
    (value) => value.name == name,
    orElse: () =>
        throw const FormatException('Unknown victory guidance value.'),
  );
}
