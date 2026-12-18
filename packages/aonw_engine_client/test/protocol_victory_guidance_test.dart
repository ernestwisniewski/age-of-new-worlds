import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('preserves exact domination facts including fractional thresholds', () {
    final entry = AonwDominationVictoryProgress.fromJson(_entry);
    expect(entry.controlledPassableHexes, 60);
    expect(entry.missingControlHexes, 1);
    expect(entry.targetProgressPercent, 99);
    for (final (controlled, total, missing, percent) in [
      (0, 0, 0, 0),
      (0, 100, 60, 0),
      (61, 100, 0, 100),
    ]) {
      final progress = AonwDominationVictoryProgress.fromJson({
        ..._entry,
        'controlledPassableHexes': controlled,
        'totalPassableHexes': total,
        'missingControlHexes': missing,
        'targetProgressPercent': percent,
      });
      expect(progress.missingControlHexes, missing);
      expect(progress.targetProgressPercent, percent);
    }
  });

  test('rejects partial, inconsistent and private domination fields', () {
    for (final key in _entry.keys) {
      expect(
        () => AonwDominationVictoryProgress.fromJson({..._entry}..remove(key)),
        throwsFormatException,
      );
    }
    for (final bad in [
      {..._entry, 'privateArtifacts': 6},
      {..._entry, 'targetProgressPercent': 90.5},
      {..._entry, 'targetProgressPercent': -1},
      {..._entry, 'targetProgressPercent': 101},
      {..._entry, 'targetProgressPercent': 100},
      {..._entry, 'controlledPassableHexes': 0},
      {..._entry, 'controlledPassableHexes': 101},
      {..._entry, 'missingControlHexes': 0},
      {..._entry, 'missingControlHexes': 41},
      {..._entry, 'missingControlHexes': -1},
    ]) {
      expect(
        () => AonwDominationVictoryProgress.fromJson(bad),
        throwsFormatException,
      );
    }
  });
}

const _entry = <String, Object?>{
  'playerId': 'rival',
  'controlledPassableHexes': 60,
  'totalPassableHexes': 100,
  'holdTurns': 0,
  'missingControlHexes': 1,
  'targetProgressPercent': 99,
};
