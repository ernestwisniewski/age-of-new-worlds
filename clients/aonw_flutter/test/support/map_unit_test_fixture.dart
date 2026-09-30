part of 'map_test_fixture.dart';

VisibleUnitView testVisibleUnit({
  bool canOfferCityFounding = false,
  bool canExcavateArtifact = false,
  bool canStoreArtifact = false,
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

UnitActionOptionsView testUnitActionOptions({
  String unitId = 'preview-commander',
  SessionStampView? stamp,
  bool enabled = true,
  int movementUnits = 12,
  bool isTurnSkipped = false,
  bool hasCancelableOrder = false,
  UnitAttackOptionsView? attack,
}) => UnitActionOptionsView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  canFortify: enabled,
  canSkip: enabled,
  canCancel: enabled,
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
