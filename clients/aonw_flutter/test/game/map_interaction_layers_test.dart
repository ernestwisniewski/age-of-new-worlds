import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/map/application/attack_selection_intent.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/gameplay_map_layers.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';
import '../support/stored_route_test_fixture.dart';

void main() {
  testWithGame<AonwFlameGame>(
    'only a terrain selection outlines the raised face, even under a marker',
    AonwFlameGame.new,
    (game) async {
      const tile = (col: 1, row: 1);
      final scene = testMapScene(
        cities: [testCityView(id: 'capital', center: tile)],
        units: [testVisibleUnit(coordinate: tile)],
      );
      const terrain = MapInteractionState(selected: tile);
      const city = MapInteractionState(
        selected: tile,
        city: CityState.loadingCity('capital'),
      );
      const unit = MapInteractionState(
        selected: tile,
        selectedUnitId: 'preview-commander',
      );
      game.replaceScene(_snapshot(scene, terrain));
      await game.ready();
      final world = game.world;
      final layer = world.selectionLayer;
      final topFace = world.debugStaticRenderCache!.projection.hexTopFaceCenter(
        tile,
      );
      final selected = layer.debugSelectionBounds!;
      expect(selected.center.dx, closeTo(topFace.x, 0.00001));
      expect(selected.center.dy, closeTo(topFace.y, 0.00001));
      for (final reduced in [false, true]) {
        game.setReducedMotion(reduced);
        game.replaceScene(_snapshot(scene, city));
        expect(layer.debugSelectionBounds, isNull);
        expect(
          world.cityLayer.debugComponentForCity('capital')!.debugSelected,
          isTrue,
        );
        game.replaceScene(_snapshot(scene, unit));
        expect(layer.debugSelectionBounds, isNull);
        expect(
          world.unitLayer
              .debugComponentForUnit('preview-commander')!
              .debugSelected,
          isTrue,
        );
        game.replaceScene(_snapshot(scene, terrain));
        expect(layer.debugSelectionBounds, selected);
      }
    },
  );

  testWithGame<AonwFlameGame>(
    'keeps unit selection distinct from intent-specific hover markers',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(
        cols: 4,
        units: [
          testVisibleUnit(),
          testVisibleUnit(
            id: 'foreign',
            ownerPlayerId: 'foreign-player',
            coordinate: (col: 2, row: 0),
          ),
        ],
      );
      final interaction = MapInteractionState(
        selected: const (col: 0, row: 0),
        selectedUnitId: 'preview-commander',
        moveTargeting: true,
        reachable: testReachableView(
          tiles: const [
            ReachableTileView(
              coordinate: (col: 1, row: 0),
              costUnits: 4,
              exhaustsMovement: false,
            ),
          ],
        ),
      );
      game.replaceScene(_snapshot(scene, interaction));
      await game.ready();

      expect(game.world.selectionLayer.debugSelectionBounds, isNull);
      final moves = game.world.selectionLayer.debugMoveTargets;
      expect(moves, [(col: 1, row: 0)]);
      expect(game.world.selectionLayer.isVisible, isTrue);

      game.replaceCursor((col: 1, row: 0));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );

      game.replaceCursor((col: 2, row: 0));
      expect(game.world.selectionLayer.debugMoveTargets, same(moves));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.attack,
      );
      expect(
        game.world.selectionLayer.debugTargetFeedback!.status,
        MapTargetFeedbackStatus.informational,
        reason: 'a visible foreign unit does not prove an attack is legal',
      );

      game.replaceScene(
        _snapshot(scene, interaction.copyWith(moveTargeting: false)),
      );
      expect(game.world.selectionLayer.debugMoveTargets, isEmpty);
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.inspect,
      );
      game.replaceCursor((col: 1, row: 0));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.inspect,
      );
      game.replaceScene(_snapshot(scene, interaction));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );
      game.replaceCursor((col: 3, row: 0));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );
      expect(
        game.world.selectionLayer.debugTargetFeedback!.status,
        MapTargetFeedbackStatus.informational,
        reason: 'absence from current-turn reachable does not mean blocked',
      );
      expect(
        game.world.selectionLayer.isVisible,
        isTrue,
        reason: 'an unverified target retains the hover marker',
      );
    },
  );

  testWithGame<AonwFlameGame>(
    'keeps a touch preview and makes long press inspection explicit',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(units: [testVisibleUnit()]);
      final interaction = MapInteractionState(
        selected: const (col: 1, row: 0),
        selectedUnitId: 'preview-commander',
        moveTargeting: true,
        reachable: testReachableView(),
        route: testRoutePlanView(),
      );
      game.replaceScene(_snapshot(scene, interaction));
      await game.ready();
      game.replaceCursor(null);
      expect(game.world.selectionLayer.debugSelectionBounds, isNull);
      expect(game.world.selectionLayer.debugMoveTargets, isEmpty);
      expect(game.world.selectionLayer.isVisible, isTrue);
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );
      expect(game.world.selectionLayer.debugTargetFeedback!.coordinate, (
        col: 1,
        row: 0,
      ));
      game.world.selectionLayer.applyInspection((col: 1, row: 0));
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.inspect,
      );
      game.world.selectionLayer.applyInspection(null);
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );
      game.setViewportActive(true);
      game.world.selectionLayer.applyInspection((col: 0, row: 1));
      game.setViewportActive(false);
      expect(
        game.world.selectionLayer.debugHoverIntent,
        MapTargetFeedbackKind.move,
      );
    },
  );

  testWithGame<AonwFlameGame>(
    'recipient fog refresh removes a hidden selection and preview',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(units: [testVisibleUnit()]);
      final interaction = MapInteractionState(
        selected: const (col: 1, row: 0),
        selectedUnitId: 'preview-commander',
        moveTargeting: true,
        reachable: testReachableView(),
        route: testRoutePlanView(),
        movementError: const MapMovementFailure.rejected(
          CommandRejectionCodeView.movePathNotFound,
        ),
      );
      game.replaceScene(_snapshot(scene, interaction));
      await game.ready();
      expect(
        game.world.selectionLayer.debugTargetFeedback!.status,
        MapTargetFeedbackStatus.blocked,
      );
      expect(game.world.selectionLayer.debugMoveTargets, isEmpty);
      final player = targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [(col: 0, row: 0)],
        ),
      );
      for (final state in [
        interaction,
        MapInteractionState(selected: interaction.selected),
      ]) {
        game.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            interaction: state,
            reference: scene.reference,
            player: player,
          ),
        );
        expect(game.world.selectionLayer.debugTargetFeedback, isNull);
        expect(game.world.selectionLayer.debugSelectionBounds, isNull);
        expect(game.world.selectionLayer.debugMoveTargets, isEmpty);
        expect(game.world.selectionLayer.isVisible, isFalse);
      }
    },
  );

  testWithGame<AonwFlameGame>(
    'attack targeting hides stored routes and foreign previews stay hidden',
    AonwFlameGame.new,
    (game) async {
      final scene = storedRouteScene();
      const id = 'preview-commander';
      const selected = MapInteractionState(selectedUnitId: id);
      game.replaceScene(_snapshot(scene, selected));
      await game.ready();
      final layer = game.world.routeLayer;
      expect(layer.isVisible, isTrue);
      game.replaceScene(
        _snapshot(
          scene,
          selected.copyWith(
            attackTargeting: AttackSelectionIntent(
              unitId: id,
              stamp: scene.player.stamp,
            ),
          ),
        ),
      );
      expect(layer.isVisible, isFalse);
      expect(layer.debugGhostPosition, isNull);
      game.replaceScene(_snapshot(scene, selected));
      expect(layer.isVisible, isTrue);

      final route = testRoutePlanView(unitId: id);
      final preview = selected.copyWith(
        selected: route.target,
        moveTargeting: true,
        route: route,
      );
      game.replaceScene(_snapshot(storedRouteScene(owner: 'foreign'), preview));
      expect(layer.isVisible, isFalse);
      expect(layer.debugSegmentCount, 0);
    },
  );

  testWithGame<AonwFlameGame>(
    'separates current and future route segments and follows public roads',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(
        cols: 4,
        units: [testVisibleUnit()],
        roads: const [
          RoadView(
            coordinate: (col: 0, row: 0),
            condition: TransportConditionView.operational,
          ),
          RoadView(
            coordinate: (col: 1, row: 0),
            condition: TransportConditionView.operational,
          ),
        ],
      );
      final route = RoutePlanView(
        roadStepIndices: const [1],
        stamp: testSessionStamp(),
        unitId: 'preview-commander',
        target: const (col: 3, row: 0),
        destination: const (col: 3, row: 0),
        totalCostUnits: 20,
        availableMovementUnits: 8,
        remainingMovementUnits: 0,
        estimatedTurns: 2,
        stepTurns: const [1, 1, 1, 2],
        steps: const [
          MovementStepView(
            coordinate: (col: 0, row: 0),
            enterCostUnits: 0,
            cumulativeCostUnits: 0,
          ),
          MovementStepView(
            coordinate: (col: 1, row: 0),
            enterCostUnits: 4,
            cumulativeCostUnits: 4,
          ),
          MovementStepView(
            coordinate: (col: 2, row: 0),
            enterCostUnits: 8,
            cumulativeCostUnits: 12,
          ),
          MovementStepView(
            coordinate: (col: 3, row: 0),
            enterCostUnits: 8,
            cumulativeCostUnits: 20,
          ),
        ],
      );
      game.replaceScene(
        _snapshot(
          scene,
          MapInteractionState(
            selected: const (col: 3, row: 0),
            selectedUnitId: 'preview-commander',
            moveTargeting: true,
            route: route,
          ),
        ),
      );
      await game.ready();

      expect(game.world.routeLayer.debugSegmentCount, 3);
      expect(game.world.routeLayer.debugCurrentTurnSegmentCount, 2);
      expect(game.world.routeLayer.debugFutureTurnSegmentCount, 1);
      expect(game.world.routeLayer.debugBoundaryCount, 1);
      expect(game.world.routeLayer.debugSegmentFollowsRoad(0), isTrue);
      expect(game.world.routeLayer.debugSegmentFollowsRoad(1), isFalse);
      expect(game.world.routeLayer.debugSegmentBounds(0).width, greaterThan(0));
    },
  );
}

MapRenderSnapshot _snapshot(MapScene scene, MapInteractionState interaction) =>
    MapRenderSnapshot(
      map: scene.map,
      interaction: interaction,
      reference: scene.reference,
      player: scene.player,
    );
