part of 'unit_logistics_view_mapper_test.dart';

void _registerOptionsIdentityCases(UnitLogisticsViewMapper mapper) {
  for (final field in ['revision', 'stateDigest', 'mapHash', 'rulesetHash']) {
    test('options mapper requires exact recipient $field', () {
      final wire = _nativeOptions(
        stamp: AonwSessionStamp(
          revision: field == 'revision' ? 1 : 0,
          stateDigest: field == 'stateDigest' ? 'd' * 64 : 'b' * 64,
          mapHash: field == 'mapHash' ? 'd' * 64 : 'a' * 64,
          rulesetHash: field == 'rulesetHash' ? 'd' * 64 : 'c' * 64,
        ),
      );
      expect(
        () => mapper.options(
          wire,
          map: testMapScene().map,
          unitId: 'preview-commander',
          expectedPlayer: _player(),
        ),
        throwsFormatException,
      );
    });
  }
  for (final field in ['actor', 'absent-unit', 'enemy-unit', 'unit-id']) {
    test('options mapper requires disclosed controlled identity $field', () {
      final player = PlayerMapView.preview(
        actorPlayerId: field == 'actor' ? 'another-player' : 'preview-player',
        stamp: testSessionStamp(),
        turn: 1,
        pendingAction: null,
        units: field == 'absent-unit'
            ? []
            : [
                testVisibleUnit(
                  ownerPlayerId: field == 'enemy-unit'
                      ? 'enemy'
                      : 'preview-player',
                ),
              ],
      );
      expect(
        () => mapper.options(
          _nativeOptions(
            unitId: field == 'unit-id' ? 'another-unit' : 'preview-commander',
          ),
          map: testMapScene().map,
          unitId: 'preview-commander',
          expectedPlayer: player,
        ),
        throwsFormatException,
      );
    });
  }
  for (final travel in [false, true]) {
    for (final enemy in [false, true]) {
      test(
        'merchant $travel options require disclosed owned city ($enemy)',
        () {
          final player = testMapScene(
            units: [testVisibleUnit()],
            cities: enemy
                ? [testCityView(id: 'city-2', ownerPlayerId: 'enemy')]
                : [],
          ).player;
          expect(
            () => mapper.options(
              _nativeOptions(destination: true, travel: travel),
              map: testMapScene().map,
              unitId: 'preview-commander',
              expectedPlayer: player,
            ),
            throwsFormatException,
          );
        },
      );
    }
  }
}

AonwUnitLogisticsOptionsResult _nativeOptions({
  AonwSessionStamp? stamp,
  String unitId = 'preview-commander',
  bool destination = false,
  bool travel = false,
  int movementUnitsPerPoint = 2,
  int estimatedTurns = 3,
  int totalCostUnits = 4,
  AonwMerchantActionAvailability? routeAvailability,
}) {
  final option = AonwMerchantDestinationOption(
    estimatedTurns: estimatedTurns,
    cityId: 'city-2',
    totalCostUnits: totalCostUnits,
  );
  return AonwUnitLogisticsOptionsResult(
    movementUnitsPerPoint: movementUnitsPerPoint,
    merchantRouteAvailability:
        routeAvailability ??
        (destination && !travel
            ? AonwMerchantActionAvailability.available
            : destination
            ? AonwMerchantActionAvailability.noDestination
            : AonwMerchantActionAvailability.notMerchant),
    merchantTravelAvailability:
        routeAvailability == AonwMerchantActionAvailability.notMerchant
        ? AonwMerchantActionAvailability.notMerchant
        : destination && travel
        ? AonwMerchantActionAvailability.available
        : destination || routeAvailability != null
        ? AonwMerchantActionAvailability.noDestination
        : AonwMerchantActionAvailability.notMerchant,
    stamp: stamp ?? _stamp(),
    unitId: unitId,
    autoExplore: null,
    merchantRouteDestinations: destination && !travel ? [option] : [],
    merchantTravelDestinations: destination && travel ? [option] : [],
    detachments: const [],
  );
}
