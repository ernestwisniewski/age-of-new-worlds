import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/application/active_order_cancellation_intent.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';

import '../../../support/map_test_fixture.dart';
import 'map_unit_action_intent_fixture.dart';

PlayerMapView cancellationPlayer({
  required ActiveUnitOrderCancelCommandView command,
  required SessionStampView stamp,
  String actorPlayerId = 'preview-player',
  bool cancelled = false,
}) => PlayerMapView.preview(
  actorPlayerId: actorPlayerId,
  stamp: stamp,
  turn: 1,
  pendingAction: null,
  units: [
    _cancellationUnit(
      cancelled
          ? switch (command) {
              ActiveUnitOrderCancelCommandView.workerJobCancel =>
                ActiveUnitOrderCancelCommandView.workerAssignmentCancel,
              _ => null,
            }
          : command,
      actorPlayerId: actorPlayerId,
      id: intentUnitA,
      coordinate: (col: 0, row: 0),
    ),
    _cancellationUnit(
      command,
      actorPlayerId: actorPlayerId,
      id: intentUnitB,
      coordinate: (col: 1, row: 0),
    ),
  ],
);

VisibleUnitView _cancellationUnit(
  ActiveUnitOrderCancelCommandView? command, {
  required String actorPlayerId,
  required String id,
  required MapHexCoordinate coordinate,
}) => testVisibleUnit(
  id: id,
  ownerPlayerId: actorPlayerId,
  coordinate: coordinate,
  posture: command == ActiveUnitOrderCancelCommandView.unitCancel
      ? VisibleUnitPosture.fortified
      : VisibleUnitPosture.active,
  workerJob: command == ActiveUnitOrderCancelCommandView.workerJobCancel
      ? RoadConstructionJobView(
          target: coordinate,
          remainingTurns: 2,
          totalTurns: 3,
        )
      : null,
  workerAssignment:
      command == null || command == ActiveUnitOrderCancelCommandView.unitCancel
      ? null
      : coordinate,
);

ActiveUnitOrderView cancellationOrder(
  ActiveUnitOrderCancelCommandView command, {
  ActiveUnitOrderCancellationRejectionCodeView? blocker,
}) => ActiveUnitOrderView(
  kind: switch (command) {
    ActiveUnitOrderCancelCommandView.unitCancel =>
      ActiveUnitOrderKindView.fortification,
    ActiveUnitOrderCancelCommandView.workerJobCancel =>
      ActiveUnitOrderKindView.workerJob,
    ActiveUnitOrderCancelCommandView.workerAssignmentCancel =>
      ActiveUnitOrderKindView.workerAssignment,
  },
  cancelCommand: command,
  cancellationRejectionCode: blocker,
);

UnitActionOptionsView cancellationOptions({
  required String unitId,
  required SessionStampView stamp,
  required ActiveUnitOrderView order,
  bool genericCancel = true,
}) => UnitActionOptionsView(
  stamp: stamp,
  unitId: unitId,
  canFortify: genericCancel,
  canSkip: genericCancel,
  canCancel: genericCancel,
  canHeal: false,
  cancelRejectionCode: genericCancel
      ? null
      : UnitRoutineActionRejectionCodeView.unitDefinitionMissing,
  activeOrders: [order],
  hasCancelableOrder: true,
  movementUnits: 12,
  maximumMovementUnits: 12,
  movementUnitsPerPoint: 2,
);

final class ActiveOrderCancellationFixture {
  ActiveOrderCancellationFixture({
    required this.command,
    bool genericCancel = true,
  }) {
    // A native activity may outlive its original unit kind or definition.
    harness = UnitActionIntentFixture(workerSession: workers);
    harness.setScene(
      harness.map.scene.withPlayer(
        cancellationPlayer(
          command: command,
          stamp: harness.map.scene.player.stamp,
        ),
      ),
    );
    for (final id in [intentUnitA, intentUnitB]) {
      harness.actions.repeatedOptions[id] = cancellationOptions(
        unitId: id,
        stamp: harness.map.scene.player.stamp,
        order: cancellationOrder(command),
        genericCancel: genericCancel,
      );
    }
  }

  final ActiveUnitOrderCancelCommandView command;
  final workers = DeferredOrderWorkerSession();
  late final UnitActionIntentFixture harness;

  GameSessionReady get ready => harness.ready;
  UnitActionOptionsView get options => harness.options;
  int get commandCount =>
      workers.commands.length + harness.actions.commands.length;

  ActiveOrderCancellationIntent capture() =>
      harness.controller.captureActiveOrderCancellation(
        expectedOptions: options,
        expectedOrder: options.activeOrder!,
      )!;

  void dispatch(ActiveOrderCancellationIntent intent) =>
      harness.controller.cancelActiveOrder(intent: intent);

  PlayerMapView acceptedPlayer({required SessionStampView stamp}) =>
      cancellationPlayer(
        command: command,
        stamp: stamp,
        actorPlayerId: ready.recipient.actorPlayerId,
        cancelled: true,
      );

  void completeRejected() {
    if (command == ActiveUnitOrderCancelCommandView.unitCancel) {
      final request = harness.actions.commands.last;
      request.result.complete(
        UnitActionResultView.rejected(
          action: UnitActionKindView.cancel,
          unitId: request.unitId,
          code: UnitActionRejectionCodeView.unitBusy,
        ),
      );
    } else {
      workers.commands.last.result.complete(
        const WorkerCommandResultView.rejected(
          rejectionCode: WorkerRejectionCodeView.workerJobNotActive,
        ),
      );
    }
  }
}

final class DeferredOrderWorkerSession implements WorkerSessionPort {
  int queryCount = 0;
  final commands =
      <
        ({
          int revision,
          WorkerActionView action,
          Completer<WorkerCommandResultView> result,
        })
      >[];

  @override
  Future<WorkerOptionsView> workerOptions({
    required int expectedRevision,
    required String unitId,
  }) {
    queryCount += 1;
    throw StateError('Active-order cancellation never queries worker options.');
  }

  @override
  Future<WorkerCommandResultView> executeWorkerAction({
    required int expectedRevision,
    required WorkerActionView action,
  }) {
    final result = Completer<WorkerCommandResultView>();
    commands.add((revision: expectedRevision, action: action, result: result));
    return result.future;
  }
}
