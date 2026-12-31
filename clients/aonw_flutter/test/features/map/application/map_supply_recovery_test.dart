import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';

const _unit = 'guard';
const _start = (col: 0, row: 1);
const _stop = (col: 1, row: 1);
const _destination = (col: 2, row: 1);

void main() {
  test(
    'confirmation guards only the reviewed return, even after a double tap',
    () async {
      final probe = await _Probe.open(() async => _route());
      expect(await probe.preview(probe.ready), SupplyRecoveryResult.previewed);
      final selection = probe.ready.interaction;
      expect(selection.returningToSupply, isTrue);
      expect(selection.copyWith().returningToSupply, isTrue);
      expect(probe.orders, isEmpty);
      probe.controller.confirmMove();
      probe.controller.confirmMove();
      await pumpEventQueue();
      expect(probe.orders, [(0, _unit, _destination, true)]);
      // The test transport rejects the order. Reconfirming cannot silently
      // submit an ordinary unguarded move instead.
      expect(probe.controller.canConfirmMove, isFalse);
      probe.controller.confirmMove();
      await pumpEventQueue();
      expect(probe.orders, hasLength(1));
    },
  );

  test(
    'a manual preview of the same destination does not inherit the guard',
    () async {
      final route = _route();
      final probe = await _Probe.open(() async => route);
      expect(await probe.preview(probe.ready), SupplyRecoveryResult.previewed);
      probe.controller.cancelInteraction();
      expect(probe.ready.interaction.returningToSupply, isFalse);
      probe.controller.toggleMoveTargeting();
      probe.controller.select(_destination);
      await pumpEventQueue();
      expect(probe.ready.interaction.route, same(route));
      expect(probe.ready.interaction.returningToSupply, isFalse);
      probe.controller.select(_destination);
      await pumpEventQueue();
      expect(probe.orders, [(0, _unit, _destination, false)]);
    },
  );

  test('a different target replaces the guard before the new order', () async {
    final probe = await _Probe.open(() async => _route());
    expect(await probe.preview(probe.ready), SupplyRecoveryResult.previewed);
    probe.controller.select(_stop);
    await pumpEventQueue();
    expect(probe.ready.interaction.returningToSupply, isFalse);
    probe.controller.confirmMove();
    await pumpEventQueue();
    expect(probe.orders, [(0, _unit, _stop, false)]);
  });

  test(
    'a second tap cannot duplicate or confirm a pending supply preview',
    () async {
      final gate = Completer<RoutePlanView>();
      final probe = await _Probe.open(() => gate.future);
      final expected = probe.ready;
      final first = probe.preview(expected);
      final second = probe.preview(expected);
      await pumpEventQueue();
      expect(probe.queries, [(0, _unit, _destination)]);
      expect(probe.ready.interaction.route, isNull);
      final route = _route();
      gate.complete(route);
      expect(await first, SupplyRecoveryResult.previewed);
      expect(await second, SupplyRecoveryResult.cancelled);
      expect(probe.ready.interaction.selected, _destination);
      expect(
        probe.ready.interaction.currentRouteFor(probe.ready.recipient),
        same(route),
      );
      expect(probe.ready.interaction.withdrawalSuggested, isFalse);
      expect(probe.controller.canConfirmMove, isTrue);
      expect(await probe.preview(expected), SupplyRecoveryResult.cancelled);
      expect(probe.queries, hasLength(1));
      probe.controller.cancelInteraction();
      expect(probe.ready.interaction.selected, _start);
      expect(probe.ready.interaction.route, isNull);
      expect(probe.controller.canConfirmMove, isFalse);
    },
  );

  test(
    'deselecting and reselecting the same unit invalidates an in-flight reply',
    () async {
      final gate = Completer<RoutePlanView>();
      final probe = await _Probe.open(() => gate.future);
      final expected = probe.ready;
      final pending = probe.preview(expected);
      await pumpEventQueue();
      probe.controller.select(null);
      await pumpEventQueue();
      probe.controller.selectUnit(_unit);
      await pumpEventQueue();
      final selected = probe.ready.interaction;
      expect(selected.selectedUnitId, _unit);
      expect(await probe.preview(expected), SupplyRecoveryResult.cancelled);
      gate.complete(_route());
      expect(await pending, SupplyRecoveryResult.cancelled);
      expect(probe.ready.interaction, same(selected));
      expect(probe.ready.interaction.route, isNull);
      expect(probe.queries, hasLength(1));
    },
  );

  test(
    'a pending proposal cannot replace the player’s new manual target',
    () async {
      final gate = Completer<RoutePlanView>();
      final probe = await _Probe.open(() => gate.future);
      final pending = probe.preview(probe.ready);
      await pumpEventQueue();
      probe.controller.select(_stop);
      await pumpEventQueue();
      expect(probe.ready.interaction.route?.target, _stop);
      gate.complete(_route());
      expect(await pending, SupplyRecoveryResult.cancelled);
      expect(probe.ready.interaction.route?.target, _stop);
      expect(probe.queries, [(0, _unit, _destination), (0, _unit, _stop)]);
    },
  );

  test(
    'a dismissed preview ignores its late response and allows a new attempt',
    () async {
      final gate = Completer<RoutePlanView>();
      final probe = await _Probe.open(() => gate.future);
      var active = true;
      final pending = probe.controller.previewSupplyRecovery(
        probe.ready,
        active: () => active,
      );
      await pumpEventQueue();
      active = false;
      gate.complete(_route());
      expect(await pending, SupplyRecoveryResult.cancelled);
      expect(probe.ready.interaction.route, isNull);
      expect(await probe.preview(probe.ready), SupplyRecoveryResult.previewed);
      expect(probe.queries, hasLength(2));
    },
  );

  for (final (label, route) in [
    ('different intermediate hex', _route(stop: (col: 1, row: 0))),
    ('different cost', _route(cost: 10)),
    ('different arrival turn', _route(turns: 1)),
    (
      'different recipient digest',
      _route(stamp: testSessionStamp(stateDigest: 'c' * 64)),
    ),
    ('different unit', _route(unitId: 'other')),
    ('route is no longer available', null),
  ]) {
    test(
      'rejects a changed proposal with $label and lets the player retry',
      () async {
        var stale = true;
        final probe = await _Probe.open(() async {
          if (!stale) return _route();
          if (route == null) {
            throw const MovementSessionException(
              code: 'move_path_not_found',
              message: '',
            );
          }
          return route;
        });
        expect(await probe.preview(probe.ready), SupplyRecoveryResult.failed);
        expect(probe.ready.interaction.route, isNull);
        expect(probe.ready.interaction.selected, _start);
        expect(probe.controller.canConfirmMove, isFalse);
        stale = false;
        expect(
          await probe.preview(probe.ready),
          SupplyRecoveryResult.previewed,
        );
        expect(probe.queries, hasLength(2));
      },
    );
  }

  for (final (label, queued, movement, order) in [
    ('queued order', true, 4, null),
    ('exhausted movement', false, 0, null),
    ('automatic exploration', false, 4, ActiveUnitOrderKindView.autoExplore),
  ]) {
    test(
      'blocks a stale suggestion after $label without a route query',
      () async {
        final probe = await _Probe.open(
          () async => _route(),
          queued: queued,
          movement: movement,
          order: order,
        );
        expect(
          await probe.preview(probe.ready),
          SupplyRecoveryResult.cancelled,
        );
        expect(probe.queries, isEmpty);
        expect(probe.ready.interaction.route, isNull);
      },
    );
  }
}

