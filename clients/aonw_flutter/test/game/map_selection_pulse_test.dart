import 'dart:math' as math;

import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/combat/application/combat_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/unit_map_layer.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  for (final city in [true, false]) {
    final name = city ? 'city labels' : 'unit and attack target badges';
    testWidgets('$name pulse while paused and stop outside the viewport', (
      tester,
    ) async {
      final game = AonwFlameGame();
      game.setUnitIdleAnimations(false);
      game.setSmoothCameraMovement(false);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GameWidget(game: game),
        ),
      );
      final snapshot = _scene(city: city);
      game.replaceScene(snapshot);
      await tester.runAsync(game.ready);
      game.setViewportActive(true);
      game.mapCamera.centerOnHex(_anchor);
      await tester.pump();

      final world = game.world;
      double pulse(String id) => city
          ? world.cityLayer.debugComponentForCity(id)!.debugPulse
          : world.unitLayer.debugComponentForUnit(id)!.debugPulse;
      void check(double expected) {
        expect(pulse('selected'), closeTo(expected, 1e-6));
        expect(pulse('other'), closeTo(expected, 1e-6));
        expect(game.paused, isTrue);
        expect(world.unitLayer.debugAnimationScheduled, isFalse);
      }

      const step = Duration(milliseconds: 250);
      check(0.5);
      await tester.pump(step);
      final peak = _pulseAt(0.25);
      check(peak);
      await game.waitForCommandEffects();
      game.mapCamera.centerOnHex((col: 20, row: 15));
      await tester.pump(step);
      check(peak);
      // Another marker keeps the timer alive while the selection is offscreen.
      final objective = world.objectiveLayer.debugComponentForObjective(
        'ruins',
      )!;
      final before = objective.debugPulse;
      game.mapCamera.centerOnHex(_distant);
      await tester.pump(step);
      expect(objective.debugPulse, isNot(before));
      check(peak);
      game.setViewportActive(false);
      game.mapCamera.centerOnHex(_anchor);
      await tester.pump(step);
      check(peak);
      game.setViewportActive(true);
      game.setReducedMotion(true);
      await tester.pump(step);
      check(0);
      game.setReducedMotion(false);
      check(0.5);
      await tester.pump(step);
      check(peak);

      game.setContinuousRendering(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      game.setContinuousRendering(false);
      check(_pulseAt(0.35));

      game.replaceScene(
        MapRenderSnapshot(
          map: snapshot.map,
          reference: snapshot.reference,
          player: snapshot.player,
          interaction: const MapInteractionState(),
        ),
      );
      await tester.pump(step);
      check(0);
      game.replaceScene(snapshot);
      await tester.pump(step);
      check(peak);
      game.clearScene();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
}

double _pulseAt(double seconds) =>
    0.5 + 0.5 * math.sin(seconds * math.pi * 2 / 1.15);

const _anchor = (col: 2, row: 2);
const _other = (col: 3, row: 2);
const _distant = (col: 38, row: 27);

MapRenderSnapshot _scene({required bool city}) {
  final scene = testMapScene(
    cols: 40,
    rows: 30,
    objectives: const [
      MapObjectiveView(
        id: 'ruins',
        type: MapObjectiveType.ruins,
        coordinate: _distant,
        requiredHoldTurns: 3,
        victoryPoints: 5,
        goldPerTurn: 1,
      ),
    ],
    cities: [
      if (city) ...[
        testCityView(id: 'selected', center: _anchor),
        testCityView(id: 'other', center: _other),
      ],
    ],
    units: [
      if (!city) ...[
        testVisibleUnit(id: 'selected', coordinate: _anchor),
        testVisibleUnit(
          id: 'other',
          coordinate: _other,
          ownerPlayerId: 'enemy',
        ),
      ],
    ],
  );
  return MapRenderSnapshot(
    map: scene.map,
    reference: scene.reference,
    player: scene.player,
    interaction: city
        ? const MapInteractionState(city: CityState(cityId: 'selected'))
        : MapInteractionState(
            selectedUnitId: 'selected',
            combat: CombatState(
              attackerUnitId: 'selected',
              defenderCoordinate: _other,
              preview: testCombatPreviewView(
                attackerUnitId: 'selected',
                defenderId: 'other',
                defender: _other,
              ),
            ),
          ),
  );
}
