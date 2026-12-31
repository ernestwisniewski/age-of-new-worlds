import 'dart:async';

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

const _origin = (col: 0, row: 0);
const _stop = (col: 1, row: 0);
const _first = (col: 2, row: 0);
const _second = (col: 2, row: 1);
const _blocked = (col: 3, row: 1);

void main() {
  test('compares valid probes and publishes only the winner', () async {
    final h = await _Search.start((target) async {
      if (target == _blocked) throw _noPath;
      return _route(target, cost: target == _first ? 12 : 10);
    });
    final previews = <MapHexCoordinate?>[];
    final subscription = h.controller.changes.listen((state) {
      if (state is GameSessionReady) {
        previews.add(state.interaction.route?.target);
      }
    });
    addTearDown(subscription.cancel);
    expect(
      await h.search([_first, _blocked, _second]),
      WithdrawalRouteResult.previewed,
    );
    expect(h.queries, [_first, _blocked, _second]);
    expect(previews, [_second]);
    expect(h.controller.canConfirmMove, isTrue);
    final selection = h.ready.interaction;
    expect(selection.withdrawalSuggested, isTrue);
    expect(selection.copyWith().withdrawalSuggested, isTrue);
    for (final change in [
      selection.copyWith(clearRoute: true),
      selection.copyWith(moveTargeting: false),
      selection.copyWith(selected: _first),
      selection.copyWith(route: _route(_first)),
      selection.copyWith(selectedUnitId: 'another'),
      selection.copyWith(clearSelectedUnit: true),
      selection.copyWith(
        movementError: const MapMovementFailure(
          MapMovementFailureViewCode.requestFailed,
        ),
      ),
    ]) {
      expect(change.withdrawalSuggested, isFalse);
    }
    expect(await h.search([_first]), WithdrawalRouteResult.cancelled);
    h.controller.cancelInteraction();
    expect(h.ready.interaction.selected, _origin);
    expect(h.ready.interaction.withdrawalSuggested, isFalse);
  });

  test(
    'probes at most eight unique vacant destinations outside this turn',
    () async {
      final h = await _Search.start((target) async => throw _noPath);
      final before = h.ready.interaction;
      expect(
        await h.search([
          _origin,
          _stop,
          (col: -1, row: 0),
          _first,
          _first,
          for (var col = 2; col < 12; col++) (col: col, row: 0),
        ]),
        WithdrawalRouteResult.unavailable,
      );
      expect(h.queries, [
        for (var col = 2; col < 10; col++) (col: col, row: 0),
      ]);
      expect(h.ready.interaction, same(before));
    },
  );

  test(
    'skips one-turn routes and adjacent stops at occupied targets',
    () async {
      final h = await _Search.start(
        (target) async => target == _first
            ? testRoutePlanView(target: target)
            : _route(target, destination: _first),
      );
      expect(
        await h.search([_first, _second]),
        WithdrawalRouteResult.unavailable,
      );
      expect(h.ready.interaction.route, isNull);
    },
  );

  test(
    'hidden targets are never queried, hidden steps are never recommended',
    () async {
      final h = await _Search.start(
        (target) async => _route(target),
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [_origin, _stop, _first],
          visibleHexes: const [_origin, _first],
        ),
      );
      expect(
        await h.search([_first, _second]),
        WithdrawalRouteResult.unavailable,
      );
      expect(h.queries, [_first]);
      expect(h.ready.interaction.route, isNull);
    },
  );

  test(
    'retargeting interrupts a search and duplicate taps never enqueue probes',
    () async {
      final gate = Completer<RoutePlanView>();
      final h = await _Search.start(
        (target) async =>
            target == _first ? gate.future : testRoutePlanView(target: target),
      );
      final pending = h.search([_first, _second]);
      expect(await h.search([_second]), WithdrawalRouteResult.cancelled);
      expect(h.queries, [_first]);
      h.controller.select(_stop);
      await pumpEventQueue();
      gate.complete(_route(_first));
      expect(await pending, WithdrawalRouteResult.cancelled);
      expect(h.queries, [_first, _stop]);
      expect(h.ready.interaction.route?.target, _stop);
      expect(h.ready.interaction.withdrawalSuggested, isFalse);
    },
  );

  test(
    'cancellation discards an earlier candidate and stops further probes',
    () async {
      final gate = Completer<RoutePlanView>();
      final h = await _Search.start(
        (target) async => target == _first ? _route(target) : gate.future,
      );
      final pending = h.search([_first, _second, _blocked]);
      await pumpEventQueue();
      expect(h.ready.interaction.route, isNull);
      h.controller.cancelInteraction();
      gate.complete(_route(_second));
      expect(await pending, WithdrawalRouteResult.cancelled);
      expect(h.queries, [_first, _second]);
      expect(h.ready.interaction.moveTargeting, isFalse);
      expect(h.ready.interaction.route, isNull);
    },
  );

  for (final (label, route) in [
    ('wrong unit', _route(_second, unit: 'other')),
    ('wrong target', _route(_first)),
    (
      'stale digest',
      _route(_second, stamp: testSessionStamp(stateDigest: 'd' * 64)),
    ),
    ('missing timing', _route(_second, turns: [1, 2])),
    ('misordered timing', _route(_second, turns: [1, 3, 2])),
    ('transport failure', null),
  ]) {
    test(
      'aborts on $label without publishing a partial recommendation',
      () async {
        final h = await _Search.start((target) async {
          if (target == _first) return _route(target);
          if (route == null) {
            throw const MovementSessionException(code: 'offline', message: '');
          }
          return route;
        });
        expect(
          await h.search([_first, _second, _blocked]),
          WithdrawalRouteResult.failed,
        );
        expect(h.queries, [_first, _second]);
        expect(h.ready.interaction.route, isNull);
        expect(h.ready.interaction.movementError, isNull);
      },
    );
  }

  test(
    'resynchronization invalidates targeting and discards all candidates',
    () async {
      final player = targetFeedbackPlayer(
        testMapScene(units: [testVisibleUnit()]).player,
        stamp: testSessionStamp(revision: 1),
      );
      final h = await _Search.start((target) async {
        throw MovementSessionException(
          code: 'recipient_resynchronized',
          message: '',
          resyncedPlayer: player,
        );
      });
      expect(await h.search([_first, _second]), WithdrawalRouteResult.failed);
      expect(h.queries, [_first]);
      expect(h.ready.recipient, same(player));
      expect(h.ready.interaction.route, isNull);
      expect(h.ready.interaction.moveTargeting, isFalse);
    },
  );
}

