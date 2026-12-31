import 'dart:async';

import 'package:aonw_flutter/features/logistics/application/unit_logistics_session_port.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../../support/stored_route_test_fixture.dart';

const _unitId = 'preview-commander';
const _origin = (col: 2, row: 2);
const _target = (col: 2, row: 3);
const _other = (col: 2, row: 4);

void main() {
  test(
    'an exhausted unit can replace a route with one confirmed move',
    () async {
      final h = await _Harness.start();
      final before = h.ready;
      final options = (await h.probe())!;
      expect(options.logistics.movementUnitsPerPoint, 2);
      final route = options.routes.single;
      expect(route.stepTurns, [1, 2]);
      expect(h.ready.interaction, same(before.interaction));
      expect(h.ready.recipient, same(before.recipient));
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.moves, isEmpty);

      expect(await h.confirm(options, _route(_target)), isFalse);
      expect(
        await h.controller.confirmRouteChange(
          options,
          route: route,
          cityId: 'city',
        ),
        isFalse,
      );
      expect(h.moves, isEmpty);
      final accepted = h.confirm(options, route);
      expect(await h.confirm(options, route), isFalse);
      expect(await accepted, isTrue);
      expect(h.moves, [(0, _unitId, _target)]);
      expect(h.ready.recipient.stamp.revision, 1);
      expect(h.ready.interaction.selectedUnitId, _unitId);
      expect(h.ready.interaction.movementPending, isFalse);
      expect(await h.confirm(options, route), isFalse);
      expect(h.session.logisticsCommandCalls, 0);
    },
  );

  test(
    'keeps same-turn options, skips blocked paths and limits distinct targets',
    () async {
      final h = await _Harness.start(
        scene: _scene(movement: 12),
        answer: (target) async {
          if (target == _other) {
            throw const MovementSessionException(
              code: 'move_path_not_found',
              message: '',
            );
          }
          return testRoutePlanView(origin: _origin, target: target);
        },
      );
      final candidates = [
        for (var col = 3; col < 15; col++) (col: col, row: 1),
      ];
      final options = (await h.probe(
        targets: [
          _origin,
          (col: -1, row: 2),
          _other,
          _target,
          _target,
          ...candidates,
        ],
      ))!;
      expect(h.queries, [_other, _target, ...candidates.take(6)]);
      expect(options.routes.first.estimatedTurns, 1);
      expect(options.routes.map((plan) => plan.target), [
        _target,
        ...candidates.take(6),
      ]);
      expect(() => options.routes.clear(), throwsUnsupportedError);
      expect(h.moves, isEmpty);
    },
  );

  test('no hidden target or path is offered', () async {
    final scene = storedRouteScene();
    final player = targetFeedbackPlayer(
      scene.player,
      fog: MapFogView(
        enabled: true,
        discoveredHexes: const [_origin, _target, _other],
        visibleHexes: const [_origin, _other],
      ),
    );
    final h = await _Harness.start(
      scene: scene.withPlayer(player),
      answer: (target) async => _route(target, via: _target),
    );
    final options = await h.probe(targets: [_target, _other]);
    expect(h.queries, [_other]);
    expect(options!.routes, isEmpty);
    expect(h.moves, isEmpty);
  });

  test(
    'an inactive review stops outstanding reads and cannot publish partial routes',
    () async {
      var active = false;
      final gate = Completer<RoutePlanView>();
      final h = await _Harness.start(answer: (_) => gate.future);
      expect(await h.probe(active: () => active), isNull);
      expect(h.session.logisticsOptionCalls, 0);
      active = true;
      final pending = h.probe(targets: [_target, _other], active: () => active);
      await pumpEventQueue();
      active = false;
      gate.complete(_route(_target));
      expect(await pending, isNull);
      expect(h.queries, [_target]);
      expect(h.ready.interaction.selected, isNull);
      expect(h.moves, isEmpty);
    },
  );

  test('a cancelled review stops before the first movement query', () async {
    var active = true;
    final h = await _Harness.start();
    final pending = h.probe(active: () => active);
    active = false;
    expect(await pending, isNull);
    expect(h.session.logisticsOptionCalls, 1);
    expect(h.queries, isEmpty);
  });

  test(
    'stale, malformed and failed reads never return a partial offer',
    () async {
      for (final route in [
        _route(_other, stamp: testSessionStamp(revision: 1)),
        _route(_other, turns: [1, 3]),
        _route(_target),
        null,
      ]) {
        final h = await _Harness.start(
          answer: (target) async {
            if (target == _target) return _route(target);
            return route ??
                (throw const MovementSessionException(
                  code: 'offline',
                  message: '',
                ));
          },
        );
        expect(await h.probe(targets: [_target, _other]), isNull);
        expect(h.moves, isEmpty);
        expect(h.ready.interaction.selected, isNull);
      }
    },
  );

  test(
    'stale logistics or a foreign order cannot start a movement query',
    () async {
      final stale = await _Harness.start(
        logistics: testEmptyUnitLogisticsOptions(unitId: _unitId, revision: 1),
      );
      expect(await stale.probe(), isNull);
      expect(stale.queries, isEmpty);
      final foreign = await _Harness.start(
        scene: storedRouteScene(owner: 'opponent'),
      );
      expect(await foreign.probe(), isNull);
      expect(foreign.session.logisticsOptionCalls, 0);
      final failed = await _Harness.start(
        failure: const UnitLogisticsSessionException(
          code: 'offline',
          message: '',
        ),
      );
      expect(await failed.probe(), isNull);
      expect(failed.queries, isEmpty);
    },
  );

  test(
    'replacement is bound to the exact session, selection and latest probe',
    () async {
      final h = await _Harness.start();
      final first = (await h.probe())!;
      final second = (await h.probe())!;
      expect(await h.confirm(first, first.routes.single), isFalse);
      h.controller.select(_target);
      expect(await h.confirm(second, second.routes.single), isFalse);
      await h.controller.load();
      final third = (await h.probe())!;
      await h.controller.load();
      expect(await h.confirm(third, third.routes.single), isFalse);
      expect(h.moves, isEmpty);
    },
  );

  test(
    'a rejected replacement keeps the old order and reports the rejection',
    () async {
      final h = await _Harness.start(reject: true);
      final previous = h.ready.recipient;
      final options = (await h.probe())!;
      expect(await h.confirm(options, options.routes.single), isFalse);
      expect(h.ready.recipient, same(previous));
      expect(
        h.ready.interaction.movementError?.rejectionCode,
        CommandRejectionCodeView.movePathNotFound,
      );
      expect(h.moves, hasLength(1));
      expect(h.session.logisticsCommandCalls, 0);
    },
  );

  for (final cyclic in [false, true]) {
    test(
      'merchant keeps order type and sends a single logistics command (cyclic $cyclic)',
      () async {
        final h = await _Harness.start(
          scene: _scene(cyclic: cyclic),
          logistics: _logistics(cyclic),
        );
        final before = h.ready.interaction;
        final options = (await h.probe())!;
        expect(options.routes, isEmpty);
        expect(h.queries, isEmpty);
        expect(h.ready.interaction, same(before));
        expect(h.session.logisticsCommandCalls, 0);
        expect(
          await h.controller.confirmRouteChange(options, cityId: 'enemy'),
          isFalse,
        );
        final result = h.controller.confirmRouteChange(options, cityId: 'city');
        expect(
          await h.controller.confirmRouteChange(options, cityId: 'city'),
          isFalse,
        );
        expect(await result, isTrue);
        expect(h.session.logisticsCommandCalls, 1);
        expect(h.session.lastLogisticsExpectedRevision, 0);
        final action = h.session.lastLogisticsAction;
        if (cyclic) {
          expect(
            (action as AssignMerchantRouteActionView).destinationCityId,
            'city',
          );
        } else {
          expect(
            (action as MoveMerchantToCityActionView).destinationCityId,
            'city',
          );
        }
        expect(h.moves, isEmpty);
        expect(h.ready.recipient.stamp.revision, 1);
        expect(h.ready.interaction.selectedUnitId, _unitId);
      },
    );
  }

  test(
    'a city from the wrong merchant action cannot replace an order',
    () async {
      final h = await _Harness.start(
        scene: _scene(cyclic: true),
        logistics: _logistics(false),
      );
      final options = (await h.probe())!;
      expect(
        await h.controller.confirmRouteChange(options, cityId: 'city'),
        isFalse,
      );
      expect(h.session.logisticsCommandCalls, 0);
      expect(h.ready.interaction.selected, isNull);
    },
  );

  test(
    'a rejected merchant order keeps the previous route and rejection',
    () async {
      final h = await _Harness.start(
        scene: _scene(cyclic: true),
        logistics: _logistics(true),
        reject: true,
      );
      final previous = h.ready.recipient;
      final options = (await h.probe())!;
      expect(
        await h.controller.confirmRouteChange(options, cityId: 'city'),
        isFalse,
      );
      await pumpEventQueue();
      expect(h.session.logisticsCommandCalls, 1);
      expect(h.ready.recipient, same(previous));
      expect(
        h.ready.interaction.unitLogistics?.failure?.rejectionCode,
        UnitLogisticsRejectionCodeView.merchantCityPathNotFound,
      );
    },
  );
}

