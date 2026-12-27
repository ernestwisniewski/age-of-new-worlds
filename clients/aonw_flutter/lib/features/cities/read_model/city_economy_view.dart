import '../../map/read_model/player_map_view.dart';
import 'city_economy_values.dart';
import 'city_view.dart';
export 'city_economy_values.dart';

final class CityEconomyView {
  CityEconomyView({
    required this.stamp,
    required this.cityId,
    required List<CityEconomySourceView> sources,
    required this.grossYield,
    required this.netYield,
    required this.growth,
    required this.science,
    required this.cohesion,
    required this.maxControlledHexes,
    required this.project,
  }) : sources = List.unmodifiable(sources);

  final SessionStampView stamp;
  final String cityId;
  final List<CityEconomySourceView> sources;
  final YieldValueView grossYield;
  final YieldValueView netYield;
  final CityGrowthDetailsView growth;
  final CityScienceDetailsView science;
  final CityCohesionDetailsView cohesion;
  final int maxControlledHexes;
  final CityEconomyProjectView? project;
}

final class CityEconomySourceView {
  const CityEconomySourceView({
    required this.kind,
    required this.count,
    required this.value,
  });
  final CityEconomySourceKindView kind;
  final int count;
  final YieldValueView value;
}

enum CityEconomySourceKindView {
  center,
  population,
  worker,
  passiveImprovement,
  artifact,
  buildings,
  wonders,
  technology,
  specialization,
  technologyGoldBonus,
  wonderGoldBonus,
  stability,
  wonderProductionBonus,
  populationUpkeep,
  wealthProject,
  roadConnection,
}
