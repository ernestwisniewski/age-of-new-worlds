import 'package:aonw_engine_client/aonw_engine_client.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

final class EmpireOverviewViewMapper {
  const EmpireOverviewViewMapper();
  EmpireOverviewView fromWire(
    AonwEmpireOverviewResult wire, {
    required MapView map,
    required PlayerMapView player,
    required int expectedRevision,
  }) {
    _validate(wire, map, player, expectedRevision);
    final totals = wire.statistics;
    return EmpireOverviewView(
      stamp: player.stamp,
      movementUnitsPerPoint: wire.movementUnitsPerPoint,
      statistics: EmpireStatisticsView(
        units: totals.units,
        readyUnits: totals.readyUnits,
        orderedUnits: totals.orderedUnits,
        waitingUnits: totals.waitingUnits,
        cities: totals.cities,
        population: totals.population,
        buildings: totals.buildings,
        territoryHexes: totals.territoryHexes,
        producingCities: totals.producingCities,
        storedArtifacts: totals.storedArtifacts,
      ),
      units: [
        for (final unit in wire.units)
          EmpireUnitSummaryView(
            unitId: unit.unitId,
            kind: VisibleUnitKind.values.byName(unit.kind.name),
            work: UnitWorkStateView.values.byName(unit.work.name),
          ),
      ],
      cities: [
        for (final city in _comparisonRows(wire, player))
          EmpireCitySummaryView(
            cityId: city.cityId,
            population: city.population,
            buildings: city.buildings,
            territoryHexes: city.territoryHexes,
            storedArtifacts: city.storedArtifacts,
            producing: city.producing,
            food: city.food,
            production: city.production,
            gold: city.gold,
            defense: city.defense,
            science: city.science,
          ),
      ],
    );
  }
}

// The archive compares population, then production, then the displayed name.
// Resolve exact ties by identity so incoming row order cannot affect focus.
List<AonwEmpireCitySummary> _comparisonRows(
  AonwEmpireOverviewResult wire,
  PlayerMapView player,
) {
  final names = {for (final city in player.cities) city.id: city.name};
  return [...wire.cities]..sort((a, b) {
    final population = b.population.compareTo(a.population);
    if (population != 0) return population;
    final production = b.production.compareTo(a.production);
    if (production != 0) return production;
    final name = names[a.cityId]!.compareTo(names[b.cityId]!);
    return name != 0 ? name : a.cityId.compareTo(b.cityId);
  });
}

void _validate(
  AonwEmpireOverviewResult value,
  MapView map,
  PlayerMapView player,
  int revision,
) {
  final stamp = value.stamp;
  final current = player.stamp;
  if (revision != current.revision ||
      stamp.revision != revision ||
      (stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
          (current.stateDigest, current.mapHash, current.rulesetHash) ||
      stamp.mapHash != map.contentHash) {
    throw const FormatException('Empire overview state identity is stale.');
  }
  final units = player.units.where(
    (unit) => player.controlledUnitById(unit.id) != null,
  );
  final cities = player.cities.where(
    (city) => player.controlledCityById(city.id) != null,
  );
  if (units.length != value.units.length ||
      cities.length != value.cities.length ||
      value.units.any(
        (unit) =>
            player.controlledUnitById(unit.unitId)?.kind.name != unit.kind.name,
      ) ||
      value.cities.any(
        (city) => player.controlledCityById(city.cityId) == null,
      )) {
    throw const FormatException(
      'Empire overview contains incomplete or foreign property.',
    );
  }
}
