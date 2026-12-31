part of 'worker_view_mapper.dart';

List<RoadPlanView> _roadPlans(
  AonwWorkerOptionsResult wire,
  MapView map,
  PlayerMapView? player,
) {
  if (wire.roadPlans.isEmpty) return const [];
  if (player == null) throw const FormatException('Missing road recipient.');
  final cities = <String>{};
  final bypasses = <MapHexCoordinate>{};
  final origin = _coordinate(wire.coordinate, map);
  final plans = <RoadPlanView>[];
  for (final plan in wire.roadPlans) {
    final mapped = _roadPlan(plan, map, player, origin);
    final endpoint = mapped.bypass;
    final unique = endpoint == null
        ? cities.add(mapped.destination)
        : bypasses.add(endpoint);
    if (!unique || bypasses.length > 3) {
      throw const FormatException('Invalid road destinations.');
    }
    plans.add(mapped);
  }
  return plans;
}

RoadPlanView _roadPlan(
  AonwRoadPlan plan,
  MapView map,
  PlayerMapView player,
  MapHexCoordinate origin,
) {
  final city = player.controlledCityById(plan.destination);
  final path = _roadPath(plan.path, map, origin);
  final bypass = plan.bypass == null ? null : _coordinate(plan.bypass!, map);
  if (city == null ||
      (bypass == null && !oddQNeighbors(path.last).contains(city.center)) ||
      path.any((hex) {
        final visibility = player.fog.visibilityAt(hex);
        return bypass == null
            ? visibility == MapFogVisibilityView.hidden
            : visibility != MapFogVisibilityView.visible;
      })) {
    throw const FormatException('Invalid road anchor or route visibility.');
  }
  return RoadPlanView(
    destination: city.id,
    destinationName: city.name,
    bypass: bypass,
    restoredUnits: plan.restoredUnits,
    path: path,
    buildHexes: [for (final hex in plan.buildHexes) _coordinate(hex, map)],
    turns: plan.turns,
    gold: plan.gold,
    supply: plan.supply,
  );
}

RoadConstructionJobView _roadJob(
  AonwRoadConstructionJobView wire,
  MapView map,
) {
  final target = _coordinate(wire.target, map);
  final path = wire.destination == null
      ? const <MapHexCoordinate>[]
      : _roadPath(wire.path, map, target);
  final bypass = wire.bypass == null ? null : _coordinate(wire.bypass!, map);
  if (bypass != null && path.lastOrNull != bypass) {
    throw const FormatException('Invalid active bypass endpoint.');
  }
  return RoadConstructionJobView(
    destination: wire.destination,
    bypass: bypass,
    path: path,
    target: target,
    remainingTurns: _remainingTurns(wire),
    totalTurns: wire.totalTurns,
  );
}

List<MapHexCoordinate> _roadPath(
  List<AonwCoordinate> wire,
  MapView map,
  MapHexCoordinate origin,
) {
  final path = List<MapHexCoordinate>.unmodifiable(
    wire.map((hex) => _coordinate(hex, map)),
  );
  if (path.isEmpty ||
      path.first != origin ||
      path.toSet().length != path.length) {
    throw const FormatException('Invalid road path.');
  }
  for (var index = 1; index < path.length; ++index) {
    if (!oddQNeighbors(path[index - 1]).contains(path[index])) {
      throw const FormatException('Non-adjacent road steps.');
    }
  }
  return path;
}

String? _activeRoadCity(VisibleUnitView worker, PlayerMapView? player) {
  if (worker.workerJob case RoadConstructionJobView(destination: final city?)) {
    return player?.controlledCityById(city)?.name;
  }
  return null;
}

bool _showRoadHint(
  VisibleUnitView worker,
  PlayerMapView? player,
  AonwWorkerOptionsResult options,
) =>
    player != null &&
    options.roadPlans.isEmpty &&
    worker.workerJob == null &&
    worker.workerAssignment == null &&
    worker.queuedTarget == null &&
    worker.posture == VisibleUnitPosture.active &&
    worker.movementUnits > 0 &&
    player.cities
            .where((city) => city.ownerPlayerId == player.actorPlayerId)
            .take(2)
            .length ==
        2;

MoveUnitExecutionView? _roadStep(
  RoadPlanView plan,
  AonwCommandResult wire,
  MapView map,
  String unitId,
  int expectedRevision,
  int currentRevision,
) {
  if (plan.buildHexes.first == plan.path.first) {
    if (wire.evidence != null || wire.events.isNotEmpty) {
      throw const FormatException('Unexpected road movement.');
    }
    return null;
  }
  final movement = const MovementViewMapper().validateCommand(
    wire,
    map: map,
    expectedUnitId: unitId,
    expectedRevision: expectedRevision,
    currentRevision: currentRevision,
  );
  final evidence = movement.evidence;
  if (evidence == null ||
      movement.events.length != 1 ||
      evidence.steps.length != 1 ||
      plan.path.length < 2 ||
      evidence.from != plan.path.first ||
      evidence.steps.single.coordinate != plan.path[1]) {
    throw const FormatException('Road movement mismatches the confirmed plan.');
  }
  return movement;
}