RoutePlanView _route({
  MapHexCoordinate stop = _stop,
  int cost = 8,
  int turns = 2,
  String unitId = _unit,
  SessionStampView? stamp,
}) => RoutePlanView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  target: _destination,
  destination: _destination,
  totalCostUnits: cost,
  availableMovementUnits: 4,
  remainingMovementUnits: 0,
  estimatedTurns: turns,
  stepTurns: [1, 1, turns],
  roadStepIndices: const [],
  steps: [
    const MovementStepView(
      coordinate: _start,
      enterCostUnits: 0,
      cumulativeCostUnits: 0,
    ),
    MovementStepView(
      coordinate: stop,
      enterCostUnits: 4,
      cumulativeCostUnits: 4,
    ),
    MovementStepView(
      coordinate: _destination,
      enterCostUnits: cost - 4,
      cumulativeCostUnits: cost,
    ),
  ],
);

final class _Probe implements MovementSessionPort {
  _Probe(this.answer, this.queued, this.movement);

  final Future<RoutePlanView> Function() answer;
  final bool queued;
  final int movement;
  final queries = <(int, String, MapHexCoordinate)>[];
  final orders = <(int, String, MapHexCoordinate, bool)>[];
  late final MapCoordinator controller;

  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<SupplyRecoveryResult> preview(GameSessionReady expected) =>
      controller.previewSupplyRecovery(expected);

