import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('history request matches the shared actor-free protocol fixture', () {
    final expected = jsonDecode(
      File(
        '../../tests/fixtures/client_protocol/diplomacy_history_request.json',
      ).readAsStringSync(),
    );
    expect(
      jsonDecode(
        AonwDiplomacyRequest.history(
          expectedRevision: 11,
          counterpartPlayerId: 'player-2',
        ).toJson(),
      ),
      expected,
    );
    final page =
        jsonDecode(
              AonwDiplomacyRequest.history(
                expectedRevision: 11,
                counterpartPlayerId: 'player-2',
                beforeOrdinal: 128,
              ).toJson(),
            )
            as Map<String, Object?>;
    expect(
      ((page['request']! as Map<String, Object?>)['query']!
          as Map<String, Object?>)['beforeOrdinal'],
      128,
    );
  });

  test(
    'history preserves authoritative current score and immutable chronology',
    () {
      final result =
          AonwClientResponse.parse(
                _document(),
              ).require<AonwQueryResponse>().result
              as AonwDiplomacyHistoryResult;
      expect(result.currentScore, 19);
      expect(result.points.last.scoreAfter, 5);
      expect(result.earlierCursor, 128);
      expect(result.counterpartPlayerId, 'player-2');
      expect(
        result.points.last.reason,
        AonwDiplomaticScoreChangeReason.goldGift,
      );
      expect(() => result.points.clear(), throwsUnsupportedError);
    },
  );

  test(
    'history rejects missing fields and private metadata at each boundary',
    () {
      for (final object
          in <Map<String, Object?> Function(Map<String, Object?>)>[
            (v) => v,
            (v) => (v['points'] as List<Object?>).first as Map<String, Object?>,
          ]) {
        for (final key in object(_value()).keys) {
          final value = _value();
          object(value).remove(key);
          expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
        }
        final value = _value();
        object(value)['sourceId'] = 'hidden';
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
    },
  );

  test('history validates chronology, score bounds, page size and cursor', () {
    for (final mutate in <void Function(Map<String, Object?>)>[
      (v) => v['currentScore'] = 101,
      (v) => v['currentTurn'] = 0,
      (v) => v['counterpartPlayerId'] = '',
      (v) => v['earlierCursor'] = 0,
      (v) => v['earlierCursor'] = -1,
      (v) => _points(v)[0]['turn'] = 8,
      (v) => _points(v)[1]['turn'] = 1,
      (v) => _points(v)[0]['scoreAfter'] = -101,
      (v) => _points(v)[0]['reason'] = 'hiddenReason',
      (v) =>
          v['points'] = List.filled(129, (v['points'] as List<Object?>).first),
      (v) => v['points'] = <Object?>[],
    ]) {
      final value = _value();
      mutate(value);
      expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
    }
    final empty = _value()
      ..['currentTurn'] = 0
      ..['earlierCursor'] = null
      ..['points'] = <Object?>[];
    expect(
      (AonwQueryResult.fromJson(empty) as AonwDiplomacyHistoryResult).points,
      isEmpty,
    );
  });
}

String _document() => File(
  '../../tests/fixtures/client_protocol/diplomacy_history_response.json',
).readAsStringSync();
Map<String, Object?> _value() {
  final document = jsonDecode(_document()) as Map<String, Object?>;
  final outcome = document['outcome']! as Map<String, Object?>;
  final response = outcome['response']! as Map<String, Object?>;
  return response['result']! as Map<String, Object?>;
}

List<Map<String, Object?>> _points(Map<String, Object?> value) =>
    (value['points']! as List<Object?>).cast<Map<String, Object?>>();
