part of 'map_test_fixture.dart';

mixin FakeUnitActionSessionFixture {
  MapScene? get scene;
  UnitActionResultView? get unitActionResult;
  UnitActionSessionException? get unitActionFailure;
  UnitActionOptionsView? get unitActionOptionsResult;

  var unitActionCalls = 0;
  var unitActionOptionsCalls = 0;
  int? lastUnitActionOptionsRevision;
  String? lastUnitActionOptionsUnitId;
  UnitActionKindView? lastUnitAction;
  int? lastUnitActionExpectedRevision;
  String? lastUnitActionUnitId;

  Future<UnitActionOptionsView> unitActionOptions({
    required int expectedRevision,
    required String unitId,
  }) async {
    unitActionOptionsCalls += 1;
    lastUnitActionOptionsRevision = expectedRevision;
    lastUnitActionOptionsUnitId = unitId;
    final stamp = scene?.player.stamp ?? testSessionStamp();
    return unitActionOptionsResult ??
        testUnitActionOptions(
          unitId: unitId,
          stamp: SessionStampView(
            revision: expectedRevision,
            stateDigest: stamp.stateDigest,
            mapHash: stamp.mapHash,
            rulesetHash: stamp.rulesetHash,
          ),
          enabled: false,
          movementUnits:
              scene?.player.controlledUnitById(unitId)?.movementUnits ?? 0,
        );
  }

  Future<UnitActionResultView> executeUnitAction({
    required int expectedRevision,
    required String unitId,
    required UnitActionKindView action,
  }) async {
    unitActionCalls += 1;
    lastUnitAction = action;
    lastUnitActionExpectedRevision = expectedRevision;
    lastUnitActionUnitId = unitId;
    final error = unitActionFailure;
    if (error != null) throw error;
    return unitActionResult ?? (throw StateError('No unit action fixture.'));
  }
}