  static Future<_Probe> open(
    Future<RoutePlanView> Function() answer, {
    bool queued = false,
    int movement = 4,
    ActiveUnitOrderKindView? order,
  }) async {
    final probe = _Probe(answer, queued, movement);
    final unit = VisibleUnitView(
      id: _unit,
      name: 'Guard',
      ownerPlayerId: 'preview-player',
      kind: VisibleUnitKind.warrior,
      coordinate: _start,
      movementUnits: movement,
      posture: VisibleUnitPosture.active,
      hitPoints: 3,
      maximumHitPoints: 8,
      needsArmySupply: true,
      queuedTarget: queued ? _stop : null,
    );
    final session = FakeGameSession.success(
      testMapScene(cols: 5, rows: 3, units: [unit]),
      unitActionOptionsResult: _options(movement, order),
    );
    probe.controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session, movement: probe),
    );
    addTearDown(probe.controller.dispose);
    await probe.controller.load();
    probe.controller.selectUnit(_unit);
    await pumpEventQueue();
    expect(
      probe.ready.interaction.actionDeck?.options?.supplyMap?.recovery,
      isNotNull,
    );
    return probe;
  }

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(
    unitId: unitId,
    availableMovementUnits: movement,
    hasQueuedPath: queued,
    tiles: const [
      ReachableTileView(
        coordinate: _stop,
        costUnits: 4,
        exhaustsMovement: true,
      ),
    ],
  );

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    queries.add((expectedRevision, unitId, target));
    if (target == _stop) {
      return testRoutePlanView(origin: _start, unitId: unitId, target: target);
    }
    return answer();
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    orders.add((expectedRevision, unitId, target, returnToSupply));
    return const MoveUnitResultView.rejected(
      code: CommandRejectionCodeView.movePathNotFound,
    );
  }
}

UnitActionOptionsView _options(int movement, ActiveUnitOrderKindView? order) =>
    UnitActionOptionsView(
      stamp: testSessionStamp(),
      unitId: _unit,
      canFortify: true,
      canSkip: true,
      canCancel: false,
      canHeal: false,
      movementUnits: movement,
      movementUnitsPerPoint: 2,
      activeOrders: [
        if (order != null)
          ActiveUnitOrderView(
            kind: order,
            cancelCommand: ActiveUnitOrderCancelCommandView.unitCancel,
            cancellationRejectionCode: null,
          ),
      ],
      supply: const ArmySupplyView(
        status: ArmySupplyStatusView.outOfRange,
        source: null,
        distance: null,
        range: null,
        recoveryPerTurn: 1,
      ),
      supplyMap: ArmySupplyMapView(
        city: const {_destination},
        road: const {},
        path: const [],
        blockades: const {},
        threatened: const {},
        recovery: ArmySupplyRecoveryView(
          path: const [_start, _stop, _destination],
          totalCostUnits: 8,
          estimatedTurns: 2,
          recoveryPerTurn: 2,
        ),
      ),
    );