MapScene _scene({bool? cyclic, int movement = 0}) {
  final unit = storedRouteScene(merchant: cyclic == true).player.units.single;
  return testMapScene(
    cols: 20,
    rows: 16,
    units: [
      VisibleUnitView(
        id: unit.id,
        ownerPlayerId: unit.ownerPlayerId,
        kind: cyclic == null ? unit.kind : VisibleUnitKind.merchant,
        name: unit.name,
        coordinate: unit.coordinate,
        movementUnits: movement,
        posture: unit.posture,
        queuedRoute: unit.queuedRoute,
        merchantRoute: unit.merchantRoute,
      ),
    ],
    cities: [
      testCityView(id: 'city'),
      testCityView(
        id: 'enemy',
        ownerPlayerId: 'other',
        owned: false,
        center: (col: 0, row: 0),
      ),
    ],
  );
}

UnitLogisticsOptionsView _logistics(bool cyclic) {
  const available = MerchantActionAvailabilityView.available;
  const blocked = MerchantActionAvailabilityView.routeConflict;
  const destinations = [
    MerchantDestinationOptionView(
      cityId: 'city',
      totalCostUnits: 8,
      estimatedTurns: 2,
    ),
  ];
  return UnitLogisticsOptionsView(
    stamp: testSessionStamp(),
    unitId: _unitId,
    autoExplore: null,
    movementUnitsPerPoint: 4,
    merchantRouteAvailability: cyclic ? available : blocked,
    merchantTravelAvailability: cyclic ? blocked : available,
    merchantRouteDestinations: cyclic ? destinations : const [],
    merchantTravelDestinations: cyclic ? const [] : destinations,
    detachments: const [],
  );
}

