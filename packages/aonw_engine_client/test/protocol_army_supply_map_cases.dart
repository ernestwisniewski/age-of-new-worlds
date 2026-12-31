part of 'protocol_unit_action_options_test.dart';

void _armySupplyMapCases() {
  const a = {'col': 1, 'row': 1};
  const b = {'col': 1, 'row': 0};
  const c = {'col': 0, 'row': 0};
  const coverage = <String, Object?>{
    'city': [a, b, c],
    'road': <Object?>[],
    'path': [a, b, c],
    'blockades': <Object?>[],
    'threatened': [b],
  };
  const supply = {
    'status': 'city',
    'source': a,
    'distance': 2,
    'range': 2,
    'recoveryPerTurn': 2,
  };
  const cut = {
    'status': 'cut',
    'source': null,
    'distance': null,
    'range': null,
    'recoveryPerTurn': 1,
  };
  AonwArmySupplyMap parse(Object? map, {Object? facts = supply}) =>
      _parse({..._options(), 'supply': facts, 'supplyMap': map}).supplyMap!;

  test('supply facts and map are omitted together or both present', () {
    expect(_parse(_options()).supplyMap, isNull);
    expect(
      () => _parse({..._options(), 'supply': supply}),
      throwsFormatException,
    );
    expect(
      () => _parse({..._options(), 'supplyMap': coverage}),
      throwsFormatException,
    );
    expect(() => parse(null), throwsFormatException);
    expect(() => parse(coverage, facts: null), throwsFormatException);
    final map = parse(coverage);
    expect(map.city, hasLength(3));
    expect(() => map.path.clear(), throwsUnsupportedError);
  });

  test('accepts a cut route, including an unavailable reconstruction', () {
    expect(parse(coverage, facts: cut).path, hasLength(3));
    expect(parse({...coverage, 'path': <Object?>[]}, facts: cut).path, isEmpty);
  });

  const dispatch = {'col': 2, 'row': 1};
  const far = {'col': 5, 'row': 1};
  const disruption = <String, Object?>{
    'path': [a, b, c],
    'road': <Object?>[],
    'city': <Object?>[],
    'blockades': [dispatch, b, far],
    'threatened': <Object?>[],
    'cutUnitIds': ['unit-0', 'unit-1'],
    'disconnectedRoads': [dispatch, far],
    'pathBlockades': [dispatch, b],
  };
  test('retains the blocked dispatch separate from other network cuts', () {
    final map = parse(disruption, facts: cut);
    expect(map.cutUnitIds, ['unit-0', 'unit-1']);
    expect(map.pathBlockades.map((h) => h.col), [2, 1]);
    expect(map.disconnectedRoads.map((h) => h.col), [2, 5]);
    expect(() => map.cutUnitIds.clear(), throwsUnsupportedError);
    expect(() => map.pathBlockades.clear(), throwsUnsupportedError);
    expect(() => map.disconnectedRoads.clear(), throwsUnsupportedError);
    expect(parse(coverage).cutUnitIds, isEmpty);
    final open = parse({
      ...coverage,
      'blockades': [far],
      'cutUnitIds': ['unit-1'],
      'disconnectedRoads': [far],
    });
    expect(open.pathBlockades, isEmpty);
    expect(open.cutUnitIds, ['unit-1']);
    final opaque = parse({
      ...coverage,
      'cutUnitIds': ['\uFEFF'],
    });
    expect(opaque.cutUnitIds.single, '\uFEFF');
  });

  test('rejects invalid disruptions or a mismatched selection', () {
    for (final fields in <Map<String, Object?>>[
      {'cutUnitIds': null},
      {
        'cutUnitIds': [' '],
      },
      {
        'cutUnitIds': ['unit-0', 'ą' * 65],
      },
      {
        'cutUnitIds': ['unit-0', 'unit-0'],
      },
      {
        'cutUnitIds': ['unit-1'],
      },
      {
        'cutUnitIds': [1],
      },
      {'pathBlockades': null},
      {
        'pathBlockades': [dispatch, dispatch],
      },
      {
        'pathBlockades': [b, dispatch],
      },
      {
        'pathBlockades': [c],
      },
      {
        'pathBlockades': [far],
      },
      {'path': <Object?>[]},
      {'disconnectedRoads': null},
      {
        'disconnectedRoads': [far, far],
      },
      {
        'disconnectedRoads': [
          {'col': -1, 'row': 0},
        ],
      },
      {
        'disconnectedRoads': [a],
        'threatened': [a],
      },
    ]) {
      expect(
        () => parse({...disruption, ...fields}, facts: cut),
        throwsFormatException,
      );
    }
    expect(
      () => parse({
        ...disruption,
        'cutUnitIds': ['unit-1'],
      }),
      throwsFormatException,
    );
    expect(
      () => parse({
        ...coverage,
        'cutUnitIds': ['unit-0'],
      }),
      throwsFormatException,
    );
  });

  const route = <String, Object?>{
    'path': [c, b, a],
    'estimatedTurns': 2,
    'totalCostUnits': 8,
    'recoveryPerTurn': 2,
  };
  const proposal = <String, Object?>{
    'city': [a],
    'road': <Object?>[],
    'path': [a, b, c],
    'blockades': <Object?>[],
    'threatened': <Object?>[],
    'recovery': route,
  };
  test('preserves an optional safe path back to a city or road', () {
    expect(parse(coverage, facts: cut).recovery, isNull);
    final recovery = parse(proposal, facts: cut).recovery!;
    expect(recovery.estimatedTurns, 2);
    expect(recovery.totalCostUnits, 8);
    expect(recovery.recoveryPerTurn, 2);
    expect(recovery.path.first.col, 0);
    expect(recovery.target.col, 1);
    expect(recovery.target.row, 1);
    expect(() => recovery.path.removeLast(), throwsUnsupportedError);
    final road = parse(
      {
        ...proposal,
        'path': <Object?>[],
        'city': <Object?>[],
        'road': [a],
      },
      facts: {...cut, 'status': 'outOfRange'},
    );
    expect(road.recovery!.path, hasLength(3));
  });

  test('rejects unsafe routes or a proposal for a supplied unit', () {
    expect(() => parse(proposal), throwsFormatException);
    for (final invalid in <Map<String, Object?>>[
      {'city': <Object?>[]},
      {
        'city': [c, a],
      },
      {
        'path': [a, b],
      },
      {
        'threatened': [b],
      },
      {
        'threatened': [a],
      },
      {
        'blockades': [b],
      },
      {
        'blockades': [a],
      },
    ]) {
      expect(
        () => parse({...proposal, ...invalid}, facts: cut),
        throwsFormatException,
      );
    }
  });

  test('rejects malformed or impossible recovery timing and paths', () {
    for (final invalid in <Object?>[
      null,
      for (final field in route.keys) {...route}..remove(field),
      {...route, 'extra': true},
      {...route, 'path': null},
      {...route, 'path': <Object?>[]},
      {
        ...route,
        'path': [c],
      },
      {
        ...route,
        'path': [c, b, c, b, a],
      },
      {
        ...route,
        'path': [c, a],
        'estimatedTurns': 1,
      },
      {...route, 'estimatedTurns': 0},
      {...route, 'estimatedTurns': 3},
      {...route, 'estimatedTurns': '2'},
      {...route, 'totalCostUnits': 1},
      {...route, 'totalCostUnits': 0x100000000},
      {...route, 'recoveryPerTurn': 1},
    ]) {
      expect(
        () => parse({...proposal, 'recovery': invalid}, facts: cut),
        throwsFormatException,
      );
    }
  });

  test('rejects invalid layers, duplicate hexes and incompatible paths', () {
    for (final invalid in <Object?>[
      for (final field in coverage.keys) {...coverage}..remove(field),
      {...coverage, 'extra': <Object?>[]},
      {...coverage, 'path': null},
      {
        ...coverage,
        'city': [a, a],
      },
      {
        ...coverage,
        'city': [
          {'col': -1, 'row': 0},
        ],
      },
      {
        ...coverage,
        'city': [
          {'col': 1},
        ],
      },
      {
        ...coverage,
        'road': [b],
      },
      {
        ...coverage,
        'blockades': [b],
      },
      {
        ...coverage,
        'threatened': [c, c],
      },
      {...coverage, 'path': <Object?>[]},
      {
        ...coverage,
        'path': [a, b, a],
      },
      {
        ...coverage,
        'path': [a, c, b],
      },
      {
        ...coverage,
        'path': [c, b, a],
      },
      {
        ...coverage,
        'city': List.generate(1201, (i) => {'col': i, 'row': 0}),
      },
    ]) {
      expect(() => parse(invalid), throwsFormatException);
    }
    expect(
      () => parse(coverage, facts: {...cut, 'status': 'noRoad'}),
      throwsFormatException,
    );
  });
}
