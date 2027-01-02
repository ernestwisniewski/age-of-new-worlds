import '../../workers/read_model/worker_view.dart';
import 'map_view.dart';
import 'stored_unit_route_view.dart';

enum VisibleUnitKind {
  commander,
  warrior,
  archer,
  settler,
  worker,
  merchant,
  scout,
  spearman,
  cavalry,
  catapult,
  heavyInfantry,
  fieldCannon,
  rifleman,
  tank,
  scoutShip,
  warship,
  reconPlane,
}

enum VisibleUnitPosture { active, fortified, autoExploring, autoWorking }

enum BypassStopReasonView {
  lostSight,
  occupied,
  blockade,
  enemyRange,
  anchorLost,
  routeUnavailable,
  displaced,
}

final class BypassStopView {
  const BypassStopView({required this.reason, required this.endpoint});

  final BypassStopReasonView reason;
  final MapHexCoordinate endpoint;
}

enum SupplyReturnStopView {
  lostSight,
  occupied,
  blockade,
  threatenedRoad,
  enemyRange,
  supplyLost,
  routeUnavailable,
}

final class VisibleUnitView {
  final BypassStopView? bypassStop;
  final BypassStopView? repairStop;
  final BypassStopView? improvementRepairStop;
  final SupplyReturnStopView? supplyReturnStop;
  final bool hasArmySupply;
  final bool needsArmySupply;
  final bool canOfferCityFounding;
  final bool canExcavateArtifact;
  final bool canStoreArtifact;

  VisibleUnitView({
    this.hasArmySupply = false,
    this.needsArmySupply = false,
    this.supplyReturnStop,
    this.bypassStop,
    this.repairStop,
    this.improvementRepairStop,
    this.canOfferCityFounding = false,
    this.canExcavateArtifact = false,
    this.canStoreArtifact = false,

    required this.id,
    required this.ownerPlayerId,
    required this.kind,
    required this.name,
    required this.coordinate,
    required this.movementUnits,
    required this.posture,
    this.hitPoints,
    this.maximumHitPoints,
    List<VisibleArmyTroopView> army = const [],
    MapHexCoordinate? queuedTarget,
    this.queuedRoute,
    this.merchantRoute,
    String? merchantRouteDestinationCityId,
    this.workerBuildCharges = 0,
    this.workerJob,
    this.workerAssignment,
    this.cityFoundingRemainingTurns,
    this.carriedArtifactId,
    this.excavatingArtifactId,
    List<MapHexCoordinate> threatenedHexes = const [],
  }) : _queuedTarget = queuedTarget,
       _merchantRouteDestinationCityId = merchantRouteDestinationCityId,
       army = List.unmodifiable(army),
       threatenedHexes = List.unmodifiable(threatenedHexes);

  final String id;
  final String ownerPlayerId;
  final VisibleUnitKind kind;
  final String name;
  final MapHexCoordinate coordinate;
  final int movementUnits;
  final VisibleUnitPosture posture;
  final int? hitPoints;
  final int? maximumHitPoints;
  final List<VisibleArmyTroopView> army;
  final StoredUnitRouteView? queuedRoute;
  final StoredUnitRouteView? merchantRoute;
  final MapHexCoordinate? _queuedTarget;
  final String? _merchantRouteDestinationCityId;
  MapHexCoordinate? get queuedTarget => queuedRoute?.target ?? _queuedTarget;
  String? get merchantRouteDestinationCityId =>
      merchantRoute?.destinationCityId ?? _merchantRouteDestinationCityId;
  final int workerBuildCharges;
  final WorkerJobView? workerJob;
  final MapHexCoordinate? workerAssignment;
  final int? cityFoundingRemainingTurns;
  final String? carriedArtifactId;
  final String? excavatingArtifactId;
  final List<MapHexCoordinate> threatenedHexes;
}

final class VisibleArmyTroopView {
  const VisibleArmyTroopView({required this.kind, required this.count});

  final String kind;
  final int count;
}
