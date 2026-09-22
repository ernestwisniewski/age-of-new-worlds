import 'package:aonw_flutter/features/empire/application/empire_overview_session_port.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';

final class FakeEmpireOverviewSession implements EmpireOverviewSessionPort {
  FakeEmpireOverviewSession({required this.player, this.onInspect});
  final PlayerMapView player;
  Future<EmpireOverviewView> Function(int revision)? onInspect;
  final requests = <int>[];
  @override
  Future<EmpireOverviewView> empireOverview({
    required int expectedRevision,
  }) async {
    requests.add(expectedRevision);
    return onInspect == null
        ? testEmpireOverview(player)
        : onInspect!(expectedRevision);
  }
}

EmpireOverviewView testEmpireOverview(PlayerMapView player) {
  final units = player.units
      .where((u) => player.controlledUnitById(u.id) != null)
      .toList();
  final cities = player.cities
      .where((c) => player.controlledCityById(c.id) != null)
      .toList();
  return EmpireOverviewView(
    stamp: player.stamp,
    statistics: EmpireStatisticsView(
      units: units.length,
      readyUnits: units.length,
      orderedUnits: 0,
      waitingUnits: 0,
      cities: cities.length,
      population: cities.length * 11,
      buildings: cities.length * 9,
      territoryHexes: cities.length * 17,
      producingCities: cities.length,
      storedArtifacts: cities.length * 2,
    ),
    units: [
      for (final unit in units)
        EmpireUnitSummaryView(
          unitId: unit.id,
          kind: unit.kind,
          work: UnitWorkStateView.ready,
        ),
    ],
    cities: [
      for (final city in cities)
        EmpireCitySummaryView(
          cityId: city.id,
          population: 11,
          buildings: 9,
          territoryHexes: 17,
          storedArtifacts: 2,
          producing: true,
          food: 5,
          production: 19,
          gold: 37,
          defense: 7,
          science: 13,
        ),
    ],
  );
}
