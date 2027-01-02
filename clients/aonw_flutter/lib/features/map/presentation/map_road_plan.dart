import '../../workers/read_model/worker_view.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/player_map_view.dart';

/// The approved path remains inspectable after reconnect, even without an
/// open worker panel. Only a fresh preview may change the camera.
typedef MapRoadPlan = ({
  List<MapHexCoordinate> path,
  MapHexCoordinate destination,
  List<MapHexCoordinate>? buildHexes,
});

extension MapRoadPlanRoute on MapRoadPlan {
  /// Only intercity roads need the destination appended to the worker path.
  List<MapHexCoordinate> get route =>
      path.lastOrNull == destination ? path : [...path, destination];
}

MapRoadPlan? selectedRoadPlan(
  MapInteractionState interaction,
  PlayerMapView player,
) {
  final id = interaction.selectedUnitId;
  if (id == null ||
      interaction.route != null ||
      interaction.attackTargeting != null) {
    return null;
  }
  final unit = player.controlledUnitById(id);
  if (unit == null || unit.kind != VisibleUnitKind.worker) return null;
  if (interaction.worker?.actionsOpen == true) {
    return _preview(interaction, player, unit);
  }
  return _activeRoad(unit, player);
}

MapRoadPlan? _preview(
  MapInteractionState interaction,
  PlayerMapView player,
  VisibleUnitView unit,
) {
  final worker = interaction.worker!;
  final options = worker.options;
  final plan = worker.previewedRoad;
  if (plan == null ||
      worker.unitId != unit.id ||
      options == null ||
      !options.isCurrentFor(player, unit.id) ||
      !options.roadPlans.contains(plan) ||
      plan.path.firstOrNull != unit.coordinate) {
    return null;
  }
  if (plan.repair case final target?) {
    if (!player.damagedRoads.contains(target)) return null;
    return (path: plan.path, destination: target, buildHexes: plan.buildHexes);
  }
  final city = player.controlledCityById(plan.destination!);
  if (city == null) return null;
  return (
    path: plan.path,
    destination: plan.bypass ?? city.center,
    buildHexes: plan.buildHexes,
  );
}

MapRoadPlan? _activeRoad(VisibleUnitView unit, PlayerMapView player) {
  final job = unit.workerJob;
  if (job is RoadConstructionJobView &&
      job.repair &&
      job.path.firstOrNull == unit.coordinate) {
    return (
      path: job.path,
      destination: job.path.last,
      buildHexes: [job.path.last],
    );
  }
  if (job is! RoadConstructionJobView ||
      job.destination == null ||
      job.path.firstOrNull != unit.coordinate) {
    return null;
  }
  final city = player.controlledCityById(job.destination!);
  if (city == null) return null;
  return (
    path: job.path,
    destination: job.bypass ?? city.center,
    buildHexes: null,
  );
}
