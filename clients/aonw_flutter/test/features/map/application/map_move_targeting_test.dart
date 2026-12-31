import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/delayed_movement_session.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  _confirmationTests();

  test('only an existing cursor can stay open after spending movement', () {
    final player = testMapScene(units: [testVisibleUnit()]).player;
    final exhausted = testReachableView(availableMovementUnits: 0);
    expect(exhausted.canStartTargeting(player), isFalse);
    expect(exhausted.canRetainTargeting(player), isTrue);
    expect(exhausted.canRetainTargeting(testMapScene().player), isFalse);
  });

  test('the client leaves automatic orders alone and can wake a guard', () {
    final reachable = testReachableView();
    for (final posture in VisibleUnitPosture.values) {
      final player = testMapScene(
        units: [testVisibleUnit(posture: posture, movementUnits: 0)],
      ).player;
      final manual =
          posture == VisibleUnitPosture.active ||
          posture == VisibleUnitPosture.fortified;
      expect(reachable.canStartTargeting(player), manual, reason: posture.name);
      expect(
        reachable.canRetainTargeting(player),
        manual,
        reason: posture.name,
      );
    }
  });

  for (final canStart in [true, false]) {
    test('selection and toggling respect queued movement: $canStart', () async {
      final session = _session()
        ..reachableResult = testReachableView(hasQueuedPath: !canStart);
      final controller = await _select(session);
      expect(_interaction(controller).moveTargeting, canStart);
      expect(controller.canToggleMoveTargeting, canStart);
      if (canStart) controller.toggleMoveTargeting();
      expect(_interaction(controller).moveTargeting, isFalse);
      expect(_interaction(controller).selectedUnitId, 'preview-commander');
      controller.toggleMoveTargeting();
      expect(_interaction(controller).moveTargeting, canStart);
      expect(
        session.selectionRequestOrder.where((v) => v == 'reachable'),
        hasLength(1),
      );
    });
  }

  test(
    'standard cursor selects terrain and active cursor only hovers',
    () async {
      final session = _session();
      final controller = await _select(session);
      controller.moveMapCursor((col: 1, row: 0));
      expect(controller.hovered, (col: 1, row: 0));
      expect(_interaction(controller).selected, (col: 0, row: 0));
      expect(_interaction(controller).selectedUnitId, 'preview-commander');
      controller.toggleMoveTargeting();
      controller.moveMapCursor((col: 1, row: 0));
      expect(_interaction(controller).selected, (col: 1, row: 0));
      expect(_interaction(controller).selectedUnitId, isNull);
      expect(_interaction(controller).route, isNull);
      controller.moveMapCursor((col: 0, row: 0));
      expect(_interaction(controller).selected, (col: 0, row: 0));
      expect(_interaction(controller).selectedUnitId, isNull);
      controller.moveMapCursor((col: 99, row: 99));
      expect(_interaction(controller).selected, (col: 0, row: 0));
      expect(
        session.selectionRequestOrder.where((v) => v == 'reachable'),
        hasLength(1),
      );
      controller.select((col: 0, row: 0));
      await pumpEventQueue();
      expect(_interaction(controller).moveTargeting, isTrue);
    },
  );

  test('toggling cancels a route query and rejects its late reply', () async {
    final movement = DelayedMovementSession();
    final controller = await _select(_session(), movement: movement);
    controller.select((col: 1, row: 0));
    expect(_interaction(controller).movementPending, isTrue);
    controller.toggleMoveTargeting();
    expect(_interaction(controller).movementPending, isFalse);
    expect(_interaction(controller).moveTargeting, isFalse);
    expect(_interaction(controller).selectedUnitId, 'preview-commander');
    controller.toggleMoveTargeting();
    movement.requests.single.complete(testRoutePlanView());
    await pumpEventQueue();
    expect(_interaction(controller).moveTargeting, isTrue);
    expect(_interaction(controller).route, isNull);
  });

  test(
    'founding keeps movement disabled while preserving the founder',
    () async {
      final controller = await _select(_session());
      controller.openCityFounding();
      await pumpEventQueue();
      expect(_interaction(controller).moveTargeting, isFalse);
      expect(controller.canToggleMoveTargeting, isFalse);
      controller.toggleMoveTargeting();
      expect(_interaction(controller).city?.founderUnitId, 'preview-commander');
      controller.cancelInteraction();
      expect(_interaction(controller).selectedUnitId, 'preview-commander');
      expect(_interaction(controller).moveTargeting, isFalse);
      expect(controller.canToggleMoveTargeting, isTrue);
    },
  );

  for (final canRetain in [true, false]) {
    test('accepted movement checks the refreshed queue: $canRetain', () async {
      final movement = _Movement();
      final controller = await _select(_session(), movement: movement);
      await _move(controller);
      expect(movement.revisions, [0, 1]);
      expect(_interaction(controller).selectedUnitId, 'preview-commander');
      expect(_interaction(controller).selected, (col: 1, row: 0));
      expect(_interaction(controller).moveTargeting, isFalse);
      movement.refresh.complete(
        testReachableView(
          revision: 1,
          hasQueuedPath: !canRetain,
          availableMovementUnits: 0,
        ),
      );
      await pumpEventQueue();
      expect(_interaction(controller).moveTargeting, canRetain);
      expect(_interaction(controller).actionDeck?.unitId, 'preview-commander');
      expect(_interaction(controller).unitLogistics?.options, isNotNull);
      if (canRetain) controller.toggleMoveTargeting();
      expect(controller.canToggleMoveTargeting, isFalse);
      controller.toggleMoveTargeting();
      expect(_interaction(controller).moveTargeting, isFalse);
    });
  }

  test('a submitted movement command cannot be toggled or cancelled', () async {
    final movement = _Movement();
    final controller = await _select(_session(), movement: movement);
    controller.select((col: 1, row: 0));
    await pumpEventQueue();
    controller.confirmMove();
    final pending = controller.state;
    expect(controller.canToggleMoveTargeting, isFalse);
    controller.toggleMoveTargeting();
    controller.cancelInteraction();
    expect(controller.state, same(pending));
    await pumpEventQueue();
    movement.refresh.complete(testReachableView(revision: 1));
    await pumpEventQueue();
    expect(_interaction(controller).moveTargeting, isTrue);
  });

  test('a late movement refresh cannot restore a cleared selection', () async {
    final movement = _Movement();
    final controller = await _select(_session(), movement: movement);
    await _move(controller);
    controller.cancelInteraction();
    movement.refresh.complete(testReachableView(revision: 1));
    await pumpEventQueue();
    expect(_interaction(controller).selectedUnitId, isNull);
    expect(_interaction(controller).reachable, isNull);
    expect(_interaction(controller).moveTargeting, isFalse);
  });

  test('a stale movement response cannot enable targeting', () async {
    final movement = _Movement();
    final controller = await _select(_session(), movement: movement);
    await _move(controller);
    movement.refresh.complete(testReachableView());
    await pumpEventQueue();
    expect(_interaction(controller).reachable, isNull);
    expect(_interaction(controller).moveTargeting, isFalse);
    expect(controller.canToggleMoveTargeting, isFalse);
  });

  test(
    'movement refresh adopts a resync without restoring targeting',
    () async {
      final movement = _Movement();
      final controller = await _select(_session(), movement: movement);
      await _move(controller);
      final player = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 2),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit(coordinate: (col: 1, row: 0))],
      );
      movement.refresh.completeError(
        MovementSessionException(
          code: 'recipient_resynchronized',
          message: 'Projection resynchronized.',
          resyncedPlayer: player,
        ),
      );
      await pumpEventQueue();
      expect((controller.state as GameSessionReady).recipient, same(player));
      expect(_interaction(controller).moveTargeting, isFalse);
      expect(controller.canToggleMoveTargeting, isFalse);
    },
  );

  test('a late refresh cannot replace a new founding mode', () async {
    final movement = _Movement();
    final controller = await _select(_session(), movement: movement);
    await _move(controller);
    controller.openCityFounding();
    await pumpEventQueue();
    movement.refresh.complete(testReachableView(revision: 1));
    await pumpEventQueue();
    expect(_interaction(controller).city?.founderUnitId, 'preview-commander');
    expect(_interaction(controller).moveTargeting, isFalse);
  });

  test(
    'recipient changes invalidate targeting and cleared geometry ends it',
    () {
      final scene = testMapScene(units: [testVisibleUnit()]);
      final active = GameSessionReady.initial(scene).withInteraction(
        MapInteractionState(
          selectedUnitId: 'preview-commander',
          reachable: testReachableView(),
          moveTargeting: true,
        ),
      );
      expect(
        active.withRecipient(scene.player).interaction.moveTargeting,
        isTrue,
      );
      final changed = PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(stateDigest: 'd' * 64),
        turn: 1,
        pendingAction: null,
        units: scene.player.units,
      );
      expect(active.withRecipient(changed).interaction.moveTargeting, isFalse);
      expect(
        active.interaction.copyWith(clearReachable: true).moveTargeting,
        isFalse,
      );
      expect(
        active.interaction.copyWith(clearSelectedUnit: true).moveTargeting,
        isFalse,
      );
    },
  );
}

