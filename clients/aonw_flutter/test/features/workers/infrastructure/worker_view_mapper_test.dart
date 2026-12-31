import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/infrastructure/worker_view_mapper.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  const mapper = WorkerViewMapper();

  test('binds a road preview to its known city and to the worker origin', () {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    const start = AonwCoordinate(col: 0, row: 0);
    const next = AonwCoordinate(col: 1, row: 0);
    WorkerOptionsView options({
      bool owned = true,
      MapFogView? fog,
      AonwCoordinate step = next,
      List<AonwRoadPlan> bypasses = const [],
    }) {
      final player = testMapScene(
        units: [unit],
        cities: [
          testCityView(
            id: 'target',
            name: 'Roma',
            center: (col: 2, row: 0),
            ownerPlayerId: owned ? unit.ownerPlayerId : 'someone-else',
            owned: owned,
          ),
        ],
      ).player;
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
          roadPlans: [
            AonwRoadPlan(
              destination: 'target',
              path: [start, step],
              buildHexes: [step],
              turns: 2,
              gold: 3,
              supply: 4,
            ),
            ...bypasses,
          ],
        ),
        map: testMapScene().map,
        recipient: targetFeedbackPlayer(player, fog: fog),
        worker: unit,
        expectedRevision: 0,
      );
    }

    final plan = options().roadPlans.single;
    expect(plan.destinationName, 'Roma');
    expect((plan.turns, plan.gold, plan.supply), (2, 3, 4));
    expect(plan.path, [(col: 0, row: 0), (col: 1, row: 0)]);
    expect(() => options(owned: false), throwsFormatException);
    expect(
      () => options(step: const AonwCoordinate(col: 2, row: 1)),
      throwsFormatException,
    );
    expect(
      () => options(step: const AonwCoordinate(col: -1, row: 0)),
      throwsFormatException,
    );
    final job =
        mapper.job(
              const AonwRoadConstructionJobView(
                target: next,
                remainingTurns: 1,
                totalTurns: 2,
                destination: 'target',
                path: [next],
              ),
              testMapScene().map,
            )
            as RoadConstructionJobView;
    expect(job.destination, plan.destination);
    expect(job.path, plan.buildHexes);
    const endpoint = AonwCoordinate(col: 0, row: 1);
    final bypass = AonwRoadPlan(
      destination: 'target',
      path: [start, endpoint],
      buildHexes: [endpoint],
      bypass: endpoint,
      restoredUnits: 1,
      turns: 3,
      gold: 0,
      supply: 0,
    );
    final plans = options(bypasses: [bypass]).roadPlans;
    expect(plans.first.bypass, isNull);
    expect(plans.last.destination, plans.first.destination);
    expect(plans.last.bypass, (col: 0, row: 1));
    expect(plans.last.restoredUnits, 1);
    expect(() => options(bypasses: [bypass, bypass]), throwsFormatException);
    final fog = MapFogView(
      enabled: true,
      visibleHexes: const [(col: 0, row: 0), (col: 2, row: 0)],
      discoveredHexes: const [(col: 1, row: 0), (col: 0, row: 1)],
    );
    // Ordinary roads can use surveyed land. A bypass needs current sight.
    expect(options(fog: fog).roadPlans.single.bypass, isNull);
    expect(() => options(fog: fog, bypasses: [bypass]), throwsFormatException);
    final active =
        mapper.job(
              const AonwRoadConstructionJobView(
                target: start,
                remainingTurns: 1,
                totalTurns: 2,
                destination: 'target',
                path: [start, endpoint],
                bypass: endpoint,
              ),
              testMapScene().map,
            )
            as RoadConstructionJobView;
    expect(active.bypass, plans.last.bypass);
  });

  test('accepts only the first authorized road step on dispatch', () {
    const start = AonwCoordinate(col: 0, row: 0);
    const next = AonwCoordinate(col: 1, row: 0);
    const id = 'preview-commander';
    final plan = RoadPlanView(
      destination: 'east',
      destinationName: 'East',
      path: const [(col: 0, row: 0), (col: 1, row: 0)],
      buildHexes: const [(col: 1, row: 0)],
      turns: 2,
      gold: 2,
      supply: 2,
    );
    WorkerCommandProjection command(AonwCoordinate to, {String actor = id}) =>
        mapper.command(
          AonwCommandResult(
            stamp: _stamp(revision: 1),
            outcome: const AonwCommandAccepted(),
            events: [AonwUnitMovedEvent(unitId: actor, from: start, to: to)],
            evidence: AonwUnitMovementEvidence(
              unitId: actor,
              from: start,
              steps: [
                AonwMovementStep(
                  coordinate: to,
                  enterCostUnits: 2,
                  cumulativeCostUnits: 2,
                ),
              ],
            ),
            viewPatch: _patch(toRevision: 1),
          ),
          map: testMapScene().map,
          action: BuildRoadActionView(unitId: id, plan: plan),
          expectedRevision: 0,
          currentRevision: 0,
        );
    expect(command(next).movement!.events.single.to, plan.path.last);
    expect(() => command(next, actor: 'foreign'), throwsFormatException);
    expect(
      () => command(const AonwCoordinate(col: 1, row: 1)),
      throwsFormatException,
    );
  });

  test('maps complete engine-owned options and bounded planner metrics', () {
    final worker = testVisibleUnit(kind: VisibleUnitKind.worker);
    final options = mapper.options(
      AonwWorkerOptionsResult(
        stamp: _stamp(),
        unitId: worker.id,
        coordinate: const AonwCoordinate(col: 0, row: 0),
        improvements: const [
          AonwWorkerImprovementOption(
            improvement: AonwFieldImprovementKind.farm,
            buildTurns: 3,
            yieldDelta: AonwYieldValue(
              food: 2,
              production: -1,
              gold: 0,
              defense: 0,
            ),
            recommended: true,
          ),
        ],
        blockedImprovements: const [
          AonwWorkerBlockedImprovement(
            improvement: AonwFieldImprovementKind.riverFarm,
            reason: AonwWorkerImprovementBlock.requiresRiver,
          ),
        ],
        canAssign: false,
        canBuildRoad: true,
        roadBuildTurns: 2,
        roadRejectionCode: null,
        automation: _wireAutomation,
      ),
      map: testMapScene().map,
      worker: worker,
      expectedRevision: 0,
    );

    expect(options.improvements.single.improvement, FieldImprovementKind.farm);
    expect(options.improvements.single.recommended, isTrue);
    expect(options.improvements.single.yieldDelta!.food, 2);
    expect(options.improvements.single.yieldDelta!.production, -1);
    expect(
      options.blockedImprovements.single.reason,
      WorkerImprovementBlockView.requiresRiver,
    );
    expect(options.canBuildRoad, isTrue);
    expect(options.roadBuildTurns, 2);
    expect(options.roadRejectionCode, isNull);
    expect(options.automation?.target, (col: 1, row: 0));
    expect(options.automation?.metrics.tilesExamined, 3);
    expect(options.automation?.metrics.legalityEvaluations, 57);
    expect(options.automation?.metrics.routesPlanned, 2);
  });

  test('validates automation evidence against the displayed exact option', () {
    final option = _viewAutomation();
    final action = AutomateWorkerActionView(
      unitId: 'preview-commander',
      option: option,
    );
    final mapped = mapper.command(
      _acceptedAutomation(),
      map: testMapScene().map,
      action: action,
      expectedRevision: 0,
      currentRevision: 0,
    );

    expect(mapped.automation?.option.target, option.target);
    expect(mapped.automation?.moved, isFalse);
    expect(
      () => mapper.command(
        _acceptedAutomation(),
        map: testMapScene().map,
        action: AutomateWorkerActionView(
          unitId: action.unitId,
          option: WorkerAutomationOptionView(
            target: option.target,
            action: option.action,
            movementCostUnits: 4,
            metrics: option.metrics,
          ),
        ),
        expectedRevision: 0,
        currentRevision: 0,
      ),
      throwsFormatException,
    );
  });

  test('fails closed on stale identity and unrelated rejection', () {
    final worker = testVisibleUnit(kind: VisibleUnitKind.worker);
    expect(
      () => mapper.options(
        AonwWorkerOptionsResult(
          stamp: _stamp(revision: 1),
          unitId: worker.id,
          coordinate: const AonwCoordinate(col: 0, row: 0),
          improvements: const [],
          blockedImprovements: const [],
          canAssign: false,
          canBuildRoad: false,
          roadBuildTurns: null,
          roadRejectionCode: AonwCommandRejectionCode.roadConstructionCity,
          automation: null,
        ),
        map: testMapScene().map,
        worker: worker,
        expectedRevision: 0,
      ),
      throwsFormatException,
    );
    expect(
      () => mapper.command(
        _rejected(AonwCommandRejectionCode.cityNotFound),
        map: testMapScene().map,
        action: const BuildRoadActionView(unitId: 'preview-commander'),
        expectedRevision: 0,
        currentRevision: 0,
      ),
      throwsFormatException,
    );
  });
}

