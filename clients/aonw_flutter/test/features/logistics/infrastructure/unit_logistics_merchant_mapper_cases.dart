part of 'unit_logistics_view_mapper_test.dart';

void _registerMerchantMetadataCases(UnitLogisticsViewMapper mapper) {
  UnitLogisticsOptionsView map(AonwUnitLogisticsOptionsResult wire) =>
      mapper.options(
        wire,
        map: testMapScene().map,
        unitId: 'preview-commander',
        expectedPlayer: _player(),
      );

  test('preserves native ETA and custom movement scale without arithmetic', () {
    final result = map(
      _nativeOptions(
        destination: true,
        estimatedTurns: 7,
        totalCostUnits: 11,
        movementUnitsPerPoint: 5,
      ),
    );
    expect(result.movementUnitsPerPoint, 5);
    expect(result.merchantRouteDestinations.single.estimatedTurns, 7);
    expect(result.merchantRouteDestinations.single.totalCostUnits, 11);
    expect(result.merchantRouteAvailability.canStart, isTrue);
  });

  for (final availability in AonwMerchantActionAvailability.values) {
    test('maps native merchant availability ${availability.name}', () {
      final result = map(
        _nativeOptions(
          destination: availability == AonwMerchantActionAvailability.available,
          routeAvailability: availability,
        ),
      );
      expect(result.merchantRouteAvailability.name, availability.name);
      expect(
        result.merchantRouteAvailability.canStart,
        availability == AonwMerchantActionAvailability.available,
      );
    });
  }

  for (final availability in [
    AonwMerchantActionAvailability.matchFinished,
    AonwMerchantActionAvailability.turnPlayerNotActive,
    AonwMerchantActionAvailability.stateRevisionOverflow,
  ]) {
    test('retains readonly destinations blocked by ${availability.name}', () {
      final result = map(
        _nativeOptions(destination: true, routeAvailability: availability),
      );
      expect(result.merchantRouteDestinations.single.cityId, 'city-2');
      expect(result.merchantRouteAvailability.canStart, isFalse);
      expect(result.isEmpty, isFalse);
    });
  }

  for (final invalid in [
    'empty available destinations',
    'nonmerchant destinations',
    'zero ETA',
    'negative cost',
    'zero movement scale',
  ]) {
    test('rejects incompatible merchant metadata: $invalid', () {
      final wire = switch (invalid) {
        'empty available destinations' => _nativeOptions(
          routeAvailability: AonwMerchantActionAvailability.available,
        ),
        'nonmerchant destinations' => _nativeOptions(
          destination: true,
          routeAvailability: AonwMerchantActionAvailability.notMerchant,
        ),
        'zero ETA' => _nativeOptions(destination: true, estimatedTurns: 0),
        'negative cost' => _nativeOptions(
          destination: true,
          totalCostUnits: -1,
        ),
        _ => _nativeOptions(movementUnitsPerPoint: 0),
      };
      expect(() => map(wire), throwsFormatException);
    });
  }
}
