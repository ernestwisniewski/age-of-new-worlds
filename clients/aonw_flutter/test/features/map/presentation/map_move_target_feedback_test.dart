import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_target_feedback_test_fixture.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  const unitId = 'preview-commander';
  const origin = (col: 0, row: 0);
  const first = (col: 1, row: 0);
  const last = (col: 1, row: 1);
  const friendly = (col: 0, row: 1);
  const enemy = (col: 2, row: 0);
  const city = (col: 2, row: 1);
  final scene = testMapScene(
    units: [
      testVisibleUnit(),
      testVisibleUnit(id: 'friend', coordinate: friendly),
      testVisibleUnit(
        id: 'opponent',
        ownerPlayerId: 'other',
        coordinate: enemy,
      ),
    ],
    cities: [testCityView(ownerPlayerId: 'other', center: city, owned: false)],
  );
  final moving = MapInteractionState(
    selected: origin,
    selectedUnitId: unitId,
    moveTargeting: true,
    reachable: testReachableView(
      tiles: [_tile(first), _tile(last, exhaustsMovement: true)],
    ),
  );
  List<MapHexCoordinate> targets(
    MapInteractionState state, {
    PlayerMapView? player,
  }) => projectMoveTargets(
    map: scene.map,
    player: player ?? scene.player,
    interaction: state,
  ).coordinates;

  test('only disclosed, distinct movement destinations receive hints', () {
    final tiles = [
      ...moving.reachable!.tiles,
      for (final coordinate in [
        first,
        origin,
        friendly,
        enemy,
        city,
        (col: 3, row: 1),
      ])
        _tile(coordinate),
    ];
    final query = moving.copyWith(reachable: testReachableView(tiles: tiles));
    final coordinates = targets(query);
    expect(coordinates, [first, last]);
    expect(() => coordinates.clear(), throwsUnsupportedError);
    for (final discovered in [true, false]) {
      final player = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: [if (discovered) last],
          visibleHexes: const [origin, first],
        ),
      );
      expect(targets(query, player: player), [first]);
    }
  });

  test('hover and persistent hints both reject stale or unrelated queries', () {
    for (final reachable in [
      testReachableView(unitId: 'friend'),
      testReachableView(revision: 1),
      testReachableView(stateDigest: 'new'),
      testReachableView(hasQueuedPath: true),
    ]) {
      final query = moving.copyWith(reachable: reachable);
      expect(targets(query), isEmpty);
      final hover = projectMapTargetFeedback(
        map: scene.map,
        player: scene.player,
        interaction: query,
        cursor: first,
      )!;
      expect(hover.status, MapTargetFeedbackStatus.informational);
      expect(hover.costUnits, isNull);
    }
    final other = targetFeedbackPlayer(scene.player, actorPlayerId: 'other');
    expect(targets(moving, player: other), isEmpty);
  });

  test(
    'the preview or failure takes precedence over its old positive hint',
    () {
      final preview = moving.copyWith(
        selected: first,
        route: testRoutePlanView(),
      );
      final rejected = preview.copyWith(
        movementError: const MapMovementFailure.rejected(
          CommandRejectionCodeView.moveTargetOccupied,
        ),
      );
      final failed = preview.copyWith(
        clearRoute: true,
        movementError: const MapMovementFailure(
          MapMovementFailureViewCode.requestFailed,
        ),
      );
      for (final state in [preview, rejected, failed]) {
        expect(targets(state), [last]);
      }
      expect(targets(moving), [first, last]);
    },
  );

  test('suspends hints during another decision or a pending move', () {
    for (final state in [
      moving.copyWith(moveTargeting: false),
      moving.copyWith(movementPending: true),
      moving.copyWith(researchFocused: true),
      moving.copyWith(
        attackTargeting: AttackSelectionIntent(
          unitId: unitId,
          stamp: scene.player.stamp,
        ),
      ),
      moving.copyWith(
        combat: const CombatState(
          attackerUnitId: unitId,
          defenderCoordinate: enemy,
        ),
      ),
      moving.copyWith(city: const CityState.loadingFounding(unitId)),
      moving.copyWith(
        city: const CityState(managementMode: CityManagementMode.expansion),
      ),
      moving.copyWith(
        worker: const WorkerState(unitId: unitId, actionsOpen: true),
      ),
      moving.copyWith(
        unitLogistics: UnitLogisticsState(
          unitId: unitId,
          merchantSelection: MerchantSelectionIntent(
            unitId: unitId,
            mode: MerchantSelectionMode.tradeRoute,
            queryCorrelationId: 1,
            actorPlayerId: scene.player.actorPlayerId,
            stamp: scene.player.stamp,
            scope: Object(),
          ),
        ),
      ),
    ]) {
      expect(targets(state), isEmpty);
    }
  });

  test('keeps every current engine destination, even when movement ends', () {
    final large = testMapScene(cols: 30, rows: 20, units: [testVisibleUnit()]);
    final coordinates = [
      for (final tile in large.map.tiles)
        if (tile.coordinate != origin) tile.coordinate,
    ];
    final hints = projectMoveTargets(
      map: large.map,
      player: large.player,
      interaction: moving.copyWith(
        reachable: testReachableView(
          tiles: [
            for (final target in coordinates)
              _tile(target, exhaustsMovement: true),
          ],
        ),
      ),
    );
    expect(hints.coordinates, coordinates);
  });
}

ReachableTileView _tile(
  MapHexCoordinate coordinate, {
  bool exhaustsMovement = false,
}) => ReachableTileView(
  coordinate: coordinate,
  costUnits: exhaustsMovement ? 12 : 4,
  exhaustsMovement: exhaustsMovement,
);
