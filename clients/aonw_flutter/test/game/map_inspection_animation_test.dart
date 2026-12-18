import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_selection_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';
import 'map_image_golden.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('inspection alone wakes the paused map and follows the pointer', (
    tester,
  ) async {
    final game = AonwFlameGame();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GameWidget(game: game),
      ),
    );
    final scene = testMapScene();
    game.replaceScene(
      MapRenderSnapshot(
        map: scene.map,
        reference: scene.reference,
        player: scene.player,
        interaction: const MapInteractionState(),
      ),
    );
    await tester.runAsync(game.ready);
    game.setViewportActive(true);
    const hex = (col: 0, row: 0);
    game.mapCamera.centerOnHex(hex);
    await tester.pump();
    final layer = game.world.selectionLayer;
    expect(layer.debugInspectionPulse, 0);
    game.replaceCursor(hex);
    expect(layer.debugInspectionPulse, .5);
    await tester.pump(const Duration(milliseconds: 350));
    expect(game.paused, isTrue);
    expect(layer.debugInspectionPulse, closeTo(.99746, .0001));
    game.replaceCursor((col: 1, row: 0));
    expect(layer.debugInspectionPulse, .5);
    game.replaceCursor(null);
    expect(layer.debugInspectionPulse, 0);
    game.replaceCursor(hex);
    game.setReducedMotion(true);
    await tester.pump(const Duration(milliseconds: 350));
    expect(layer.debugInspectionPulse, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  test(
    'matches the archived magnifier for cursor, touch and reduced motion',
    () async {
      const hex = (col: 0, row: 0);
      final scene = testMapScene();
      final cache = MapStaticRenderCache.build(scene.map);
      final center = mapProjectedTopFaceCenter(cache, hex);
      final layer = MapSelectionLayerComponent()
        ..applySelection(
          cache,
          const MapInteractionState(),
          scene.player,
          map: scene.map,
        );
      expect(layer.hasVisibleMagnifier(ui.Rect.largest), isFalse);
      layer.applyCursor(cache, hex);
      expect(layer.hasVisibleMagnifier(ui.Rect.largest), isTrue);
      expect(
        layer.hasVisibleMagnifier(const ui.Rect.fromLTWH(400, 400, 30, 30)),
        isFalse,
      );

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      for (final (index, dt) in [0.0, .35, .4, .35, .4].indexed) {
        if (index == 2) {
          layer.applyInspection(hex);
          layer.applyCursor(cache, null);
        }
        if (index == 4) {
          layer.setReducedMotion(true);
          expect(layer.hasVisibleMagnifier(ui.Rect.largest), isFalse);
        }
        layer.advanceInspection(dt);
        canvas.save();
        canvas.translate(80 + index * 160, 48);
        canvas.translate(-center.dx, -center.dy);
        layer.render(canvas);
        canvas.restore();
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(800, 96);
      addTearDown(picture.dispose);
      addTearDown(image.dispose);
      // HoverIntentMarker on c6473641 at 0, 350, 750, 1100 ms, then reduced.
      await expectMapGolden(image, 'goldens/archived_inspection.png');
      layer.setReducedMotion(false);
      expect(layer.hasVisibleMagnifier(ui.Rect.largest), isTrue);
      layer.applyInspection(null);
      expect(layer.hasVisibleMagnifier(ui.Rect.largest), isFalse);
    },
  );
}
