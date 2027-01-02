part of 'map_test_fixture.dart';

VisibleUnitView testVisibleUnit({
  bool canOfferCityFounding = false,
  bool canExcavateArtifact = false,
  bool canStoreArtifact = false,
  bool needsArmySupply = false,
  BypassStopView? bypassStop,
  BypassStopView? repairStop,
  BypassStopView? improvementRepairStop,
  SupplyReturnStopView? supplyReturnStop,
  String id = 'preview-commander',
  String ownerPlayerId = 'preview-player',
  MapHexCoordinate coordinate = (col: 0, row: 0),
  int movementUnits = 12,
  String name = 'Commander',
  List<VisibleArmyTroopView> army = const [],
  VisibleUnitKind kind = VisibleUnitKind.commander,
  VisibleUnitPosture posture = VisibleUnitPosture.active,
  int? hitPoints,
  int? maximumHitPoints,
  int workerBuildCharges = 0,
  WorkerJobView? workerJob,
  MapHexCoordinate? workerAssignment,
  String? carriedArtifactId,
  String? excavatingArtifactId,
  int? cityFoundingRemainingTurns,
  List<MapHexCoordinate> threatenedHexes = const [],
}) => VisibleUnitView(
  canOfferCityFounding: canOfferCityFounding,
  canExcavateArtifact: canExcavateArtifact,
  canStoreArtifact: canStoreArtifact,
  needsArmySupply: needsArmySupply,
  bypassStop: bypassStop,
  repairStop: repairStop,
  improvementRepairStop: improvementRepairStop,
  supplyReturnStop: supplyReturnStop,
  id: id,
  ownerPlayerId: ownerPlayerId,
  kind: kind,
  name: name,
  army: army,
  coordinate: coordinate,
  movementUnits: movementUnits,
  posture: posture,
  hitPoints: hitPoints,
  maximumHitPoints: maximumHitPoints,
  workerBuildCharges: workerBuildCharges,
  workerJob: workerJob,
  workerAssignment: workerAssignment,
  carriedArtifactId: carriedArtifactId,
  excavatingArtifactId: excavatingArtifactId,
  cityFoundingRemainingTurns: cityFoundingRemainingTurns,
  threatenedHexes: threatenedHexes,
);

ImprovementImpactView? testImprovementImpact(UnitActionKindView? action) =>
    action != null && action.affectsImprovement
    ? ImprovementImpactView(
        action: action,
        improvement: FieldImprovementKind.mine,
        yields: const YieldValueView(
          food: 0,
          production: 1,
          gold: 0,
          defense: 0,
        ),
      )
    : null;

UnitActionOptionsView testUnitActionOptions({
  String unitId = 'preview-commander',
  SessionStampView? stamp,
  bool enabled = true,
  UnitActionKindView? roadAction,
  ImprovementImpactView? improvementImpact,
  ({int cities, int units}) roadImpact = (cities: 2, units: 3),
  bool canHeal = false,
  ActiveUnitOrderView? activeOrder,
  QueuedUnitMoveView? queuedMove,
  int movementUnits = 12,
  bool isTurnSkipped = false,
  bool hasCancelableOrder = false,
  UnitAttackOptionsView? attack,
}) => UnitActionOptionsView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  canFortify: enabled,
  roadAction: enabled ? roadAction : null,
  improvementImpact: enabled ? improvementImpact : null,
  roadImpact: enabled && roadAction != null ? roadImpact : null,
  canSkip: enabled,
  canCancel: enabled,
  canHeal: canHeal,
  activeOrders: [?activeOrder],
  queuedMove: queuedMove,
  fortifyRejectionCode: enabled
      ? null
      : UnitRoutineActionRejectionCodeView.unitNotControlled,
  skipRejectionCode: enabled
      ? null
      : UnitRoutineActionRejectionCodeView.unitNotControlled,
  cancelRejectionCode: enabled
      ? null
      : UnitRoutineActionRejectionCodeView.unitNotControlled,
  isTurnSkipped: isTurnSkipped,
  hasCancelableOrder: hasCancelableOrder,
  movementUnits: movementUnits,
  maximumMovementUnits: 12,
  movementUnitsPerPoint: 2,
  attack: attack ?? const UnitAttackOptionsView.unavailable(),
);
