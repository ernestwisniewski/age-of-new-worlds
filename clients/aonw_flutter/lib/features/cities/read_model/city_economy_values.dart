final class CityGrowthDetailsView {
  const CityGrowthDetailsView({
    required this.storedFood,
    required this.growthCost,
    required this.populationUpkeep,
    required this.netFood,
    required this.foodAfterBuildings,
    required this.stabilityFoodBonus,
    required this.foodDeposit,
    required this.growthHalted,
    required this.estimatedTurns,
  });

  final int storedFood;
  final int growthCost;
  final int populationUpkeep;
  final int netFood;
  final int foodAfterBuildings;
  final int stabilityFoodBonus;
  final int foodDeposit;
  final bool growthHalted;
  final int? estimatedTurns;
}

final class CityScienceDetailsView {
  const CityScienceDetailsView({
    required this.base,
    required this.buildings,
    required this.specialization,
    required this.technology,
    required this.capAdjustment,
    required this.artifacts,
    required this.wonders,
    required this.project,
    required this.total,
  });

  final int base;
  final int buildings;
  final int specialization;
  final int technology;
  final int capAdjustment;
  final int artifacts;
  final int wonders;
  final int project;
  final int total;
}

final class CityCohesionDetailsView {
  const CityCohesionDetailsView({
    required this.coreCityId,
    required this.distance,
    required this.connected,
    required this.cost,
  });

  final String coreCityId;
  final int distance;
  final bool connected;
  final int cost;
}

final class CityEconomyProjectView {
  const CityEconomyProjectView({
    required this.kind,
    required this.production,
    required this.output,
  });

  final String kind;
  final int production;
  final int output;
}
