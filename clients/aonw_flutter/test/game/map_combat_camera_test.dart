import 'package:aonw_flutter/features/map/presentation/input/map_viewport_intent.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_unit_combat_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final observed in [false, true]) {
    testWithGame<AonwFlameGame>(
      'combat follows the four archived camera moves (observed: $observed)',
      AonwFlameGame.new,
      (game) async {
        await _prepare(game);
        game.replaceScene(unitCombatSnapshot(after: true, observed: observed));
        final camera = game.mapCamera;
        camera.centerOnHex(combatTarget);
        final initial = camera.debugTransform!;
        final point = camera.screenForHex(combatTarget)!;
        final initialBounds = camera.visibleWorldBounds;
        final updates = camera.debugTransformUpdateCount;
        _expectOffset(game, 0);
        for (final offset in [4.0, 8.0, 0.0, -8.0, -2.0, 4.0, 2.0, 0.0]) {
          game.world.effectHost.update(0.035);
          _expectOffset(game, offset);
          final shifted = camera.screenForHex(combatTarget)!;
          expect(shifted.x, closeTo(point.x - offset * initial.zoom, 1e-6));
          expect(shifted.y, point.y);
          expect(
            camera.visibleWorldBounds.left,
            closeTo(initialBounds.left + offset, 1e-6),
          );
          expect(camera.hexAtScreen(shifted), combatTarget);
          expect(
            camera.worldAtScreen(shifted)!.x,
            closeTo(initial.worldCenter.x, 1e-6),
          );
        }
        expect(camera.debugTransform, same(initial));
        expect(camera.debugTransformUpdateCount, updates);
        expect(game.world.effectHost.debugActiveCombatEffectCount, 1);
        game.world.effectHost.update(1);
        _expectOffset(game, 0);
        expect(game.world.effectHost.debugActiveCombatEffectCount, 0);
      },
    );
  }

  testWithGame<AonwFlameGame>(
    'shake starts after the approach and follows replay speed',
    AonwFlameGame.new,
    (game) async {
      await _prepare(game);
      game.setEffectPlaybackSpeed(2);
      game.replaceScene(unitCombatSnapshot(after: true, approach: true));
      final host = game.world.effectHost;
      host.update(0.15);
      _expectOffset(game, 0);
      host.update(0.15);
      _expectOffset(game, 0);
      host.update(0.035);
      _expectOffset(game, 8);
      host.update(0.035);
      _expectOffset(game, -8);
      host.update(0.09);
      _expectOffset(game, 0);
    },
  );

  testWithGame<AonwFlameGame>(
    'cinematic zoom and pan during an impact keep their own camera center',
    AonwFlameGame.new,
    (game) async {
      await _prepare(game);
      game.setCinematicCamera(true);
      game.replaceScene(unitCombatSnapshot(after: true));
      game.world.effectHost.update(0.07);
      final camera = game.mapCamera;
      const focal = (x: 340.0, y: 210.0);
      final before = camera.worldAtScreen(focal)!;
      camera.applyIntent(const MapZoomIntent(focalPoint: focal, factor: 1.3));
      final after = camera.worldAtScreen(focal)!;
      expect(after.x, closeTo(before.x, 1e-6));
      expect(after.y, closeTo(before.y, 1e-6));
      camera.applyIntent(const MapPanIntent((x: 40, y: 23)));
      _expectOffset(game, 8);
      final shifted = camera.screenForHex(combatTarget)!;
      expect(camera.hexAtScreen(shifted), combatTarget);
      final panned = camera.debugTransform!;
      game.skipEffects();
      expect(camera.debugTransform, same(panned));
      _expectOffset(game, 0);
    },
  );

  _testInterruption();
}

void _testInterruption() {
  for (final mode in ['reduced', 'disabled', 'skip', 'clear']) {
    testWithGame<AonwFlameGame>(
      '$mode cancels a shake immediately without replaying it',
      AonwFlameGame.new,
      (game) async {
        await _prepare(game);
        game.replaceScene(unitCombatSnapshot(after: true));
        final center = game.mapCamera.debugTransform!.worldCenter;
        final host = game.world.effectHost;
        host.update(0.07);
        _expectOffset(game, 8);
        switch (mode) {
          case 'reduced':
            game.setReducedMotion(true);
          case 'disabled':
            game.setCombatAnimations(false);
          case 'skip':
            game.skipEffects();
          case 'clear':
            game.clearScene();
        }
        expect(game.camera.viewfinder.position.x, closeTo(center.x, 1e-4));
        game.setReducedMotion(false);
        game.setCombatAnimations(true);
        host.update(0.07);
        expect(game.camera.viewfinder.position.x, closeTo(center.x, 1e-4));
      },
    );
  }

  for (final reduced in [true, false]) {
    testWithGame<AonwFlameGame>(
      'static combat cannot start a shake (reduced motion: $reduced)',
      AonwFlameGame.new,
      (game) async {
        await _prepare(game);
        game.setReducedMotion(reduced);
        game.setCombatAnimations(reduced);
        game.replaceScene(unitCombatSnapshot(after: true));
        game.world.effectHost.update(0.07);
        _expectOffset(game, 0);
        expect(game.world.effectHost.debugActiveDamageLabelCount, 2);
      },
    );
  }
}

Future<void> _prepare(AonwFlameGame game) async {
  game.onGameResize(Vector2(900, 700));
  game.setViewportActive(true);
  game.setUnitIdleAnimations(false);
  game.setMovementCameraOptions((
    focusOwn: false,
    followOwn: false,
    focusForeign: false,
    followForeign: false,
  ));
  game.replaceScene(unitCombatSnapshot());
  await game.ready();
  addTearDown(game.clearScene);
}

void _expectOffset(AonwFlameGame game, double offset) {
  final center = game.mapCamera.debugTransform!.worldCenter;
  final actual = game.camera.viewfinder.position;
  expect(actual.x, closeTo(center.x + offset, 1e-4));
  expect(actual.y, closeTo(center.y, 1e-4));
}
