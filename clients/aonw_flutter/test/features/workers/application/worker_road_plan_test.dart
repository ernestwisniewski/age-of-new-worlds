import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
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

Future<(MapPresentationController, FakeGameSession)> _open() async {
  final worker = testVisibleUnit(kind: VisibleUnitKind.worker);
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
      roadPlans: [_plan('east'), _plan('south')],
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
