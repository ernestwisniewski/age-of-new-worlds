import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/presentation/map_route_review.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_alternative.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_map_projection.dart';
import 'package:aonw_flutter/features/turns/presentation/turn_route_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';
import '../../../support/stored_route_test_fixture.dart';
import 'widgets/map_withdrawal_fixture.dart';

const _origin = (col: 2, row: 2);
const _crossing = (col: 4, row: 2);
const _target = (col: 9, row: 2);

void main() {
  final scene = storedRouteScene();
  final player = promisedWithdrawal(scene.player);
  final risk = turnRouteRisks(player).single;
  final route = _march();
  final choice = _choice(player, risk, route);
  final review = projectRouteReview(scene.withPlayer(player), risk, choice)!;

  test('shows only scheduled stops and uses absolute arrival turns', () {
    expect(review.route, same(route));
    expect(review.origin, _origin);
    expect(review.target, _target);
    // On turn eight the unit has no movement left. It will cross the
    // withdrawal zone and reach the first stop next turn.
    expect(review.stops, [
      (coordinate: (col: 6, row: 2), turn: 9),
      (coordinate: (col: 8, row: 2), turn: 10),
      (coordinate: _target, turn: 11),
    ]);
    expect(review.withdrawal, contains(_crossing));
    expect(review.withdrawal.every(scene.map.contains), isTrue);
    expect(review.threats, isEmpty);
  });

  test('a same-turn move has one marker for the destination', () {
    final ready = _sceneWithMovement();
    final warning = turnRouteRisks(ready.player).single;
    final plan = _choice(ready.player, warning, _march(ready: true));
    expect(projectRouteReview(ready, warning, plan)!.stops, [
      (coordinate: _target, turn: ready.player.turn),
    ]);
  });

  test('focus changes keep geometry and never invent a stop', () {
    final selected = review.focus(10);
    expect(review.focusedTurn, isNull);
    expect(selected.focusedTurn, 10);
    expect(selected.focus(10), same(selected));
    expect(selected.focus(8), same(selected));
    expect(selected.focus(null).focusedTurn, isNull);
    expect(selected.route, same(route));
    expect(selected.stops, same(review.stops));
    expect(selected.withdrawal, same(review.withdrawal));
    expect(selected.threats, same(review.threats));
    expect(selected.stops.clear, throwsUnsupportedError);
    expect(selected.threats.clear, throwsUnsupportedError);
    expect(selected.withdrawal.clear, throwsUnsupportedError);
  });

  test('only visible in-bounds danger tiles survive, including overlaps', () {
    final visible = _withEnemies();
    expect(visible.threats, {_crossing});
    expect(visible.withdrawal, contains(_crossing));
    expect(visible.withdrawal, isNot(contains((col: 4, row: 1))));
    expect(_withEnemies(hideEnemy: true).threats, isEmpty);
    expect(_withEnemies(atWar: false).threats, isEmpty);
  });

  test('rejects a stale session, wrong map or out-of-bounds destination', () {
    for (final other in [
      scene.withPlayer(targetFeedbackPlayer(player)),
      scene.withPlayer(targetFeedbackPlayer(player, actorPlayerId: 'other')),
      scene.withPlayer(
        targetFeedbackPlayer(player, stamp: testSessionStamp(revision: 1)),
      ),
      testMapScene(
        cols: 20,
        rows: 16,
        contentHash: 'f' * 64,
      ).withPlayer(player),
      testMapScene(cols: 8, rows: 16).withPlayer(player),
    ]) {
      expect(projectRouteReview(other, risk, choice), isNull);
    }
  });

  test('a merchant marks only the disclosed city and arrival turn', () {
    final source = storedRouteScene(merchant: true).player.units.single;
    const port = (col: 8, row: 2);
    final base = testMapScene(
      cols: 20,
      rows: 16,
      units: [source],
      cities: [
        testCityView(id: 'start', center: source.coordinate),
        testCityView(id: 'port', center: port),
      ],
    );
    final merchant = base.withPlayer(promisedWithdrawal(base.player));
    final warning = turnRouteRisks(merchant.player).single;
    final trip = saferRoutes(
      merchant.player,
      warning,
      const [],
      _merchantOptions(source.id),
    ).single;
    final overlay = projectRouteReview(merchant, warning, trip)!;
    expect(overlay.route, isNull);
    expect(overlay.target, port);
    expect(overlay.stops, [(coordinate: port, turn: 9)]);
    expect(projectRouteReview(merchant, risk, trip), isNull);
    expect(
      projectRouteReview(
        merchant.withPlayer(targetFeedbackPlayer(merchant.player)),
        warning,
        trip,
      ),
      isNull,
    );
  });
}