const _wireAutomation = AonwWorkerAutomationOption(
  target: AonwCoordinate(col: 1, row: 0),
  action: AonwWorkerImproveAction(improvement: AonwFieldImprovementKind.farm),
  movementCostUnits: 2,
  metrics: AonwWorkerAutomationMetrics(
    tilesExamined: 3,
    legalityEvaluations: 57,
    routesPlanned: 2,
  ),
);

WorkerAutomationOptionView _viewAutomation() =>
    const WorkerAutomationOptionView(
      target: (col: 1, row: 0),
      action: ImproveWorkerAutomationActionView(
        improvement: FieldImprovementKind.farm,
      ),
      movementCostUnits: 2,
      metrics: WorkerAutomationMetricsView(
        tilesExamined: 3,
        legalityEvaluations: 57,
        routesPlanned: 2,
      ),
    );

AonwCommandResult _acceptedAutomation() => AonwCommandResult(
  stamp: _stamp(revision: 1),
  outcome: const AonwCommandAccepted(),
  events: const [],
  evidence: const AonwWorkerAutomationEvidence(
    unitId: 'preview-commander',
    option: _wireAutomation,
    movement: null,
  ),
  viewPatch: _patch(toRevision: 1),
);

AonwCommandResult _rejected(AonwCommandRejectionCode code) => AonwCommandResult(
  stamp: _stamp(),
  outcome: AonwCommandRejected(code),
  events: const [],
  evidence: null,
  viewPatch: _patch(),
);

AonwSessionStamp _stamp({int revision = 0}) => AonwSessionStamp(
  revision: revision,
  stateDigest: 'b' * 64,
  mapHash: 'a' * 64,
  rulesetHash: 'c' * 64,
);

AonwPlayerViewPatch _patch({int toRevision = 0}) => AonwPlayerViewPatch(
  fromRevision: 0,
  toRevision: toRevision,
  turn: 1,
  turnMode: AonwTurnMode.sequential,
  turnLifecycle: null,
  outcome: null,
  upsertedUnits: const [],
  removedUnitIds: const [],
  upsertedCities: const [],
  removedCityIds: const [],
  upsertedArtifacts: const [],
  removedArtifactIds: const [],
  upsertedFieldImprovements: const [],
  removedFieldImprovementCoordinates: const [],
  upsertedRoads: const [],
  removedRoadCoordinates: const [],
  pendingAction: null,
  cityFoundingDraft: null,
  diplomacy: null,
);
