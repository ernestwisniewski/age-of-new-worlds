import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_engine_client/src/protocol_json.dart';
import 'package:test/test.dart';

Map<String, Object?> inventoryFixture() {
  Object? value = jsonDecode(
    File(
      '../../tests/fixtures/client_protocol/command_result_response.json',
    ).readAsStringSync(),
  );
  for (final key in [
    'outcome',
    'response',
    'result',
    'viewPatch',
    'economy',
    'strategicResourceInventory',
  ]) {
    value = readObject(value, key)[key];
  }
  return readObject(value, 'inventory');
}

void main() {
  test('inventory decodes all balances and owns immutable collections', () {
    final value = AonwStrategicResourceInventory.fromJson(inventoryFixture());
    expect(value.balances.map((row) => row.resource), [
      AonwResourceType.iron,
      AonwResourceType.coal,
      AonwResourceType.oil,
      AonwResourceType.aluminium,
      AonwResourceType.uranium,
      AonwResourceType.horses,
      AonwResourceType.marble,
    ]);
    expect(value.availableTypeCount, 1);
    expect(value.balances[2].available, 4);
    expect(value.balances[2].domesticProduction, 1);
    expect(value.balances[2].unitUpkeep, isNull);
    expect(value.deposits.single.amountPerTurn, 1);
    expect(() => value.balances.clear(), throwsUnsupportedError);
    expect(() => value.deposits.clear(), throwsUnsupportedError);
    expect(() => value.expiringTradeIds.add('foreign'), throwsUnsupportedError);
  });

  test(
    'unit demand changes net flow and coverage without changing free stock',
    () {
      final oil = readObject(
        (inventoryFixture()['balances']! as List<Object?>)[2],
        'oil',
      );
      for (final (demand, net, turns, gap) in [
        (1, 0, null, 0),
        (3, -2, 2, 0),
        (6, -5, 0, 1),
      ]) {
        final row = AonwStrategicResourceBalance.fromJson({
          ...oil,
          'netPerTurn': net,
          'unitUpkeep': {
            'perTurn': demand,
            'turnsCovered': turns,
            'shortfall': gap,
          },
        });
        expect(row.available, 4);
        expect(row.unitUpkeep!.perTurn, demand);
        expect(row.unitUpkeep!.turnsCovered, turns);
        expect(row.unitUpkeep!.shortfall, gap);
        expect(row.unitUpkeep!.movementPenaltyUnits, 0);
      }
    },
  );

  test('a current movement penalty can outlast an oil shortfall', () {
    final oil = readObject(
      (inventoryFixture()['balances']! as List<Object?>)[2],
      'oil',
    );
    final row = AonwStrategicResourceBalance.fromJson({
      ...oil,
      'netPerTurn': 0,
      'unitUpkeep': {
        'perTurn': 1,
        'turnsCovered': null,
        'shortfall': 0,
        'movementPenaltyUnits': 2,
      },
    });
    expect(row.unitUpkeep!.shortfall, 0);
    expect(row.unitUpkeep!.movementPenaltyUnits, 2);
  });

  test('rejects invalid upkeep and incomplete or contradictory forecasts', () {
    final oil = readObject(
      (inventoryFixture()['balances']! as List<Object?>)[2],
      'oil',
    );
    const upkeep = {'perTurn': 3, 'shortfall': 0, 'turnsCovered': 2};
    final valid = {...oil, 'netPerTurn': -2, 'unitUpkeep': upkeep};
    for (final invalid in [
      null,
      for (final field in upkeep.keys) {...upkeep}..remove(field),
      {...upkeep, 'perTurn': 0},
      {...upkeep, 'perTurn': 2.5},
      {...upkeep, 'shortfall': -1},
      {...upkeep, 'shortfall': 4},
      {...upkeep, 'shortfall': 1},
      {...upkeep, 'turnsCovered': -1},
      {...upkeep, 'turnsCovered': null},
      {...upkeep, 'turnsCovered': 1},
      {...upkeep, 'extra': true},
      for (final penalty in [null, 0, -1, 1, 3, 2.5, '2', true])
        {...upkeep, 'movementPenaltyUnits': penalty},
    ]) {
      expect(
        () => AonwStrategicResourceBalance.fromJson({
          ...valid,
          'unitUpkeep': invalid,
        }),
        throwsFormatException,
      );
    }
    for (final invalid in [
      {...valid, 'resource': 'aluminium'},
      {...valid, 'stockpiled': false},
      {...valid, 'netPerTurn': 1},
      {...valid}..remove('unitUpkeep'),
    ]) {
      expect(
        () => AonwStrategicResourceBalance.fromJson(invalid),
        throwsFormatException,
      );
    }
  });

  test('inventory rejects missing and unknown fields at every level', () {
    final valid = inventoryFixture();
    for (final key in valid.keys) {
      expect(
        () => AonwStrategicResourceInventory.fromJson({...valid}..remove(key)),
        throwsFormatException,
        reason: key,
      );
    }
    expect(
      () => AonwStrategicResourceInventory.fromJson({...valid, 'extra': 0}),
      throwsFormatException,
    );
    for (final list in ['balances', 'deposits']) {
      final row = Map<String, Object?>.from(
        (valid[list]! as List<Object?>).first as Map<String, Object?>,
      );
      for (final key in row.keys) {
        final value = inventoryFixture();
        (value[list]! as List<Object?>)[0] = {...row}..remove(key);
        expect(
          () => AonwStrategicResourceInventory.fromJson(value),
          throwsFormatException,
          reason: '$list.$key',
        );
      }
    }
  });

  test('unimproved deposit requires explicitly null extraction fields', () {
    final value = inventoryFixture();
    final deposit =
        (value['deposits']! as List<Object?>).first as Map<String, Object?>;
    deposit['improvement'] = null;
    deposit['amountPerTurn'] = null;
    final result = AonwStrategicResourceInventory.fromJson(value);
    expect(result.deposits.single.improvement, isNull);
    expect(result.deposits.single.amountPerTurn, isNull);
  });
}
