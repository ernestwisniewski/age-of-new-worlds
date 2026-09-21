import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  Map<String, Object?> progress(String status, String? controller, int turns) =>
      {
        'objectiveId': 'ruins',
        'status': status,
        'controllerPlayerId': controller,
        'holdTurns': turns,
      };

  test('decodes every authoritative objective state including a new hold', () {
    for (final status in ['unknown', 'neutral', 'contested']) {
      final value = AonwMapObjectiveProgress.fromJson(
        progress(status, null, 0),
      );
      expect(value.status.name, status);
      expect(value.controllerPlayerId, isNull);
    }
    final value = AonwMapObjectiveProgress.fromJson(
      progress('holding', 'p1', 0),
    );
    expect(value.controllerPlayerId, 'p1');
    expect(value.holdTurns, 0);
    expect(
      AonwMapObjectiveProgress.fromJson(
        progress('completed', 'p1', 5),
      ).holdTurns,
      5,
    );
  });

  test('rejects absent, unknown and contradictory objective states', () {
    for (final value in [
      progress('unknown', 'p1', 0),
      progress('neutral', null, 2),
      progress('contested', 'p1', 3),
      progress('holding', null, 0),
      progress('completed', 'p1', 0),
      progress('future', null, 0),
      progress('holding', 'p1', -1),
      progress('unknown', null, 0)..remove('status'),
      progress('unknown', null, 0)..['contested'] = false,
    ]) {
      expect(
        () => AonwMapObjectiveProgress.fromJson(value),
        throwsFormatException,
      );
    }
  });
}