const _noPath = MovementSessionException(
  code: 'move_path_not_found',
  message: '',
);

RoutePlanView _route(
  MapHexCoordinate target, {
  MapHexCoordinate? destination,
  String unit = 'preview-commander',
  int cost = 12,
  SessionStampView? stamp,
  List<int> turns = const [1, 1, 2],
}) => RoutePlanView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unit,
  target: target,
  destination: destination ?? target,
  totalCostUnits: cost,
  availableMovementUnits: 4,
  remainingMovementUnits: 0,
  estimatedTurns: 2,
  stepTurns: turns,
  roadStepIndices: const [],
  steps: [
    const MovementStepView(
      coordinate: _origin,
      enterCostUnits: 0,
      cumulativeCostUnits: 0,
    ),
    const MovementStepView(
      coordinate: _stop,
      enterCostUnits: 4,
      cumulativeCostUnits: 4,
    ),
    MovementStepView(
      coordinate: destination ?? target,
      enterCostUnits: cost - 4,
      cumulativeCostUnits: cost,
    ),
  ],
);

final class _Search implements MovementSessionPort {
  _Search(this.answer);

  final Future<RoutePlanView> Function(MapHexCoordinate) answer;
  final queries = <MapHexCoordinate>[];
  late final MapCoordinator controller;
  GameSessionReady get ready => controller.state as GameSessionReady;

  static Future<_Search> start(
    Future<RoutePlanView> Function(MapHexCoordinate) answer, {
    MapFogView? fog,
  }) async {
    final scene = testMapScene(
      cols: 12,
      units: [testVisibleUnit(movementUnits: 4)],
    );
    final session = FakeGameSession.success(
      scene.withPlayer(targetFeedbackPlayer(scene.player, fog: fog)),
    );
    final h = _Search(answer);
    h.controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session, movement: h),
    );
    addTearDown(h.controller.dispose);
    await h.controller.load();
    h.controller.selectUnit('preview-commander');
    await pumpEventQueue();
    return h;
  }

  Future<WithdrawalRouteResult> search(List<MapHexCoordinate> targets) =>
      controller.previewWithdrawalRoute(
        ready,
        targets,
        (a, b) => a.totalCostUnits.compareTo(b.totalCostUnits),
      );

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(availableMovementUnits: 4);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) {
    queries.add(target);
    return answer(target);
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) => throw StateError('A withdrawal search cannot order a move.');
}
