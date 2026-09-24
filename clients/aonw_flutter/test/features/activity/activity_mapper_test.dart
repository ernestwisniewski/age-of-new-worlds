import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/activity/infrastructure/activity_view_mapper.dart';
import 'package:aonw_flutter/features/activity/read_model/activity_history_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene();
  final player = PlayerMapView.preview(
    turn: 1,
    units: const [],
    pendingAction: null,
    actorPlayerId: 'preview-player',
    stamp: testSessionStamp(revision: 10),
  );
  ActivityHistoryView map(
    Map<String, Object?> value, {
    int? cursor,
    ActivityCategoryView? category,
  }) => const ActivityViewMapper().history(
    AonwActivityHistoryResult.fromJson(value),
    map: scene.map,
    player: player,
    expectedRevision: 10,
    beforeSequence: cursor,
    category: category,
  );

  test(
    'removed historical subjects retain their original names and positions',
    () {
      final result = map(_page());
      expect(player.units, isEmpty);
      expect(result.entries.single.subjects.single.name, 'Recorded name');
      expect(result.entries.single.subjects.single.coordinate, (
        col: 1,
        row: 0,
      ));
      expect(result.entries.single.category, ActivityCategoryView.combat);
      expect(
        () => result.entries.single.subjects.clear(),
        throwsUnsupportedError,
      );
      expect(() => result.entries.clear(), throwsUnsupportedError);
    },
  );

  test(
    'rejects every stale identity, foreign recipient, future turn and map bounds',
    () {
      for (final mutate in <void Function(Map<String, Object?>)>[
        (v) => (v['stamp'] as Map)['revision'] = 9,
        (v) => (v['stamp'] as Map)['stateDigest'] = 'd' * 64,
        (v) => (v['stamp'] as Map)['mapHash'] = 'd' * 64,
        (v) => (v['stamp'] as Map)['rulesetHash'] = 'd' * 64,
        (v) => v['recipientPlayerId'] = 'other',
        (v) => v['currentTurn'] = 2,
        (v) =>
            ((v['entries'] as List).single['subjects']['units'] as List)
                    .single['coordinate']['col'] =
                3,
      ]) {
        final value = _page();
        mutate(value);
        expect(() => map(value), throwsFormatException);
      }
      expect(() => map(_page(), cursor: 3), throwsFormatException);
      expect(
        () => map(_page(), category: ActivityCategoryView.city),
        throwsFormatException,
      );
    },
  );

  test(
    'copies all timeline series from the engine independently of loaded pages',
    () {
      final result = const ActivityViewMapper().timeline(
        AonwActivityTimelineResult.fromJson({
          'type': 'activityTimeline',
          ..._metadata(),
          'points': [
            {
              'turn': 1,
              'combat': 10,
              'city': 7,
              'diplomacy': 9,
              'technology': 6,
              'other': 11,
            },
          ],
        }),
        map: scene.map,
        player: player,
        expectedRevision: 10,
      );
      expect(result.points.single.counts.values, [10, 7, 9, 6, 11]);
      expect(() => result.points.single.counts.clear(), throwsUnsupportedError);
    },
  );
}

Map<String, Object?> _metadata() => {
  'stamp': {
    'revision': 10,
    'stateDigest': 'b' * 64,
    'mapHash': 'a' * 64,
    'rulesetHash': 'c' * 64,
  },
  'recipientPlayerId': 'preview-player',
  'currentTurn': 1,
  'startedAtRevision': 0,
  'truncated': false,
};
Map<String, Object?> _page() => {
  'type': 'activityHistory',
  ..._metadata(),
  'category': null,
  'nextBeforeSequence': null,
  'entries': [
    {
      'sequence': 3,
      'revision': 5,
      'turn': 1,
      'category': 'combat',
      'subjects': {
        'cities': <Object?>[],
        'units': [
          {
            'id': 'removed',
            'ownerPlayerId': 'enemy',
            'kind': 'warrior',
            'name': 'Recorded name',
            'coordinate': {'col': 1, 'row': 0},
          },
        ],
      },
      'event': {
        'type': 'unitKilled',
        'attackerUnitId': 'attacker',
        'target': {'type': 'unit', 'unitId': 'removed'},
        'subjectUnitId': 'removed',
      },
    },
  ],
};
