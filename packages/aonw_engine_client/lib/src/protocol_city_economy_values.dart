part of 'protocol_query.dart';

final class AonwCityGrowthDetails {
  const AonwCityGrowthDetails({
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

  factory AonwCityGrowthDetails.fromJson(Object? source) {
    final value = readObject(source, 'AonwCityGrowthDetails');
    requireKeys(value, const {
      'storedFood',
      'growthCost',
      'populationUpkeep',
      'netFood',
      'foodAfterBuildings',
      'stabilityFoodBonus',
      'foodDeposit',
      'growthHalted',
      'estimatedTurns',
    }, 'AonwCityGrowthDetails');
    return AonwCityGrowthDetails(
      storedFood: readInt(value['storedFood'], 'storedFood'),
      growthCost: readInt(value['growthCost'], 'growthCost'),
      populationUpkeep: readInt(value['populationUpkeep'], 'populationUpkeep'),
      netFood: readInt(value['netFood'], 'netFood'),
      foodAfterBuildings: readInt(
        value['foodAfterBuildings'],
        'foodAfterBuildings',
      ),
      stabilityFoodBonus: readInt(
        value['stabilityFoodBonus'],
        'stabilityFoodBonus',
      ),
      foodDeposit: readInt(value['foodDeposit'], 'foodDeposit'),
      growthHalted: readBool(value['growthHalted'], 'growthHalted'),
      estimatedTurns: value['estimatedTurns'] == null
          ? null
          : readUnsigned(value['estimatedTurns'], 'estimatedTurns'),
    );
  }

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

final class AonwCityScienceDetails {
  const AonwCityScienceDetails({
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

  factory AonwCityScienceDetails.fromJson(Object? source) {
    final value = readObject(source, 'AonwCityScienceDetails');
    requireKeys(value, const {
      'base',
      'buildings',
      'specialization',
      'technology',
      'capAdjustment',
      'artifacts',
      'wonders',
      'project',
      'total',
    }, 'AonwCityScienceDetails');
    return AonwCityScienceDetails(
      base: readInt(value['base'], 'base'),
      buildings: readInt(value['buildings'], 'buildings'),
      specialization: readInt(value['specialization'], 'specialization'),
      technology: readInt(value['technology'], 'technology'),
      capAdjustment: readInt(value['capAdjustment'], 'capAdjustment'),
      artifacts: readInt(value['artifacts'], 'artifacts'),
      wonders: readInt(value['wonders'], 'wonders'),
      project: readInt(value['project'], 'project'),
      total: readInt(value['total'], 'total'),
    );
  }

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

final class AonwCityCohesionDetails {
  const AonwCityCohesionDetails({
    required this.coreCityId,
    required this.distance,
    required this.connected,
    required this.cost,
  });

  factory AonwCityCohesionDetails.fromJson(Object? source) {
    final value = readObject(source, 'AonwCityCohesionDetails');
    requireKeys(value, const {
      'coreCityId',
      'distance',
      'connected',
      'cost',
    }, 'AonwCityCohesionDetails');
    return AonwCityCohesionDetails(
      coreCityId: readString(value['coreCityId'], 'coreCityId'),
      distance: readUnsigned(value['distance'], 'distance'),
      connected: readBool(value['connected'], 'connected'),
      cost: readInt(value['cost'], 'cost'),
    );
  }

  final String coreCityId;
  final int distance;
  final bool connected;
  final int cost;
}

final class AonwCityEconomyProject {
  const AonwCityEconomyProject({
    required this.kind,
    required this.production,
    required this.output,
  });

  factory AonwCityEconomyProject.fromJson(Object? source) {
    final value = readObject(source, 'AonwCityEconomyProject');
    requireKeys(value, const {
      'kind',
      'production',
      'output',
    }, 'AonwCityEconomyProject');
    return AonwCityEconomyProject(
      kind: AonwCityProjectType.fromJson(value['kind']),
      production: readInt(value['production'], 'production'),
      output: readInt(value['output'], 'output'),
    );
  }

  final AonwCityProjectType kind;
  final int production;
  final int output;
}
