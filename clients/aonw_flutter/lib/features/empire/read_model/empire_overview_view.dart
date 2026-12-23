import '../../map/read_model/player_map_view.dart';

enum UnitWorkStateView { ready, ordered, waiting }

final class EmpireStatisticsView {
  const EmpireStatisticsView({
    required this.units,
    required this.readyUnits,
    required this.orderedUnits,
    required this.waitingUnits,
    required this.cities,
    required this.population,
    required this.buildings,
    required this.territoryHexes,
    required this.producingCities,
    required this.storedArtifacts,
  });
  final int units;
  final int readyUnits;
  final int orderedUnits;
  final int waitingUnits;
  final int cities;
  final int population;
  final int buildings;
  final int territoryHexes;
  final int producingCities;
  final int storedArtifacts;
}

final class EmpireCitySummaryView {
  const EmpireCitySummaryView({
    required this.cityId,
    required this.population,
    required this.buildings,
    required this.territoryHexes,
    required this.storedArtifacts,
    required this.producing,
    required this.food,
    required this.production,
    required this.gold,
    required this.defense,
    required this.science,
  });
  final String cityId;
  final int population;
  final int buildings;
  final int territoryHexes;
  final int storedArtifacts;
  final bool producing;
  final int food;
  final int production;
  final int gold;
  final int defense;
  final int science;
}

final class EmpireUnitSummaryView {
  const EmpireUnitSummaryView({
    required this.unitId,
    required this.kind,
    required this.work,
  });
  final String unitId;
  final VisibleUnitKind kind;
  final UnitWorkStateView work;
}

final class EmpireOverviewView {
  EmpireOverviewView({
    required this.stamp,
    this.movementUnitsPerPoint,
    required this.statistics,
    required List<EmpireUnitSummaryView> units,
    required List<EmpireCitySummaryView> cities,
  }) : units = List.unmodifiable(units),
       cities = List.unmodifiable(cities);
  final SessionStampView stamp;
  final int? movementUnitsPerPoint;
  final EmpireStatisticsView statistics;
  final List<EmpireUnitSummaryView> units;
  final List<EmpireCitySummaryView> cities;
}
