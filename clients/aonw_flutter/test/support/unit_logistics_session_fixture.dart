part of 'map_test_fixture.dart';

UnitLogisticsOptionsView testEmptyUnitLogisticsOptions({
  required String unitId,
  int revision = 0,
}) => UnitLogisticsOptionsView(
  stamp: testSessionStamp(revision: revision),
  unitId: unitId,
  autoExplore: null,
  movementUnitsPerPoint: 2,
  merchantRouteAvailability: MerchantActionAvailabilityView.notMerchant,
  merchantTravelAvailability: MerchantActionAvailabilityView.notMerchant,
  merchantRouteDestinations: const [],
  merchantTravelDestinations: const [],
  detachments: const [],
);
