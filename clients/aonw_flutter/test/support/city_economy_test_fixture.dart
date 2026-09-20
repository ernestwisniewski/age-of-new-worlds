import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';

import 'map_test_fixture.dart';

CityEconomyView testCityEconomyView({
  String cityId = 'preview-city',
}) => CityEconomyView(
  stamp: testSessionStamp(),
  cityId: cityId,
  sources: const [
    CityEconomySourceView(
      kind: CityEconomySourceKindView.center,
      count: 1,
      value: YieldValueView(food: 2, production: 1, gold: 1, defense: 0),
    ),
    CityEconomySourceView(
      kind: CityEconomySourceKindView.populationUpkeep,
      count: 0,
      value: YieldValueView(food: -1, production: 0, gold: 0, defense: 0),
    ),
  ],
  grossYield: const YieldValueView(food: 2, production: 1, gold: 1, defense: 0),
  netYield: const YieldValueView(food: 1, production: 1, gold: 1, defense: 0),
  growth: const CityGrowthDetailsView(
    storedFood: 0,
    growthCost: 12,
    populationUpkeep: 1,
    netFood: 1,
    foodAfterBuildings: 1,
    stabilityFoodBonus: 0,
    foodDeposit: 1,
    growthHalted: false,
    estimatedTurns: 12,
  ),
  science: const CityScienceDetailsView(
    base: 2,
    buildings: 0,
    specialization: 0,
    technology: 0,
    capAdjustment: 0,
    artifacts: 0,
    wonders: 0,
    project: 0,
    total: 2,
  ),
  cohesion: CityCohesionDetailsView(
    coreCityId: cityId,
    distance: 0,
    connected: true,
    cost: 0,
  ),
  maxControlledHexes: 4,
  project: null,
);
