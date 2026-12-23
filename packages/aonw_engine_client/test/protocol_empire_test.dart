import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test('shared response envelope uses the current client protocol', () {
    expect(
      AonwClientResponse.parse(_document()).require<AonwQueryResponse>().result,
      isA<AonwEmpireOverviewResult>(),
    );
  });
  test('empire request carries revision without an actor override', () {
    final request =
        jsonDecode(AonwEmpireRequest.overview(expectedRevision: 8).toJson())
            as Map<String, Object?>;
    expect(request['request'], {
      'type': 'query',
      'query': {'type': 'empireOverview', 'expectedRevision': 8},
    });
  });

  test('empire response preserves supplied totals and immutable rows', () {
    final result =
        AonwQueryResult.fromJson(_value()) as AonwEmpireOverviewResult;
    expect(result.statistics.population, 4);
    expect(result.movementUnitsPerPoint, 2);
    expect(result.units.single.work, AonwUnitWorkState.ordered);
    expect(result.cities.single.gold, 37);
    expect(result.cities.single.food, 5);
    expect(result.cities.single.producing, isTrue);
    expect(() => result.units.clear(), throwsUnsupportedError);
    expect(() => result.cities.clear(), throwsUnsupportedError);
  });

  test('rejects missing or additional properties at every object boundary', () {
    for (final object in <Map<String, Object?> Function(Map<String, Object?>)>[
      (v) => v,
      (v) => v['stamp'] as Map<String, Object?>,
      (v) => v['statistics'] as Map<String, Object?>,
      (v) => (v['units'] as List<Object?>).single as Map<String, Object?>,
      (v) => (v['cities'] as List<Object?>).single as Map<String, Object?>,
    ]) {
      for (final key in object(_value()).keys) {
        final value = _value();
        object(value).remove(key);
        expect(
          () => AonwQueryResult.fromJson(value),
          throwsFormatException,
          reason: '$key',
        );
      }
      final value = _value();
      object(value)['privateForeignValue'] = 1;
      expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
    }
  });

  test(
    'rejects inconsistent census, negative counts and unknown work states',
    () {
      for (final mutate in <void Function(Map<String, Object?>)>[
        (v) => v['movementUnitsPerPoint'] = 0,
        (v) => (v['statistics'] as Map<String, Object?>)['units'] = 2,
        (v) => (v['statistics'] as Map<String, Object?>)['cities'] = -1,
        (v) => (v['statistics'] as Map<String, Object?>)['readyUnits'] = 1,
        (v) =>
            ((v['units'] as List<Object?>).single
                    as Map<String, Object?>)['work'] =
                'sleeping',
        (v) =>
            ((v['cities'] as List<Object?>).single
                    as Map<String, Object?>)['gold'] =
                0.5,
        (v) {
          (v['units'] as List<Object?>).add(
            (v['units'] as List<Object?>).single,
          );
          (v['statistics'] as Map<String, Object?>)['units'] = 2;
          (v['statistics'] as Map<String, Object?>)['orderedUnits'] = 2;
        },
      ]) {
        final value = _value();
        mutate(value);
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
    },
  );
}

Map<String, Object?> _value() {
  final document = jsonDecode(_document()) as Map<String, Object?>;
  final outcome = document['outcome']! as Map<String, Object?>;
  final response = outcome['response']! as Map<String, Object?>;
  return response['result']! as Map<String, Object?>;
}

String _document() => File(
  '../../tests/fixtures/client_protocol/empire_overview_response.json',
).readAsStringSync();