RoutePlanView _route(
  MapHexCoordinate target, {
  MapHexCoordinate? via,
  SessionStampView? stamp,
  List<int>? turns,
}) {
  final path = [_origin, ?via, target];
  final timing = turns ?? [for (var i = 1; i <= path.length; i++) i];
  return RoutePlanView(
    stamp: stamp ?? testSessionStamp(),
    unitId: _unitId,
    target: target,
    destination: target,
    totalCostUnits: (path.length - 1) * 4,
    availableMovementUnits: 0,
    remainingMovementUnits: 0,
    estimatedTurns: timing.last,
    stepTurns: timing,
    roadStepIndices: const [],
    steps: [
      for (final (index, coordinate) in path.indexed)
        MovementStepView(
          coordinate: coordinate,
          enterCostUnits: index == 0 ? 0 : 4,
          cumulativeCostUnits: index * 4,
        ),
    ],
  );
}

final class _Harness implements MovementSessionPort {
  _Harness(this.session, this.answer, this.result);
  final FakeGameSession session;
  final Future<RoutePlanView> Function(MapHexCoordinate)? answer;
  final MoveUnitResultView result;
  final queries = <MapHexCoordinate>[];
  final moves = <(int, String, MapHexCoordinate)>[];
  late final MapCoordinator controller;
  GameSessionReady get ready => controller.state as GameSessionReady;

  static Future<_Harness> start({
    MapScene? scene,
    UnitLogisticsOptionsView? logistics,
    UnitLogisticsSessionException? failure,
    Future<RoutePlanView> Function(MapHexCoordinate)? answer,
    bool reject = false,
  }) async {
    final initial = scene ?? storedRouteScene();
    final player = targetFeedbackPlayer(
      initial.player,
      stamp: testSessionStamp(revision: 1),
    );
    final session = FakeGameSession.success(
      initial,
      logisticsOptions: logistics,
      logisticsFailure: failure,
      logisticsResult: reject
          ? const UnitLogisticsCommandResultView.rejected(
              rejectionCode:
                  UnitLogisticsRejectionCodeView.merchantCityPathNotFound,
            )
          : UnitLogisticsCommandResultView.accepted(
              player: player,
              execution: const MerchantRouteExecutionView(
                destinationCityId: 'city',
              ),
            ),
    );
    final result = reject
        ? const MoveUnitResultView.rejected(
            code: CommandRejectionCodeView.movePathNotFound,
          )
        : MoveUnitResultView.accepted(
            player: player,
            execution: MoveUnitExecutionView(events: [], evidence: null),
          );
    final h = _Harness(session, answer, result);
    h.controller = MapCoordinator(
      capabilities: testGameSessionCapabilities(session, movement: h),
    );
    addTearDown(h.controller.dispose);
    await h.controller.load();
    return h;
  }

  Future<RouteChangeOptions?> probe({
    List<MapHexCoordinate> targets = const [_target],
    bool Function()? active,
  }) => controller.probeRouteChange(
    ready,
    _unitId,
    targets,
    active ?? () => true,
  );

  Future<bool> confirm(RouteChangeOptions options, RoutePlanView route) =>
      controller.confirmRouteChange(options, route: route);

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(availableMovementUnits: 0);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) {
    queries.add(target);
    return answer?.call(target) ?? Future.value(_route(target));
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    moves.add((expectedRevision, unitId, target));
    return result;
  }
}
