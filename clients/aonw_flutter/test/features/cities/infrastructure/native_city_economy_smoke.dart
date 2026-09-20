part of 'native_city_smoke_test.dart';

Future<void> _inspectCityEconomy(
  AonwEngineSession session,
  String cityId,
  int revision,
) async {
  final result = await _query<AonwCityEconomyDetailsResult>(
    session,
    AonwCityRequest.economyDetails(expectedRevision: revision, cityId: cityId),
  );
  expect(result.cityId, cityId);
  expect(result.stamp.revision, revision);
  final details = result.details;
  expect(
    details.sources.map((row) => row.kind),
    AonwCityEconomySourceKind.values,
  );
  for (final field in <int Function(AonwYieldValue)>[
    (value) => value.food,
    (value) => value.production,
    (value) => value.gold,
    (value) => value.defense,
  ]) {
    expect(
      details.sources.fold<int>(0, (sum, row) => sum + field(row.value)),
      field(details.netYield),
    );
  }
  expect(details.cohesion.coreCityId, cityId);
  expect(details.cohesion.distance, 0);
  expect(details.cohesion.connected, isTrue);
  expect(details.science.total, greaterThan(0));
  final repeated = await _query<AonwCityEconomyDetailsResult>(
    session,
    AonwCityRequest.economyDetails(expectedRevision: revision, cityId: cityId),
  );
  expect(repeated.stamp.stateDigest, result.stamp.stateDigest);
  expect(repeated.details.growth.growthCost, details.growth.growthCost);
  expect(repeated.details.growth.foodDeposit, details.growth.foodDeposit);
  final obsolete = await session.send(
    AonwCityRequest.economyDetails(
      expectedRevision: revision - 1,
      cityId: cityId,
    ),
  );
  expect(obsolete.error?.code, 'stale_revision');
}
