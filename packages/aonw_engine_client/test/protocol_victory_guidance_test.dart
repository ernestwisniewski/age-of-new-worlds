import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('copies every authoritative goal and typed public threat exactly', () {
    for (final goal in AonwVictoryGoal.values) {
      final remaining =
          {
            AonwVictoryGoal.none,
            AonwVictoryGoal.conquest,
            AonwVictoryGoal.ready,
          }.contains(goal)
          ? 0
          : 17;
      final parsed = AonwVictoryGuidance.fromJson({
        'goal': goal.name,
        'remaining': remaining,
        'threat': null,
      });
      expect(parsed.goal, goal);
      expect(parsed.remaining, remaining);
    }
    final parsed = AonwVictoryGuidance.fromJson(_guidance);
    expect(parsed.threat!.playerId, 'rival');
    expect(parsed.threat!.remainingHoldTurns, 3);
    expect(parsed.threat!.missingControlHexes, 0);
  });
  test('requires explicit fields closed enums and consistent count shapes', () {
    for (final key in _guidance.keys) {
      expect(
        () => AonwVictoryGuidance.fromJson({..._guidance}..remove(key)),
        throwsFormatException,
      );
    }
    for (final bad in [
      {..._guidance, 'privateArtifacts': 6},
      {..._guidance, 'goal': 'predictWinner'},
      {..._guidance, 'remaining': -1},
      {..._guidance, 'goal': 'ready'},
      {..._guidance, 'goal': 'holdTerritory', 'remaining': 0},
    ]) {
      expect(() => AonwVictoryGuidance.fromJson(bad), throwsFormatException);
    }
    expect(
      () => AonwDominationThreat.fromJson({..._threat, 'level': 'approaching'}),
      throwsFormatException,
    );
    expect(
      () => AonwDominationThreat.fromJson({..._threat, 'level': 'unknown'}),
      throwsFormatException,
    );
    for (final key in _threat.keys) {
      expect(
        () => AonwDominationThreat.fromJson({..._threat}..remove(key)),
        throwsFormatException,
      );
    }
  });
}

const _threat = <String, Object?>{
  'playerId': 'rival',
  'level': 'holding',
  'missingControlHexes': 0,
  'remainingHoldTurns': 3,
};
const _guidance = <String, Object?>{
  'goal': 'expandTerritory',
  'remaining': 17,
  'threat': _threat,
};
