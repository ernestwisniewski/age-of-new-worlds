import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/research/application/research_session_port.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  test('research refreshes a retained worker before another order', () async {
    final h = _Fixture();
    await h.select();
    h.workers.reply(0);
    await pumpEventQueue();
    expect(h.worker?.options?.roadBuildTurns, 3);
    final frames = <WorkerState?>[];
    final subscription = h.controller.changes.listen((state) {
      if (state is GameSessionReady && state.recipient.stamp.revision == 1) {
        frames.add(state.interaction.worker);
      }
    });
    addTearDown(subscription.cancel);
    h.controller.selectTechnology(TechnologyIdView.mining);
    await pumpEventQueue();
    expect(h.workers.revisions, [0, 1]);
    expect(frames, isNotEmpty);
    expect(frames.every((w) => w!.loading && w.options == null), isTrue);
    h.controller.executeWorkerAction(_road);
    expect(h.workers.orders, isEmpty);
    h.workers.reply(1);
    await pumpEventQueue();
    expect(h.worker?.options?.roadBuildTurns, 2);
    h.controller.executeWorkerAction(_road);
    await pumpEventQueue();
    expect(h.workers.orders, [1]);
    expect(h.workers.revisions, [0, 1, 2]);
    h.workers.reply(2);
    await pumpEventQueue();
    expect(h.worker?.options?.stamp.revision, 2);
  });

  test('a move requests the new tile once', () async {
    final h = _Fixture();
    await h.select();
    h.workers.reply(0);
    await pumpEventQueue();
    h.controller.select(_destination);
    await pumpEventQueue();
    h.controller.confirmMove();
    await pumpEventQueue();
    expect(h.workers.revisions, [0, 1]);
    h.workers.reply(1, moved: true);
    await pumpEventQueue();
    expect(h.worker?.options?.coordinate, _destination);
  });

  for (final change in ['actor', 'hidden', 'discovered', 'removed']) {
    test('a $change recipient cannot retain a worker query', () async {
      final h = _Fixture(change: change);
      await h.select();
      h.workers.reply(0);
      await pumpEventQueue();
      h.controller.selectTechnology(TechnologyIdView.mining);
      await pumpEventQueue();
      expect(h.worker, isNull);
      expect(h.workers.revisions, [0]);
      h.controller.executeWorkerAction(_road);
      expect(h.workers.orders, isEmpty);
    });
  }

  for (final failure in [false, true]) {
    test(
      'a late response cannot replace the next session (error $failure)',
      () async {
        final h = _Fixture();
        await h.select();
        await h.select();
        expect(h.workers.revisions, [0, 0]);
        if (failure) {
          h.workers.pending.first.completeError(
            const WorkerSessionException(code: 'expired', message: 'Expired'),
          );
        } else {
          h.workers.reply(0);
        }
        await pumpEventQueue();
        expect(h.worker?.loading, isTrue);
        expect(h.worker?.options, isNull);
        expect(h.worker?.failure, isNull);
        h.workers.reply(1);
        await pumpEventQueue();
        expect(h.worker?.options?.roadBuildTurns, 3);
      },
    );
  }

  test('a response for another tile cannot enable the road button', () async {
    final h = _Fixture();
    await h.select();
    h.workers.reply(0, moved: true);
    await pumpEventQueue();
    expect(h.worker?.options, isNull);
    expect(h.worker?.failure?.code, WorkerFailureCode.responseIncompatible);
    h.controller.executeWorkerAction(_road);
    expect(h.workers.orders, isEmpty);
  });
}

const _road = BuildRoadActionView(unitId: 'worker');
const _origin = (col: 0, row: 0);
const _destination = (col: 1, row: 0);
final _unit = testVisibleUnit(id: 'worker', kind: VisibleUnitKind.worker);
final _scene = testMapScene(units: [_unit]);

final class _Fixture {
  _Fixture({String? change}) {
    final revised = targetFeedbackPlayer(
      change == 'removed' ? testMapScene().player : _scene.player,
      actorPlayerId: change == 'actor' ? 'other' : null,
      stamp: testSessionStamp(revision: 1),
      fog: change == 'hidden' || change == 'discovered'
          ? MapFogView(
              enabled: true,
              discoveredHexes: change == 'discovered'
                  ? const [_origin]
                  : const [],
              visibleHexes: const [],
            )
          : null,
    );
    final moved = testMapScene(
      units: [
        testVisibleUnit(
          id: 'worker',
          kind: VisibleUnitKind.worker,
          coordinate: _destination,
        ),
      ],
    );
    final session = FakeGameSession.success(
      _scene,
      reachableResult: testReachableView(unitId: 'worker'),
      routeResult: testRoutePlanView(unitId: 'worker'),
      moveResult: MoveUnitResultView.accepted(
        player: targetFeedbackPlayer(
          moved.player,
          stamp: testSessionStamp(revision: 1),
        ),
        execution: testMoveUnitExecutionView(unitId: 'worker'),
      ),
      researchResult: ResearchCommandResultView.accepted(player: revised),
    );
    controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session, workers: workers),
    );
    addTearDown(controller.dispose);
  }

  late final MapCoordinator controller;
  final workers = _Workers();
  WorkerState? get worker =>
      (controller.state as GameSessionReady).interaction.worker;

  Future<void> select() async {
    await controller.load();
    controller.selectUnit('worker');
    await pumpEventQueue();
  }
}

final class _Workers implements WorkerSessionPort {
  final revisions = <int>[];
  final orders = <int>[];
  final pending = <Completer<WorkerOptionsView>>[];

  @override
  Future<WorkerOptionsView> workerOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    revisions.add(expectedRevision);
    pending.add(Completer<WorkerOptionsView>());
    return pending.last.future;
  }

  void reply(int index, {bool moved = false}) {
    final revision = revisions[index];
    pending[index].complete(
      WorkerOptionsView(
        stamp: testSessionStamp(revision: revision),
        unitId: 'worker',
        coordinate: moved ? _destination : _origin,
        improvements: const [],
        canAssign: false,
        canBuildRoad: true,
        roadBuildTurns: 3 - revision,
        automation: null,
      ),
    );
  }

  @override
  Future<WorkerCommandResultView> executeWorkerAction({
    required int expectedRevision,
    required WorkerActionView action,
  }) async {
    orders.add(expectedRevision);
    return WorkerCommandResultView.accepted(
      player: targetFeedbackPlayer(
        _scene.player,
        stamp: testSessionStamp(revision: expectedRevision + 1),
      ),
      automation: null,
    );
  }
}
