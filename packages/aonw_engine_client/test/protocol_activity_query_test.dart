import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('activity shares exact request and response fixtures with Rust', () {
    for (final entry in {
      'activity_history': AonwActivityRequest.history(expectedRevision: 11),
      'activity_timeline': AonwActivityRequest.timeline(expectedRevision: 11),
    }.entries) {
      final path = '../../tests/fixtures/client_protocol/${entry.key}';
      expect(
        jsonDecode(entry.value.toJson()),
        jsonDecode(File('${path}_request.json').readAsStringSync()),
      );
      final result = AonwClientResponse.parse(
        File('${path}_response.json').readAsStringSync(),
      ).require<AonwQueryResponse>().result;
      if (result is AonwActivityHistoryResult) {
        expect(result.entries.single.event, isA<AonwPlayerResignedEvent>());
        expect(result.recipientPlayerId, 'player-1');
      } else {
        expect((result as AonwActivityTimelineResult).points.single.other, 1);
      }
    }
  });
  test(
    'requests use engine-owned cursors and categories without recipient input',
    () {
      expect(AonwActivityRequest.history(expectedRevision: 100).request, {
        'type': 'query',
        'query': {
          'type': 'activityHistory',
          'expectedRevision': 100,
          'beforeSequence': null,
          'category': null,
        },
      });
      expect(
        AonwActivityRequest.history(
          expectedRevision: 100,
          beforeSequence: 70,
          category: AonwActivityCategory.combat,
        ).request['query'],
        {
          'type': 'activityHistory',
          'expectedRevision': 100,
          'beforeSequence': 70,
          'category': 'combat',
        },
      );
      expect(
        AonwActivityRequest.timeline(expectedRevision: 100).request['query'],
        {'type': 'activityTimeline', 'expectedRevision': 100},
      );
    },
  );

  test(
    'preserves bounded descending pages, selected filter and recording boundary',
    () {
      final page =
          AonwQueryResult.fromJson(_page()) as AonwActivityHistoryResult;
      expect(page.entries.map((e) => e.sequence), [70, 69]);
      expect(page.entries.first.event, isA<AonwPlayerResignedEvent>());
      expect(page.recipientPlayerId, 'recipient');
      expect(page.startedAtRevision, 5);
      expect(page.truncated, isTrue);
      expect(() => page.entries.clear(), throwsUnsupportedError);
      final full = _page()
        ..['entries'] = List.generate(64, (i) => _entry(70 - i));
      full['nextBeforeSequence'] = 7;
      expect(
        (AonwQueryResult.fromJson(full) as AonwActivityHistoryResult)
            .nextBeforeSequence,
        7,
      );
    },
  );

  test(
    'rejects malformed pages, future facts, wrong filters and invalid cursors',
    () {
      final invalid = [
        {..._page(), 'recipientPlayerId': ''},
        {..._page(), 'startedAtRevision': 101},
        {..._page(), 'nextBeforeSequence': 0},
        {..._page(), 'nextBeforeSequence': 69},
        {..._page(), 'category': 'city'},
        {
          ..._page(),
          'entries': [_entry(70), _entry(70)],
        },
        {
          ..._page(),
          'entries': [_entry(69), _entry(70)],
        },
        {
          ..._page(),
          'entries': [
            {..._entry(70), 'revision': 5},
          ],
        },
        {
          ..._page(),
          'entries': [
            {..._entry(70), 'revision': 101},
          ],
        },
        {
          ..._page(),
          'entries': [
            {..._entry(70), 'turn': 9},
          ],
        },
        {..._page(), 'entries': List.generate(65, (i) => _entry(70 - i))},
        {..._page(), 'extra': 'unknown'},
        _page()..remove('category'),
        _page()..remove('nextBeforeSequence'),
      ];
      for (final value in invalid) {
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
    },
  );

  test(
    'timeline retains engine counts and rejects over-capacity or unordered turns',
    () {
      final result =
          AonwQueryResult.fromJson(_timeline()) as AonwActivityTimelineResult;
      expect(result.points.single.other, 2);
      expect(result.points.single.turn, 8);
      expect(() => result.points.clear(), throwsUnsupportedError);
      for (final points in [
        [_point(), _point()],
        [
          {..._point(), 'turn': 9},
        ],
        [
          {..._point(), 'other': 0},
        ],
        [
          {..._point(), 'combat': -1},
        ],
        [
          {..._point(), 'other': 2049},
        ],
        [
          {..._point(), 'turn': 7, 'other': 2048},
          _point(),
        ],
        [
          {..._point(), 'secretCount': 2},
        ],
      ]) {
        expect(
          () => AonwQueryResult.fromJson({..._timeline(), 'points': points}),
          throwsFormatException,
        );
      }
      expect(
        (AonwQueryResult.fromJson({..._timeline(), 'points': <Object?>[]})
                as AonwActivityTimelineResult)
            .points,
        isEmpty,
      );
    },
  );
}

Map<String, Object?> _metadata() => {
  'stamp': {
    'revision': 100,
    'stateDigest': 'digest',
    'mapHash': 'map',
    'rulesetHash': 'rules',
  },
  'recipientPlayerId': 'recipient',
  'currentTurn': 8,
  'startedAtRevision': 5,
  'truncated': true,
};
Map<String, Object?> _page() => {
  'type': 'activityHistory',
  ..._metadata(),
  'category': 'other',
  'nextBeforeSequence': null,
  'entries': [_entry(70), _entry(69)],
};
Map<String, Object?> _entry(int sequence) => {
  'sequence': sequence,
  'revision': 90,
  'turn': 8,
  'category': 'other',
  'subjects': {'units': <Object?>[], 'cities': <Object?>[]},
  'event': {'type': 'playerResigned', 'turn': 8, 'playerId': 'recipient'},
};
Map<String, Object?> _timeline() => {
  'type': 'activityTimeline',
  ..._metadata(),
  'points': [_point()],
};
Map<String, Object?> _point() => {
  'turn': 8,
  'combat': 0,
  'city': 0,
  'diplomacy': 0,
  'technology': 0,
  'other': 2,
};
