import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/map_road_plan.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

void main() {
  test(
    'previews locally, permits changing the destination and clears the order on cancel',
    () async {
      final (controller, session) = await _open();
      final ready = controller.state as GameSessionReady;
      final options = _worker(controller).options!;
      final first = options.roadPlans.first;
      final last = options.roadPlans.last;
      controller.executeWorkerAction(_confirm(first));
      controller.executeWorkerAction(_preview(_plan('east')));
      expect(_worker(controller).previewedRoad, isNull);
      controller.executeWorkerAction(_preview(first));
      expect(_worker(controller).previewedRoad, same(first));
      expect(_worker(controller).actionsOpen, isTrue);
      controller.executeWorkerAction(_preview(last));
      expect(_worker(controller).previewedRoad, same(last));
      controller.executeWorkerAction(_confirm(first));
      controller.executeWorkerAction(
        BuildRoadActionView(unitId: options.unitId),
      );
      expect(session.workerCommandCalls, 0);
      controller.cancelInteraction();
      expect(_worker(controller).previewedRoad, isNull);
      expect(_worker(controller).actionsOpen, isFalse);
      controller.executeWorkerAction(_confirm(last));
      expect(session.workerCommandCalls, 0);
      expect(
        (controller.state as GameSessionReady).recipient,
        same(ready.recipient),
      );
    },
  );

  test(
    'a city order cannot replace a previewed bypass sharing its anchor',
    () async {
      final bypass = _bypass();
      final (controller, session) = await _open(bypass: bypass);
      final city = _worker(controller).options!.roadPlans.first;
      controller.executeWorkerAction(_preview(bypass));
      final ready = controller.state as GameSessionReady;
      expect(
        selectedRoadPlan(ready.interaction, ready.recipient)?.route,
        bypass.path,
      );
      controller.executeWorkerAction(_confirm(city));
      expect(session.workerCommandCalls, 0);
      controller.executeWorkerAction(_confirm(bypass));
      await pumpEventQueue();
      expect(session.workerCommandCalls, 1);
      expect(
        (session.lastWorkerAction as BuildRoadActionView).plan,
        same(bypass),
      );
    },
  );

  test(
    'a replacement requires the reviewed option and a fresh confirmation',
    () async {
      final bypass = _bypass();
      const job = RoadConstructionJobView(
        target: (col: 0, row: 0),
        remainingTurns: 1,
        totalTurns: 1,
        destination: 'east',
        path: [(col: 0, row: 0), (col: 0, row: 1), (col: 1, row: 0)],
        bypass: (col: 1, row: 0),
      );
      final (controller, session) = await _open(
        bypass: bypass,
        job: job,
        review: const BypassReviewView(
          reason: BypassReviewReasonView.betterRoute,
          turns: 4,
          segments: 2,
          restoredUnits: 1,
        ),
      );
      final options = _worker(controller).options!;
      // Even malformed options cannot enable ordinary road orders during a bypass.
      controller.executeWorkerAction(
        BuildRoadActionView(unitId: options.unitId),
      );
      controller.executeWorkerAction(_preview(options.roadPlans.first));
      controller.executeWorkerAction(_preview(_bypass()));
      controller.executeWorkerAction(_confirm(bypass));
      expect(_worker(controller).previewedRoad, isNull);
      controller.executeWorkerAction(_preview(bypass));
      expect(_worker(controller).previewedRoad, same(bypass));
      controller.executeWorkerAction(_confirm(_bypass()));
      expect(session.workerCommandCalls, 0);
      controller.cancelInteraction();
      final ready = controller.state as GameSessionReady;
      expect(
        selectedRoadPlan(ready.interaction, ready.recipient)?.route,
        job.path,
      );
      controller.executeWorkerAction(_confirm(bypass));
      expect(session.workerCommandCalls, 0);

      final (stale, _) = await _open(bypass: bypass, job: job);
      stale.executeWorkerAction(_preview(bypass));
      expect(_worker(stale).previewedRoad, isNull);
    },
  );

  test('one confirmation authorizes only the current option', () async {
    final (controller, session) = await _open();
    final plan = _worker(
      controller,
    ).options!.roadPlans.singleWhere((plan) => plan.destination == 'east');
    controller.executeWorkerAction(_preview(plan));
    final confirm = _confirm(plan);
    controller.executeWorkerAction(confirm);
    controller.executeWorkerAction(confirm);
    await pumpEventQueue();
    expect(session.workerCommandCalls, 1);
    expect(session.lastWorkerExpectedRevision, 0);
    expect(session.lastWorkerAction, same(confirm));
    expect(_worker(controller).previewedRoad, isNull);
    expect(_worker(controller).actionsOpen, isFalse);
    final interaction = (controller.state as GameSessionReady).interaction;
    expect(interaction.selected, (col: 1, row: 0));
  });
}

RoadPlanView _bypass() => RoadPlanView(
  destination: 'east',
  destinationName: 'EAST',
  path: const [(col: 0, row: 0), (col: 1, row: 0)],
  buildHexes: const [(col: 1, row: 0)],
  bypass: (col: 1, row: 0),
  restoredUnits: 1,
  turns: 2,
  gold: 0,
  supply: 0,
);

WorkerState _worker(MapPresentationController controller) =>
    (controller.state as GameSessionReady).interaction.worker!;

PreviewRoadPlanActionView _preview(RoadPlanView plan) =>
    PreviewRoadPlanActionView(unitId: 'preview-commander', plan: plan);
BuildRoadActionView _confirm(RoadPlanView plan) =>
    BuildRoadActionView(unitId: 'preview-commander', plan: plan);

RoadPlanView _plan(String city) => RoadPlanView(
  destination: city,
  destinationName: city.toUpperCase(),
  path: const [(col: 0, row: 0), (col: 1, row: 0)],
  buildHexes: const [(col: 1, row: 0)],
  turns: 2,
  gold: 2,
  supply: 2,
);

Future<(MapPresentationController, FakeGameSession)> _open({
  RoadPlanView? bypass,
  RoadConstructionJobView? job,
  BypassReviewView? review,
}) async {
  final worker = testVisibleUnit(kind: VisibleUnitKind.worker, workerJob: job);
  final cities = [
    testCityView(id: 'east', center: (col: 2, row: 0)),
    testCityView(id: 'south', center: (col: 2, row: 1)),
  ];
  final session = FakeGameSession.success(
    testMapScene(units: [worker], cities: cities),
    reachableResult: testReachableView(unitId: worker.id),
    workerOptionsResult: WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: worker.id,
      coordinate: worker.coordinate,
      bypassReview: review,
      roadPlans: [_plan('east'), _plan('south'), ?bypass],
      improvements: const [],
      canAssign: false,
      canBuildRoad: true,
      automation: null,
    ),
    workerResult: WorkerCommandResultView.accepted(
      player: PlayerMapView.preview(
        actorPlayerId: worker.ownerPlayerId,
        pendingAction: null,
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        cities: cities,
        units: [
          testVisibleUnit(
            kind: VisibleUnitKind.worker,
            coordinate: (col: 1, row: 0),
          ),
        ],
      ),
      automation: null,
    ),
  );
  final controller = MapPresentationController(
    capabilities: testGameSessionCapabilities(session),
  );
  addTearDown(controller.dispose);
  await controller.load();
  controller.selectUnit(worker.id);
  await pumpEventQueue();
  return (controller, session);
}
