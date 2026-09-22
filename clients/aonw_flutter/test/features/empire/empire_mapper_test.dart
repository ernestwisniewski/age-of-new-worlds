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
