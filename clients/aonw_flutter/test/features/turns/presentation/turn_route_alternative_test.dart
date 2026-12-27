import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_alternative.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../../support/stored_route_test_fixture.dart';
import '../../map/presentation/widgets/map_withdrawal_fixture.dart';

const _unit = 'preview-commander';
const _origin = (col: 2, row: 2);
const _stop = (col: 4, row: 2);
const _target = (col: 9, row: 2);
const _near = (col: 8, row: 2);
const _far = (col: 6, row: 2);

void main() {
  final scene = storedRouteScene();
  final player = promisedWithdrawal(scene.player);
  final risk = turnRouteRisks(player).single;
  final options = testEmptyUnitLogisticsOptions(unitId: _unit);

  test('checks the original first and bounds the distinct candidate list', () {
    final targets = routeChangeTargets(scene.map, player, risk);
    expect(targets.first, _target);
    expect(targets, hasLength(8));
    expect(targets.toSet(), hasLength(8));
    expect(targets, isNot(contains(_origin)));
    expect(targets, isNot(contains(_stop)));
    expect(targets, routeChangeTargets(scene.map, player, risk));
  });

  test('can escape a deep zone when every immediate neighbor is unsafe', () {
    final inZone = promisedWithdrawal(scene.player, center: (col: 9, row: 1));
    final targets = routeChangeTargets(
      scene.map,
      inZone,
      turnRouteRisks(inZone).single,
    );
    expect(targets, isNotEmpty);
    expect(targets, isNot(contains(_target)));
    expect(targets, isNot(contains(_near)));
    expect(targets, isNot(contains((col: 9, row: 3))));
  });

  test(
    'a fresh path to the same destination takes priority over a cheaper change',
    () {
      final same = _plan(_target, stop: _far);
      final choice = saferRoute(player, risk, [_plan(_far), same], options)!;
      expect(choice.target, _target);
      expect(choice.changedTarget, isFalse);
      expect(choice.route, same);
      expect(choice.cityId, isNull);
      expect(choice.currentTurns, 5);
      expect(choice.proposedTurns, 3);
      expect(choice.currentCostUnits, 56);
      expect(choice.proposedCostUnits, 14);
    },
  );

  test(
    'rejects dangerous stops and destinations, then minimizes deviation',
    () {
      final changed = _plan(_near, stop: _far);
      final choice = saferRoute(player, risk, [
        _plan(_target, stop: _stop),
        _plan(_stop),
        _plan(_far),
        changed,
      ], options)!;
      expect(choice.changedTarget, isTrue);
      expect(choice.route, changed);
      expect(choice.target, _near);
      expect(choice.proposedCostUnits, 12);
      expect(
        saferRoute(player, risk, [_plan(_target, stop: _stop)], options),
        isNull,
      );
    },
  );

  test('hostile range blocks stops, not steps crossed on the same turn', () {
    final hostile = _hostilePlayer();
    final warning = turnRouteRisks(hostile).single;
    final targets = routeChangeTargets(scene.map, hostile, warning);
    expect(targets, isNot(contains(_near)));
    expect(targets, isNot(contains(_far)));
    expect(targets, isNot(contains((col: 9, row: 1))));
    expect(
      saferRoute(hostile, warning, [
        _plan(_target, stop: _far),
        _plan(_near),
      ], options),
      isNull,
    );
    expect(
      saferRoute(hostile, warning, [_plan(_target)], options)?.target,
      _target,
    );
  });

  test(
    'unknown steps and stale projections cannot authorize a replacement',
    () {
      final view = _hide(player, _far);
      final warning = turnRouteRisks(view).single;
      expect(
        routeChangeTargets(scene.map, view, warning),
        isNot(contains(_far)),
      );
      expect(saferRoute(view, warning, [_plan(_target)], options), isNull);
      expect(
        saferRoute(player, risk, [_plan(_target, revision: 1)], options),
        isNull,
      );
      final stale = testEmptyUnitLogisticsOptions(unitId: _unit, revision: 1);
      expect(saferRoute(player, risk, [_plan(_target)], stale), isNull);
      final other = promisedWithdrawal(storedRouteScene().player);
      expect(saferRoute(other, risk, [_plan(_target)], options), isNull);
    },
  );

  for (final cyclic in [false, true]) {
    test(
      'a merchant keeps the same order type and pays only remaining costs, cyclic=$cyclic',
      () {
        final merchant = _merchant(cyclic: cyclic);
        final warning = turnRouteRisks(merchant).single;
        expect(routeChangeTargets(scene.map, merchant, warning), isEmpty);
        final choice = saferRoute(
          merchant,
          warning,
          [],
          _options(cyclic: cyclic),
        )!;
        expect(choice.route, isNull);
        expect(choice.cityId, 'harbor');
        expect(choice.target, _near);
        expect(choice.currentTurns, 4);
        expect(choice.currentCostUnits, 48);
        expect(choice.proposedTurns, 2);
        expect(choice.proposedCostUnits, 10);
        expect(
          saferRoute(merchant, warning, [], _options(cyclic: !cyclic)),
          isNull,
        );
        expect(
          saferRoute(merchant, warning, [], _options(cyclic: cyclic, turns: 3)),
          isNull,
        );
        expect(
          saferRoute(
            _hide(merchant, _near),
            warning,
            [],
            _options(cyclic: cyclic),
          ),
          isNull,
        );
      },
    );
  }

  test('a cyclic route cannot be redirected from outside an owned city', () {
    final merchant = _merchant(cyclic: true, originCity: false);
    final warning = turnRouteRisks(merchant).single;
    expect(saferRoute(merchant, warning, [], _options(cyclic: true)), isNull);
  });

  test('with movement left only single-turn merchant options qualify', () {
    final merchant = _merchant(cyclic: false, movement: 2);
    final warning = turnRouteRisks(merchant).single;
    expect(saferRoute(merchant, warning, [], _options(cyclic: false)), isNull);
    final first = _options(cyclic: false, turns: 1);
    expect(saferRoute(merchant, warning, [], first)?.cityId, 'harbor');
  });
}

