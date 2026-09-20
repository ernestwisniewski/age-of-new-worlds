import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'parses shared city settlement evidence without mutable collections',
    () {
      final result =
          AonwClientResponse.parse(
                _document(),
              ).require<AonwQueryResponse>().result
              as AonwCityEconomyDetailsResult;
      expect(result.cityId, 'city-1');
      expect(result.stamp.revision, 8);
      final details = result.details;
      expect(details.growth.estimatedTurns, 3);
      expect(details.growth.foodDeposit, 5);
      expect(details.science.capAdjustment, -3);
      expect(details.science.total, 13);
      expect(details.cohesion.coreCityId, 'city-1');
      expect(details.maxControlledHexes, 7);
      expect(details.project!.kind, AonwCityProjectType.research);
      expect(details.project!.output, 3);
      expect(
        details.sources.map((value) => value.kind),
        AonwCityEconomySourceKind.values,
      );
      expect(() => details.sources.clear(), throwsUnsupportedError);
      expect(() => details.tileContributions.clear(), throwsUnsupportedError);
    },
  );

  test('rejects every missing field and unknown nested property', () {
    final original = _result();
    for (final path in _objectPaths(original)) {
      final object = _at(original, path) as Map<String, dynamic>;
      for (final field in object.keys) {
        final changed = _result();
        (_at(changed, path) as Map).remove(field);
        expect(
          () => AonwQueryResult.fromJson(changed),
          throwsFormatException,
          reason: 'missing $path/$field',
        );
      }
      final changed = _result();
      (_at(changed, path) as Map)['foreignCitySecret'] = 'hidden';
      expect(
        () => AonwQueryResult.fromJson(changed),
        throwsFormatException,
        reason: 'unknown $path',
      );
    }
  });

  test('accepts explicit absent project and growth estimate', () {
    final value = _result();
    final details = value['details'] as Map;
    details['project'] = null;
    (details['growth'] as Map)['estimatedTurns'] = null;
    final parsed =
        AonwQueryResult.fromJson(value) as AonwCityEconomyDetailsResult;
    expect(parsed.details.project, isNull);
    expect(parsed.details.growth.estimatedTurns, isNull);
  });

  test('rejects unknown classifications and invalid counters', () {
    for (final (path, invalidValues) in <(List<Object>, List<Object>)>[
      (['details', 'sources', 0, 'kind'], ['futureSource', 3, false]),
      (['details', 'project', 'kind'], ['futureProject', 3, false]),
      (['details', 'sources', 0, 'count'], [-1, 1.5, '2', true]),
      (['details', 'growth', 'estimatedTurns'], [-1, 1.5, '2', true]),
      (['details', 'cohesion', 'distance'], [-1, 1.5, '2', true]),
      (['details', 'science', 'total'], [1.5, '2', true]),
    ]) {
      for (final invalid in invalidValues) {
        final changed = _result();
        (_at(changed, path.sublist(0, path.length - 1)) as Map)[path.last] =
            invalid;
        expect(
          () => AonwQueryResult.fromJson(changed),
          throwsFormatException,
          reason: '$path = $invalid',
        );
      }
    }
  });

  test('requests bind revision and city without a recipient override', () {
    expect(
      jsonDecode(
        AonwCityRequest.economyDetails(
          expectedRevision: 8,
          cityId: 'city-1',
        ).toJson(),
      ),
      {
        'apiVersion': aonwClientApiVersion,
        'request': {
          'type': 'query',
          'query': {
            'type': 'cityEconomyDetails',
            'expectedRevision': 8,
            'cityId': 'city-1',
          },
        },
      },
    );
  });
}

String _document() => File(
  '../../tests/fixtures/client_protocol/city_economy_details_response.json',
).readAsStringSync();
Map<String, dynamic> _result() =>
    _at(jsonDecode(_document()), const ['outcome', 'response', 'result'])
        as Map<String, dynamic>;

Iterable<List<Object>> _objectPaths(
  Object? value, [
  List<Object> path = const [],
]) sync* {
  if (value is Map<String, dynamic>) {
    yield path;
    for (final entry in value.entries) {
      yield* _objectPaths(entry.value, [...path, entry.key]);
    }
  } else if (value is List) {
    for (var index = 0; index < value.length; index++) {
      yield* _objectPaths(value[index], [...path, index]);
    }
  }
}

Object? _at(Object? value, List<Object> path) {
  for (final key in path) {
    value = key is int ? (value as List)[key] : (value as Map)[key];
  }
  return value;
}
