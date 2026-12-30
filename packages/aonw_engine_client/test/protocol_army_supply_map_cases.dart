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
