part of 'player_map_view.dart';

extension PlayerRepairView on PlayerMapView {
  Set<MapHexCoordinate> get repairSites => _repairs.sites;

  /// A site can contain two damaged layers, but only one crew may travel to it.
  Map<MapHexCoordinate, VisibleUnitView> get repairWorkers => _repairs.active;

  bool canRepair(RoadPlanView plan) {
    final site = plan.repair;
    if (site == null || repairWorkers.containsKey(site)) return false;
    final field = plan.fieldRepair;
    return field == null
        ? damagedRoads.contains(site)
        : damagedImprovements[site] == field.improvement;
  }

  bool assignedToLayer(MapHexCoordinate site, {required bool field}) {
    final job = repairWorkers[site]?.workerJob;
    return job is RoadConstructionJobView &&
        (job.repairedImprovement != null) == field;
  }

  BypassStopView? visibleImprovementRepairStop(VisibleUnitView unit) =>
      _idleWorker(unit) ? unit.improvementRepairStop : null;

  Map<MapHexCoordinate, VisibleUnitView> get stoppedRepairWorkers =>
      _repairs.roads;
  Map<MapHexCoordinate, VisibleUnitView> get stoppedImprovementRepairWorkers =>
      _repairs.fields;
  Map<MapHexCoordinate, BypassStopView> get repairStops => _repairs.roadStops;
  Map<MapHexCoordinate, BypassStopView> get improvementRepairStops =>
      _repairs.fieldStops;
}

final class _RepairAssignments {
  _RepairAssignments(this.player);

  final PlayerMapView player;

  late final Set<MapHexCoordinate> sites = Set.unmodifiable({
    ...player.damagedRoads,
    ...player.damagedImprovements.keys,
  });

  late final Map<MapHexCoordinate, VisibleUnitView> active = Map.unmodifiable({
    for (final unit in player._controlledUnitsById.values)
      if (unit.workerJob case RoadConstructionJobView(
        repairEndpoint: final site?,
      ))
        site: unit,
  });

  late final roads = _stopped(
    player.visibleRepairStop,
    player.damagedRoads.contains,
  );
  late final fields = _stopped(
    player.visibleImprovementRepairStop,
    player.damagedImprovements.containsKey,
  );

  late final Map<MapHexCoordinate, BypassStopView> roadStops = Map.unmodifiable(
    roads.map((site, unit) => MapEntry(site, unit.repairStop!)),
  );
  late final Map<MapHexCoordinate, BypassStopView> fieldStops =
      Map.unmodifiable(
        fields.map((site, unit) => MapEntry(site, unit.improvementRepairStop!)),
      );

  Map<MapHexCoordinate, VisibleUnitView> _stopped(
    BypassStopView? Function(VisibleUnitView) interruption,
    bool Function(MapHexCoordinate) damaged,
  ) => Map.unmodifiable({
    for (final unit in player._controlledUnitsById.values)
      if (interruption(unit) case final stop? when damaged(stop.endpoint))
        stop.endpoint: unit,
  });
}
