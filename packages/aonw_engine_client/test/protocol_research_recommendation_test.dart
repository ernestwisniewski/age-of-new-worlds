import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'recommendation rejects missing unknown and invalid nullable details',
    () {
      final source = _entry();
      expect(
        AonwResearchRecommendation.fromJson(source).turnsRemaining,
        isNull,
      );
      for (final key in source.keys) {
        final missing = {...source}..remove(key);
        expect(
          () => AonwResearchRecommendation.fromJson(missing),
          throwsFormatException,
        );
      }
      for (final patch in [
        {'extra': true},
        {'score': '10'},
        {'catalogColumn': -1},
        {'catalogRow': 256},
        {'catalogColumn': 1.5},
        {'catalogRow': '2'},
        {'technologyId': 'future'},
        {'turnsRemaining': -1},
        {'turnsRemaining': 0},
        {'turnsRemaining': 0x100000000},
        {
          'reasons': ['boost', 'boost'],
        },
        {
          'reasons': ['unknown'],
        },
        {'reasons': List.filled(6, 'boost')},
      ]) {
        expect(
          () => AonwResearchRecommendation.fromJson({...source, ...patch}),
          throwsFormatException,
        );
      }
    },
  );
  test('scores can arrive unsorted for every available technology', () {
    final entries = [
      for (final id in AonwTechnologyId.values)
        {
          ..._entry(),
          'technologyId': id.name,
          'score': id.index,
          'catalogColumn': 2,
          'catalogRow': id.index,
        },
    ];
    final result = AonwResearchOptionsResult.fromJson({
      ..._query(),
      'recommendations': entries,
    });
    expect(
      result.recommendations.map((value) => value.technology),
      AonwTechnologyId.values,
    );
    expect(result.recommendations.last.catalogColumn, 2);
    expect(result.recommendations.last.catalogRow, entries.length - 1);
  });

  test('research result requires bounded distinct recommendations', () {
    final source = _query();
    for (final entries in [
      null,
      List.filled(AonwTechnologyId.values.length + 1, _entry()),
      [_entry(), _entry()],
    ]) {
      expect(
        () => AonwResearchOptionsResult.fromJson({
          ...source,
          'recommendations': entries,
        }),
        throwsFormatException,
      );
    }
    expect(
      () => AonwResearchOptionsResult.fromJson({
        ...source,
        'options': List.filled(AonwTechnologyId.values.length + 1, null),
      }),
      throwsFormatException,
    );
    source.remove('recommendations');
    expect(
      () => AonwResearchOptionsResult.fromJson(source),
      throwsFormatException,
    );
  });
}

Map<String, Object?> _entry() => {
  'technologyId': 'agriculture',
  'catalogColumn': 0,
  'catalogRow': 0,
  'score': 10,
  'turnsRemaining': null,
  'reasons': ['workerYields'],
};
Map<String, Object?> _query() => {
  'type': 'researchOptions',
  'stamp': {
    'revision': 0,
    'stateDigest': 'd',
    'mapHash': 'm',
    'rulesetHash': 'r',
  },
  'playerId': 'player',
  'activeTechnologyId': null,
  'scienceOverflow': 0,
  'scienceYield': {
    'total': 0,
    'byCityId': <String, int>{},
    'sources': <Object?>[],
  },
  'options': <Object?>[],
  'recommendations': [_entry()],
};
