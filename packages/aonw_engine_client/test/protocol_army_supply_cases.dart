part of 'protocol_unit_action_options_test.dart';

void _armySupplyCases() {
  const city = <String, Object?>{
    'status': 'city',
    'source': {'col': 1, 'row': 1},
    'distance': 2,
    'range': 2,
    'recoveryPerTurn': 2,
  };
  const cut = <String, Object?>{
    'status': 'cut',
    'source': null,
    'distance': null,
    'range': null,
    'recoveryPerTurn': 1,
  };
  AonwArmySupply parse(Object? supply) => AonwArmySupply.fromJson(supply);

  test('unit action fixture delivers road supply at the edge of its range', () {
    final response = AonwClientResponse.parse(
      File(
        '../../tests/fixtures/client_protocol/unit_action_options_response.json',
      ).readAsStringSync(),
    ).require<AonwQueryResponse>();
    final options = response.result as AonwUnitActionOptionsResult;
    final map = options.supplyMap!;
    expect(map.city, hasLength(3));
    expect(map.road.single.col, 0);
    expect(map.path.map((hex) => hex.col), [3, 2, 1, 0]);
    expect(map.blockades, isEmpty);
    expect(map.threatened.single.col, 1);
    final supply = options.supply!;
    expect(supply.status, AonwArmySupplyStatus.road);
    expect(supply.source!.col, 1);
    expect(supply.source!.row, 0);
    expect(supply.distance, 1);
    expect(supply.range, 1);
    expect(supply.recoveryPerTurn, 2);
  });

  test('distinguishes omitted, supplied and unsupplied units', () {
    expect(_parse(_options()).supply, isNull);
    expect(parse(city).status, AonwArmySupplyStatus.city);
    expect(parse({...city, 'distance': 0}).distance, 0);
    for (final status in [
      AonwArmySupplyStatus.cut,
      AonwArmySupplyStatus.noRoad,
      AonwArmySupplyStatus.outOfRange,
    ]) {
      final supply = parse({...cut, 'status': status.name});
      expect(supply.status, status);
      expect(supply.source, isNull);
      expect(supply.distance, isNull);
      expect(supply.range, isNull);
      expect(supply.recoveryPerTurn, 1);
    }
  });

  test('rejects unknown, missing and contradictory supply facts', () {
    for (final invalid in <Object?>[
      null,
      false,
      for (final key in cut.keys) {...cut}..remove(key),
      {...city, 'extra': true},
      {...city, 'status': 'fort'},
      {...city, 'source': null},
      {
        ...city,
        'source': {'col': 1},
      },
      {
        ...city,
        'source': {'col': -1, 'row': 1},
      },
      {
        ...city,
        'source': {'col': 1, 'row': 0x80000000},
      },
      {...city, 'distance': null},
      {...city, 'distance': '2'},
      {...city, 'distance': -1},
      {...city, 'distance': 3},
      {...city, 'range': null},
      {...city, 'range': 3},
      {...city, 'range': 2.0},
      {...city, 'recoveryPerTurn': 1},
      {...city, 'status': 'road', 'distance': 1},
      {...city, 'status': 'road', 'range': 1},
      {...cut, 'source': city['source']},
      {...cut, 'distance': 0},
      {...cut, 'range': 0},
      {...cut, 'recoveryPerTurn': 2},
      {...city, 'status': 'noRoad'},
      {...cut, 'status': 'noRoad', 'range': 2},
      {...cut, 'status': 'noRoad', 'recoveryPerTurn': 2},
      {...cut, 'status': 'outOfRange', 'source': city['source']},
    ]) {
      expect(() => parse(invalid), throwsFormatException, reason: '$invalid');
    }
  });
}
