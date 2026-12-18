import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/empire/infrastructure/empire_overview_view_mapper.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/map_test_fixture.dart';

void main() {
  final scene = testMapScene(
    units: [testVisibleUnit(id: 'worker', kind: VisibleUnitKind.worker)],
    cities: [testCityView(id: 'capital')],
  );
  EmpireOverviewView map(Map<String, dynamic> value) =>
      const EmpireOverviewViewMapper().fromWire(
        AonwEmpireOverviewResult.fromJson(value),
        map: scene.map,
        player: scene.player,
        expectedRevision: 0,
      );

  test('compares by population, output, name and stable ID in Flutter', () {
    final source = _value();
    final city = (source['cities'] as List).single as Map;
    const cases = [
      ('a', 'York', 1, 9),
      ('e', 'York', 2, 7),
      ('d', 'York', 2, 7),
      ('c', 'Acre', 2, 7),
      ('b', 'York', 2, 8),
    ];
    final view = testMapScene(
      units: scene.player.units,
      cities: [
        for (final (id, name, population, _) in cases)
          testCityView(id: id, name: name, population: population),
      ],
    );
    (source['statistics'] as Map)['cities'] = cases.length;
    for (final rows in [cases, cases.reversed]) {
      source['cities'] = [
        for (final (id, _, population, production) in rows)
          {
            ...city.cast<String, dynamic>(),
            'cityId': id,
            'population': population,
            'production': production,
          },
      ];
      final wire = AonwEmpireOverviewResult.fromJson(source);
      final result = const EmpireOverviewViewMapper().fromWire(
        wire,
        map: view.map,
        player: view.player,
        expectedRevision: 0,
      );
      expect(result.cities.map((c) => c.cityId), ['b', 'c', 'd', 'e', 'a']);
      expect(wire.cities.map((c) => c.cityId), rows.map((r) => r.$1));
    }
  });

  test(
    'keeps supplied economy and work without deriving them from the snapshot',
    () {
      final result = map(_value());
      expect(result.statistics.population, 4);
      expect(result.units.single.work, UnitWorkStateView.ordered);
      expect(result.cities.single.gold, 37);
      expect(result.cities.single.science, 13);
      expect(() => result.units.clear(), throwsUnsupportedError);
      expect(() => result.cities.clear(), throwsUnsupportedError);
    },
  );

  test('rejects incomplete or foreign census and all stale stamp fields', () {
    for (final mutate in <void Function(Map<String, dynamic>)>[
      (v) => (v['stamp'] as Map)['revision'] = 1,
      (v) => (v['stamp'] as Map)['stateDigest'] = 'f' * 64,
      (v) => (v['stamp'] as Map)['mapHash'] = 'f' * 64,
      (v) => (v['stamp'] as Map)['rulesetHash'] = 'f' * 64,
      (v) => (v['units'] as List).single['unitId'] = 'enemy',
      (v) => (v['units'] as List).single['kind'] = 'warrior',
      (v) => (v['cities'] as List).single['cityId'] = 'enemy',
      (v) {
        v['cities'] = <Object>[];
        (v['statistics'] as Map)['cities'] = 0;
      },
      (v) {
        v['units'] = <Object>[];
        (v['statistics'] as Map)['units'] = 0;
        (v['statistics'] as Map)['orderedUnits'] = 0;
      },
    ]) {
      final value = _value();
      mutate(value);
      expect(() => map(value), throwsFormatException);
    }
  });
}

Map<String, dynamic> _value() {
  final document =
      jsonDecode(
            File(
              '../../tests/fixtures/client_protocol/empire_overview_response.json',
            ).readAsStringSync(),
          )
          as Map;
  final value =
      document['outcome']['response']['result'] as Map<String, dynamic>;
  value['stamp'] = {
    'revision': 0,
    'stateDigest': 'b' * 64,
    'mapHash': 'a' * 64,
    'rulesetHash': 'c' * 64,
  };
  return value;
}
