part of 'unit_action_options_view_mapper_test.dart';

void _armySupplyMapperCases() {
  ArmySupplyView? map(AonwArmySupply? supply, {VisibleUnitView? unit}) {
    final scene = testMapScene(units: [unit ?? testVisibleUnit()]);
    return const UnitActionOptionsViewMapper()
        .options(
          _wire(supply: supply),
          unitId: 'preview-commander',
          expectedPlayer: scene.player,
          map: scene.map,
        )
        .supply;
  }

  test('keeps supplied and unsupplied units distinct from missing facts', () {
    expect(map(null), isNull);
    final city = map(_citySupply())!;
    expect(city.status, ArmySupplyStatusView.city);
    expect(city.source, (col: 1, row: 1));
    expect(city.distance, 2);
    expect(city.range, 2);
    expect(city.recoveryPerTurn, 2);
    for (final (wire, expected) in [
      (AonwArmySupplyStatus.cut, ArmySupplyStatusView.cut),
      (AonwArmySupplyStatus.noRoad, ArmySupplyStatusView.noRoad),
      (AonwArmySupplyStatus.outOfRange, ArmySupplyStatusView.outOfRange),
    ]) {
      final result = map(_unavailableSupply(wire))!;
      expect(result.status, expected);
      expect(result.source, isNull);
      expect(result.distance, isNull);
      expect(result.range, isNull);
      expect(result.recoveryPerTurn, 1);
    }
  });

  test('validates road range from an odd column, including distance zero', () {
    final unit = testVisibleUnit(coordinate: (col: 1, row: 0));
    for (final distance in [0, 1]) {
      final supply = map(
        AonwArmySupply(
          status: AonwArmySupplyStatus.road,
          source: AonwCoordinate(col: 1 + distance, row: distance),
          distance: distance,
          range: 1,
          recoveryPerTurn: 2,
        ),
        unit: unit,
      )!;
      expect(supply.status, ArmySupplyStatusView.road);
      expect(supply.source, (col: 1 + distance, row: distance));
      expect(supply.distance, distance);
      expect(supply.range, 1);
      expect(supply.recoveryPerTurn, 2);
    }
  });

  test('rejects a stale source position or an off-map endpoint', () {
    expect(() => map(_citySupply(distance: 1)), throwsFormatException);
    expect(
      () => map(_citySupply(source: const AonwCoordinate(col: 0, row: 2))),
      throwsFormatException,
    );
    expect(
      () => map(
        _unavailableSupply(AonwArmySupplyStatus.cut),
        unit: testVisibleUnit(coordinate: (col: 3, row: 0)),
      ),
      throwsFormatException,
    );
  });
}

AonwArmySupply _citySupply({
  AonwCoordinate source = const AonwCoordinate(col: 1, row: 1),
  int distance = 2,
}) => AonwArmySupply(
  status: AonwArmySupplyStatus.city,
  source: source,
  distance: distance,
  range: 2,
  recoveryPerTurn: 2,
);

AonwArmySupply _unavailableSupply(AonwArmySupplyStatus status) =>
    AonwArmySupply(
      status: status,
      source: null,
      distance: null,
      range: null,
      recoveryPerTurn: 1,
    );