void _confirmationTests() {
  const target = (col: 1, row: 0);

  test(
    'a route belongs to active targeting on the controlled unit and map',
    () {
      final unit = testVisibleUnit();
      final player = testMapScene(units: [unit]).player;
      final route = testRoutePlanView(unitId: unit.id, target: target);
      final preview = MapInteractionState(
        selected: target,
        selectedUnitId: unit.id,
        moveTargeting: true,
        route: route,
      );
      expect(preview.currentRouteFor(player), same(route));
      final inactive = preview.copyWith(moveTargeting: false);
      expect(inactive.currentRouteFor(player), isNull);
      final foreign = testMapScene(
        units: [testVisibleUnit(ownerPlayerId: 'rival')],
      ).player;
      expect(preview.currentRouteFor(foreign), isNull);
      final otherMap = testMapScene(contentHash: 'd' * 64, units: [unit]);
      expect(preview.currentRouteFor(otherMap.player), isNull);
    },
  );

  test(
    'a rejected move needs a new preview before direct confirmation',
    () async {
      final movement = _Movement(rejectFirstMove: true);
      final controller = await _select(_session(), movement: movement);
      expect(controller.canConfirmMove, isFalse);
      controller.select(target);
      await pumpEventQueue();
      expect(controller.canConfirmMove, isTrue);
      controller.confirmMove();
      expect(controller.canConfirmMove, isFalse);
      controller.confirmMove();
      await pumpEventQueue();

      final rejected = controller.state;
      expect(movement.commands, [target]);
      expect(_interaction(controller).route?.target, target);
      expect(
        _interaction(controller).movementError?.rejectionCode,
        CommandRejectionCodeView.moveTargetOccupied,
      );
      expect(controller.canConfirmMove, isFalse);
      controller.confirmMove();
      await pumpEventQueue();
      expect(controller.state, same(rejected));
      expect(movement.commands, [target]);

      controller.select(target);
      expect(controller.canConfirmMove, isFalse);
      controller.confirmMove();
      await pumpEventQueue();
      expect(movement.previews, [target, target]);
      expect(movement.commands, [target]);
      expect(_interaction(controller).movementError, isNull);
      expect(controller.canConfirmMove, isTrue);

      controller.confirmMove();
      await pumpEventQueue();
      movement.refresh.complete(testReachableView(revision: 1));
      await pumpEventQueue();
      expect(movement.commands, [target, target]);
      expect(controller.canConfirmMove, isFalse);
      expect(_interaction(controller).route, isNull);
      final ready = controller.state as GameSessionReady;
      expect(ready.recipient.units.single.coordinate, target);
      expect(ready.recipient.stamp.revision, 1);
    },
  );

  for (final (reason, route) in [
    ('another unit', testRoutePlanView(unitId: 'other-unit')),
    ('another target', testRoutePlanView(target: (col: 2, row: 0))),
    ('another revision', _routeWithStamp(testSessionStamp(revision: 1))),
    (
      'another state digest',
      _routeWithStamp(testSessionStamp(stateDigest: 'd' * 64)),
    ),
  ]) {
    test('a preview for $reason cannot move the selected unit', () async {
      final movement = DelayedMovementSession();
      final controller = await _select(_session(), movement: movement);
      controller.select(target);
      movement.requests.single.complete(route);
      await pumpEventQueue();
      final before = controller.state;
      expect(controller.canConfirmMove, isFalse);
      controller.confirmMove();
      await pumpEventQueue();
      expect(controller.state, same(before));

      controller.select(target);
      expect(movement.requests, hasLength(2));
      movement.requests.last.complete(testRoutePlanView());
      await pumpEventQueue();
      expect(controller.canConfirmMove, isTrue);
    });
  }
}