RoutePlanView _plan(
  MapHexCoordinate target, {
  MapHexCoordinate? stop,
  int revision = 0,
}) {
  final length = target.col - _origin.col;
  return RoutePlanView(
    stamp: testSessionStamp(revision: revision),
    unitId: _unit,
    target: target,
    destination: target,
    totalCostUnits: 2 * length,
    availableMovementUnits: 0,
    remainingMovementUnits: 0,
    estimatedTurns: stop == null ? 2 : 3,
    stepTurns: [
      1,
      for (var col = _origin.col + 1; col <= target.col; col++)
        if (stop == null || col <= stop.col) 2 else 3,
    ],
    roadStepIndices: const [],
    steps: [
      for (var i = 0; i <= length; i++)
        MovementStepView(
          coordinate: (col: _origin.col + i, row: 2),
          enterCostUnits: i == 0 ? 0 : 2,
          cumulativeCostUnits: i * 2,
        ),
    ],
  );
}

PlayerMapView _hostilePlayer() => promisedWithdrawal(
  testMapScene(
    cols: 20,
    rows: 16,
    units: [
      storedRouteScene().player.units.single,
      testVisibleUnit(
        id: 'enemy',
        ownerPlayerId: 'other',
        coordinate: (col: 9, row: 1),
        threatenedHexes: const [_far, _near],
      ),
    ],
  ).player,
  status: DiplomaticRelationStatusView.war,
);

PlayerMapView _hide(PlayerMapView source, MapHexCoordinate hidden) {
  final tiles = storedRouteScene().map.tiles.map((tile) => tile.coordinate);
  return targetFeedbackPlayer(
    source,
    fog: MapFogView(
      enabled: true,
      visibleHexes: tiles.where((tile) => tile != hidden).toList(),
      discoveredHexes: tiles.toList(),
    ),
  );
}

PlayerMapView _merchant({
  required bool cyclic,
  bool originCity = true,
  int movement = 0,
}) {
  final source = storedRouteScene(
    merchant: cyclic,
    current: 1,
  ).player.units.single;
  final unit = VisibleUnitView(
    id: source.id,
    name: 'Merchant',
    ownerPlayerId: source.ownerPlayerId,
    kind: VisibleUnitKind.merchant,
    coordinate: source.coordinate,
    movementUnits: movement,
    posture: source.posture,
    queuedRoute: source.queuedRoute,
    merchantRoute: source.merchantRoute,
  );
  return promisedWithdrawal(
    testMapScene(
      cols: 20,
      rows: 16,
      units: [unit],
      cities: [
        if (originCity) testCityView(id: 'start', center: source.coordinate),
        testCityView(id: 'end', center: _target),
        testCityView(id: 'harbor', center: _near),
        testCityView(id: 'exposed', center: _stop),
      ],
    ).player,
  );
}

UnitLogisticsOptionsView _options({required bool cyclic, int turns = 2}) {
  final cities = [
    for (final city in ['end', 'exposed', 'harbor'])
      MerchantDestinationOptionView(
        cityId: city,
        totalCostUnits: 10,
        estimatedTurns: turns,
      ),
  ];
  return UnitLogisticsOptionsView(
    stamp: testSessionStamp(),
    unitId: _unit,
    autoExplore: null,
    movementUnitsPerPoint: 2,
    merchantRouteAvailability: cyclic
        ? MerchantActionAvailabilityView.available
        : MerchantActionAvailabilityView.merchantNotInCity,
    merchantTravelAvailability: !cyclic
        ? MerchantActionAvailabilityView.available
        : MerchantActionAvailabilityView.routeConflict,
    merchantRouteDestinations: cyclic ? cities : const [],
    merchantTravelDestinations: cyclic ? const [] : cities,
    detachments: const [],
  );
}