TurnRouteAlternative _choice(
  PlayerMapView player,
  TurnRouteRisk risk,
  RoutePlanView route,
) => saferRoutes(player, risk, [
  route,
], testEmptyUnitLogisticsOptions(unitId: risk.unit.id)).single;

MapScene _sceneWithMovement() {
  final source = storedRouteScene(
    turns: [1, 1, 1, 2, 2, 3, 3, 4],
  ).player.units.single;
  final unit = VisibleUnitView(
    id: source.id,
    name: source.name,
    ownerPlayerId: source.ownerPlayerId,
    kind: source.kind,
    coordinate: source.coordinate,
    movementUnits: 14,
    posture: source.posture,
    queuedRoute: source.queuedRoute,
  );
  final scene = testMapScene(cols: 20, rows: 16, units: [unit]);
  return scene.withPlayer(promisedWithdrawal(scene.player));
}

RoutePlanView _march({bool ready = false}) => RoutePlanView(
  stamp: testSessionStamp(),
  unitId: 'preview-commander',
  target: _target,
  destination: _target,
  totalCostUnits: 14,
  availableMovementUnits: ready ? 14 : 0,
  remainingMovementUnits: 0,
  estimatedTurns: ready ? 1 : 4,
  stepTurns: ready ? List.filled(8, 1) : const [1, 2, 2, 2, 2, 3, 3, 4],
  roadStepIndices: const [2, 3],
  steps: [
    for (int i = 0; i < 8; i++)
      MovementStepView(
        coordinate: (col: i + 2, row: 2),
        enterCostUnits: i == 0 ? 0 : 2,
        cumulativeCostUnits: i * 2,
      ),
  ],
);

MapRouteReview _withEnemies({bool hideEnemy = false, bool atWar = true}) {
  const hidden = (col: 4, row: 1);
  const enemy = (col: 5, row: 1);
  final scene = testMapScene(
    cols: 20,
    rows: 16,
    units: [
      storedRouteScene().player.units.single,
      testVisibleUnit(
        id: 'enemy',
        ownerPlayerId: 'other',
        coordinate: enemy,
        threatenedHexes: const [_crossing, hidden, (col: -1, row: 0)],
      ),
    ],
  );
  final player = targetFeedbackPlayer(
    promisedWithdrawal(
      scene.player,
      status: atWar
          ? DiplomaticRelationStatusView.war
          : DiplomaticRelationStatusView.neutral,
    ),
    fog: MapFogView(
      enabled: true,
      visibleHexes: [
        for (final tile in scene.map.tiles)
          if (tile.coordinate != hidden &&
              (!hideEnemy || tile.coordinate != enemy))
            tile.coordinate,
        (col: -1, row: 0),
      ],
      discoveredHexes: const [hidden],
    ),
  );
  final risk = turnRouteRisks(player).single;
  return projectRouteReview(
    scene.withPlayer(player),
    risk,
    _choice(player, risk, _march()),
  )!;
}

UnitLogisticsOptionsView _merchantOptions(String unitId) =>
    UnitLogisticsOptionsView(
      stamp: testSessionStamp(),
      unitId: unitId,
      autoExplore: null,
      movementUnitsPerPoint: 2,
      merchantRouteAvailability: MerchantActionAvailabilityView.available,
      merchantTravelAvailability: MerchantActionAvailabilityView.routeConflict,
      merchantRouteDestinations: [
        MerchantDestinationOptionView(
          cityId: 'port',
          totalCostUnits: 8,
          estimatedTurns: 2,
        ),
      ],
      merchantTravelDestinations: const [],
      detachments: const [],
    );