RoutePlanView _routeWithStamp(SessionStampView stamp) {
  final route = testRoutePlanView();
  return RoutePlanView(
    stamp: stamp,
    unitId: route.unitId,
    target: route.target,
    destination: route.destination,
    totalCostUnits: route.totalCostUnits,
    availableMovementUnits: route.availableMovementUnits,
    remainingMovementUnits: route.remainingMovementUnits,
    estimatedTurns: route.estimatedTurns,
    stepTurns: route.stepTurns,
    steps: route.steps,
    roadStepIndices: route.roadStepIndices,
  );
}

FakeGameSession _session() => FakeGameSession.success(
  testMapScene(units: [testVisibleUnit()]),
  reachableResult: testReachableView(),
  cityFoundingOptionsResult: testCityFoundingOptionsView(),
);

Future<MapCoordinator> _select(
  FakeGameSession session, {
  MovementSessionPort? movement,
}) async {
  final controller = MapCoordinator(
    capabilities: testGameSessionCapabilities(session, movement: movement),
  );
  addTearDown(controller.dispose);
  await controller.load();
  controller.selectUnit('preview-commander');
  await pumpEventQueue();
  return controller;
}

MapInteractionState _interaction(MapCoordinator controller) =>
    (controller.state as GameSessionReady).interaction;

Future<void> _move(MapCoordinator controller) async {
  controller.select((col: 1, row: 0));
  await pumpEventQueue();
  controller.confirmMove();
  await pumpEventQueue();
}

final class _Movement implements MovementSessionPort {
  _Movement({this.rejectFirstMove = false});

  final bool rejectFirstMove;
  final previews = <MapHexCoordinate>[];
  final commands = <MapHexCoordinate>[];
  final revisions = <int>[];
  final refresh = Completer<ReachableView>();
  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async {
    revisions.add(expectedRevision);
    return revisions.length == 1 ? testReachableView() : refresh.future;
  }

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    previews.add(target);
    return testRoutePlanView(unitId: unitId, target: target);
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    commands.add(target);
    if (rejectFirstMove && commands.length == 1) {
      return const MoveUnitResultView.rejected(
        code: CommandRejectionCodeView.moveTargetOccupied,
      );
    }
    return MoveUnitResultView.accepted(
      player: PlayerMapView.preview(
        actorPlayerId: 'preview-player',
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        pendingAction: null,
        units: [testVisibleUnit(coordinate: target, movementUnits: 0)],
      ),
      execution: testMoveUnitExecutionView(),
    );
  }
}
