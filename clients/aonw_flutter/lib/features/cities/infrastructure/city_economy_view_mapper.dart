part of 'city_view_mapper.dart';

CityEconomyView _cityEconomy(AonwCityEconomyDetailsResult wire) {
  final value = wire.details;
  final kinds = value.sources.map((item) => item.kind).toSet();
  if (kinds.length != value.sources.length ||
      kinds.length != AonwCityEconomySourceKind.values.length ||
      value.growth.estimatedTurns == 0 ||
      value.maxControlledHexes < 0) {
    throw const FormatException('City economy evidence is incomplete.');
  }
  return CityEconomyView(
    stamp: _stamp(wire.stamp),
    cityId: wire.cityId,
    sources: [
      for (final item in value.sources)
        CityEconomySourceView(
          kind: CityEconomySourceKindView.values.byName(item.kind.name),
          count: item.count,
          value: _yieldValue(item.value),
        ),
    ],
    grossYield: _yieldValue(value.grossYield),
    netYield: _yieldValue(value.netYield),
    growth: CityGrowthDetailsView(
      storedFood: value.growth.storedFood,
      growthCost: value.growth.growthCost,
      populationUpkeep: value.growth.populationUpkeep,
      netFood: value.growth.netFood,
      foodAfterBuildings: value.growth.foodAfterBuildings,
      stabilityFoodBonus: value.growth.stabilityFoodBonus,
      foodDeposit: value.growth.foodDeposit,
      growthHalted: value.growth.growthHalted,
      estimatedTurns: value.growth.estimatedTurns,
    ),
    science: CityScienceDetailsView(
      base: value.science.base,
      buildings: value.science.buildings,
      specialization: value.science.specialization,
      technology: value.science.technology,
      capAdjustment: value.science.capAdjustment,
      artifacts: value.science.artifacts,
      wonders: value.science.wonders,
      project: value.science.project,
      total: value.science.total,
    ),
    cohesion: CityCohesionDetailsView(
      coreCityId: value.cohesion.coreCityId,
      distance: value.cohesion.distance,
      connected: value.cohesion.connected,
      cost: value.cohesion.cost,
    ),
    maxControlledHexes: value.maxControlledHexes,
    project: value.project == null
        ? null
        : CityEconomyProjectView(
            kind: value.project!.kind.name,
            production: value.project!.production,
            output: value.project!.output,
          ),
  );
}
