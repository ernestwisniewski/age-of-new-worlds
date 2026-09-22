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
        jsonDecode(
              AonwClientRequest.empireOverview(expectedRevision: 8).toJson(),
            )
            as Map;
    expect(request['request'], {
      'type': 'query',
      'query': {'type': 'empireOverview', 'expectedRevision': 8},
    });
  });

  test('empire response preserves supplied totals and immutable rows', () {
    final result =
        AonwQueryResult.fromJson(_value()) as AonwEmpireOverviewResult;
    expect(result.statistics.population, 4);
    expect(result.units.single.work, AonwUnitWorkState.ordered);
    expect(result.cities.single.gold, 37);
    expect(result.cities.single.food, 5);
    expect(result.cities.single.producing, isTrue);
    expect(() => result.units.clear(), throwsUnsupportedError);
    expect(() => result.cities.clear(), throwsUnsupportedError);
  });

  test('rejects missing or additional properties at every object boundary', () {
    for (final object in <Map Function(Map)>[
      (v) => v,
      (v) => v['stamp'] as Map,
      (v) => v['statistics'] as Map,
      (v) => (v['units'] as List).single as Map,
      (v) => (v['cities'] as List).single as Map,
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
        (v) => (v['statistics'] as Map)['units'] = 2,
        (v) => (v['statistics'] as Map)['cities'] = -1,
        (v) => (v['statistics'] as Map)['readyUnits'] = 1,
        (v) => ((v['units'] as List).single as Map)['work'] = 'sleeping',
        (v) => ((v['cities'] as List).single as Map)['gold'] = 0.5,
        (v) {
          (v['units'] as List).add((v['units'] as List).single);
          (v['statistics'] as Map)['units'] = 2;
          (v['statistics'] as Map)['orderedUnits'] = 2;
        },
      ]) {
        final value = _value();
        mutate(value);
        expect(() => AonwQueryResult.fromJson(value), throwsFormatException);
      }
    },
  );
}

Map<String, Object?> _value() =>
    ((jsonDecode(_document()) as Map)['outcome'] as Map)['response']['result']
        as Map<String, Object?>;
String _document() => File(
  '../../tests/fixtures/client_protocol/empire_overview_response.json',
).readAsStringSync();
