part of 'worker_view_mapper.dart';

List<RoadPlanView> _roadPlans(
  AonwWorkerOptionsResult wire,
  MapView map,
  PlayerMapView? player,
) {
  if (wire.roadPlans.isEmpty &&
      wire.repairPlans.isEmpty &&
      wire.improvementRepairPlans.isEmpty) {
    return const [];
  }
  if (player == null) throw const FormatException('Missing road recipient.');
  final cities = <String>{};
  final bypasses = <MapHexCoordinate>{};
  final origin = _coordinate(wire.coordinate, map);
  final plans = <RoadPlanView>[];
  for (final plan in wire.roadPlans) {
    final mapped = _roadPlan(plan, map, player, origin);
    final endpoint = mapped.bypass;
    final unique = endpoint == null
        ? cities.add(mapped.destination!)
        : bypasses.add(endpoint);
    if (!unique || bypasses.length > 3) {
      throw const FormatException('Invalid road destinations.');
    }
    plans.add(mapped);
  }
  plans.addAll(_repairPlans(wire, map, player, origin));
  return plans;
}

Iterable<RoadPlanView> _repairPlans(
  AonwWorkerOptionsResult wire,
  MapView map,
  PlayerMapView player,
  MapHexCoordinate origin,
) sync* {
  final endpoints = <(MapHexCoordinate, bool)>{};
  for (final plan in <AonwRepairPlan>[
    ...wire.repairPlans,
    ...wire.improvementRepairPlans,
  ]) {
    final path = _roadPath(plan.path, map, origin);
    final mapped = RoadPlanView.repair(
      path: path,
      turns: plan.turns,
      restoredCities: plan is AonwRoadRepairPlan ? plan.cities : 0,
      restoredUnits: plan is AonwRoadRepairPlan ? plan.units : 0,
      fieldRepair: plan is AonwImprovementRepairPlan
          ? _fieldRepair(plan)
          : null,
    );
    if (!player.canRepair(mapped) ||
        plan.turns != path.length - 1 ||
        !endpoints.add((path.last, mapped.fieldRepair != null)) ||
        path.any(
          (hex) => player.fog.visibilityAt(hex) != MapFogVisibilityView.visible,
        )) {
      throw const FormatException('Invalid repair route.');
    }
    yield mapped;
  }
}

FieldRepairView _fieldRepair(AonwImprovementRepairPlan plan) {
  final impact = plan.impact;
  if (!impact.repair || (plan.shortage && impact.resource == null)) {
    throw const FormatException('Invalid improvement repair forecast.');
  }
  return (
    improvement: _improvement(impact.improvement),
    food: impact.yields.food,
    production: impact.yields.production,
    gold: impact.yields.gold,
    defense: impact.yields.defense,
    resource: impact.resource == null
        ? null
        : MapResource.values.byName(impact.resource!.name),
    amountPerTurn: impact.amountPerTurn,
    shortage: plan.shortage,
  );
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
  final path = wire.destination == null && !wire.repair
      ? const <MapHexCoordinate>[]
      : _roadPath(wire.path, map, target);
  final bypass = wire.bypass == null ? null : _coordinate(wire.bypass!, map);
  if (bypass != null && path.lastOrNull != bypass) {
    throw const FormatException('Invalid active bypass endpoint.');
  }
  return RoadConstructionJobView(
    destination: wire.destination,
    repair: wire.repair,
    repairedImprovement: wire.repairedImprovement == null
        ? null
        : _improvement(wire.repairedImprovement!),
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

BypassReviewView? _bypassReview(
  AonwWorkerOptionsResult wire,
  VisibleUnitView worker,
  PlayerMapView? player,
) {
  final review = wire.bypassReview;
  final job = worker.workerJob;
  if (review == null) {
    if (job != null && wire.roadPlans.isNotEmpty) {
      throw const FormatException(
        'Construction alternatives without a review.',
      );
    }
    return null;
  }
  if (job is! RoadConstructionJobView ||
      job.bypass == null ||
      job.path.firstOrNull != worker.coordinate ||
      job.path.lastOrNull != job.bypass ||
      player?.controlledUnitById(worker.id)?.workerJob != job ||
      !_validReview(wire, review, job)) {
    throw const FormatException('Invalid review for this worker.');
  }
  return BypassReviewView(
    reason: BypassReviewReasonView.values.byName(review.reason.name),
    turns: review.turns,
    restoredUnits: review.restoredUnits,
    segments: review.segments,
  );
}

bool _validReview(
  AonwWorkerOptionsResult wire,
  AonwBypassReview review,
  RoadConstructionJobView job,
) {
  final plans = wire.roadPlans;
  if (wire.canBuildRoad ||
      plans.any((plan) => plan.bypass == null) ||
      !_validEstimate(review, job)) {
    return false;
  }
  return switch (review.reason) {
    AonwBypassReviewReason.betterRoute => plans.isNotEmpty,
    AonwBypassReviewReason.onTrack => plans.isEmpty,
    AonwBypassReviewReason.unsafe || AonwBypassReviewReason.unneeded => true,
  };
}

bool _validEstimate(AonwBypassReview review, RoadConstructionJobView job) =>
    review.turns >= 1 &&
    review.turns <= 0xffffffff &&
    review.segments >= 0 &&
    review.segments <= job.path.length &&
    review.restoredUnits >= 0 &&
    review.restoredUnits <= 4096;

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
    options.repairPlans.isEmpty &&
    options.improvementRepairPlans.isEmpty &&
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
  WorkerJobView? currentJob,
) {
  // A replacement keeps the current leg and spends no additional movement.
  if (currentJob != null && !_replacesBypass(currentJob, plan)) {
    throw const FormatException('Unexpected road replacement.');
  }
  if (currentJob != null || plan.buildHexes.first == plan.path.first) {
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
  _validateRoadStep(movement, plan);
  return movement;
}

bool _replacesBypass(WorkerJobView job, RoadPlanView plan) =>
    job is RoadConstructionJobView &&
    job.bypass != null &&
    plan.bypass != null &&
    job.target == plan.path.firstOrNull;

void _validateRoadStep(MoveUnitExecutionView movement, RoadPlanView plan) {
  final evidence = movement.evidence;
  if (evidence == null ||
      movement.events.length != 1 ||
      evidence.steps.length != 1 ||
      plan.path.length < 2 ||
      evidence.from != plan.path.first ||
      evidence.steps.single.coordinate != plan.path[1]) {
    throw const FormatException('Road movement mismatches the confirmed plan.');
  }
}
