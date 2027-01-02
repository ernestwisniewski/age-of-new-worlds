part of 'worker_view_mapper_test.dart';

void _repairMapper(WorkerViewMapper mapper) {
  test('repair offers require visible paths and a damaged local endpoint', () {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    const start = AonwCoordinate(col: 0, row: 0);
    const next = AonwCoordinate(col: 1, row: 0);
    final offer = AonwRoadRepairPlan(
      path: const [start, next],
      turns: 1,
      cities: 2,
      units: 3,
    );
    WorkerOptionsView options({
      bool owned = true,
      MapFogView? fog,
      bool repeated = false,
    }) {
      final scene = testMapScene(
        units: [unit],
        roads: [
          RoadView(
            coordinate: (col: 1, row: 0),
            condition: TransportConditionView.pillaged,
            ownedDamage: owned,
          ),
        ],
      );
      return mapper.options(
        AonwWorkerOptionsResult(
          stamp: _stamp(),
          unitId: unit.id,
          coordinate: start,
          improvements: const [],
          blockedImprovements: const [],
          canAssign: false,
          canBuildRoad: false,
          roadBuildTurns: null,
          roadRejectionCode: null,
          automation: null,
          repairPlans: [offer, if (repeated) offer],
        ),
        map: scene.map,
        recipient: targetFeedbackPlayer(scene.player, fog: fog),
        worker: unit,
        expectedRevision: 0,
      );
    }

    final plan = options().roadPlans.single;
    expect(plan.destination, isNull);
    expect(plan.bypass, isNull);
    expect(plan.repair, (col: 1, row: 0));
    expect(plan.buildHexes, [plan.repair]);
    expect((plan.turns, plan.restoredCities, plan.restoredUnits), (1, 2, 3));
    expect(() => options(owned: false), throwsFormatException);
    expect(() => options(repeated: true), throwsFormatException);
    expect(
      () => options(
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [(col: 0, row: 0)],
          discoveredHexes: const [(col: 1, row: 0)],
        ),
      ),
      throwsFormatException,
    );
    final job =
        mapper.job(
              const AonwRoadConstructionJobView(
                target: next,
                remainingTurns: 1,
                totalTurns: 1,
                repair: true,
                path: [next],
              ),
              testMapScene().map,
            )
            as RoadConstructionJobView;
    expect(job.repair, isTrue);
    expect(job.path, plan.buildHexes);
  });
}
