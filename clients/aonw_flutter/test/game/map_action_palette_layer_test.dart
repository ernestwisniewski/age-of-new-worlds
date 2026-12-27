import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_action_palette_intent.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_viewport_intent.dart';
import 'package:aonw_flutter/features/map/presentation/map_action_palette_view.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/game/map/map_action_palette_layer.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  final movePaletteIntents = <MapActionPaletteIntent>[];
  final moveHexIntents = <MapHexIntent>[];
  for (final (cinematic, risk) in [
    for (final cinematic in [false, true])
      for (final risk in [false, true]) (cinematic, risk),
  ]) {
    testWithGame<AonwFlameGame>(
      'route ETA absorbs taps without issuing orders (cinematic: $cinematic, risk: $risk)',
      () => AonwFlameGame(
        onActionPaletteIntent: movePaletteIntents.add,
        onHexIntent: moveHexIntents.add,
      ),
      (game) async {
        movePaletteIntents.clear();
        moveHexIntents.clear();
        game.setCinematicCamera(cinematic);
        game.onGameResize(Vector2(900, 800));
        final scene = testMapScene(cols: 7, rows: 7);
        game.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            interaction: MapInteractionState(route: testRoutePlanView()),
            reference: scene.reference,
            player: scene.player,
            actionPalette: MapMovePreviewPillView(
              coordinate: (col: 1, row: 0),
              label: '1 turn',
              warning: risk,
              promiseAtRisk: risk,
            ),
          ),
        );
        game.setViewportActive(true);
        await game.ready();

        final layer = game.world.actionPaletteLayer;
        final bounds = layer.debugBounds!;
        final recorder = ui.PictureRecorder();
        layer.render(ui.Canvas(recorder));
        recorder.endRecording().dispose();
        expect(bounds.width, inInclusiveRange(58, 172));
        final target = game.debugScreenForHex((col: 1, row: 0))!;
        // The destination center must remain tappable below the ETA.
        game.handleViewportTap(Vector2(target.x, target.y));
        expect(movePaletteIntents, isEmpty);
        expect(moveHexIntents.single, isA<MapHexSelectIntent>());
        expect(moveHexIntents.single.coordinate, (col: 1, row: 0));
        expect(game.world.actionPaletteLayer.debugBounds, bounds);
        moveHexIntents.clear();

        final flatScreen = game.mapCamera.debugTransform!.worldToScreen((
          x: risk ? bounds.left + 12 : bounds.center.dx,
          y: bounds.center.dy,
        ));
        final screen = game.mapCamera.projectScreenPoint(flatScreen);
        game.handleViewportTap(Vector2(screen.x, screen.y));

        expect(movePaletteIntents, isEmpty);
        expect(moveHexIntents, isEmpty);
        expect(game.world.actionPaletteLayer.debugBounds, bounds);
      },
    );
  }

  testWithGame<AonwFlameGame>(
    'worker palette keeps geometry and emits typed choices',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene();
      final view = MapWorkerActionPaletteView(
        coordinate: (col: 1, row: 0),
        enabled: true,
        unitId: 'worker-1',
        options: [
          MapWorkerImprovementOptionView(
            improvement: FieldImprovementKind.farm,
            label: 'Farm',
            turnLabel: '2 turns',
          ),
          MapWorkerImprovementOptionView(
            improvement: FieldImprovementKind.mine,
            label: 'Mine',
            turnLabel: '3 turns',
            benefitLabel: 'Production +1 · Defense +2',
            recommended: true,
          ),
          MapWorkerImprovementOptionView(
            improvement: FieldImprovementKind.pasture,
            label: 'Pasture',
            turnLabel: '2 turns',
          ),
        ],
        previewedImprovement: FieldImprovementKind.mine,
        confirmLabel: 'Confirm improvement · Mine',
      );
      game.replaceScene(
        MapRenderSnapshot(
          map: scene.map,
          interaction: const MapInteractionState(),
          reference: scene.reference,
          player: scene.player,
          actionPalette: view,
        ),
      );
      await game.ready();

      final layer = game.world.actionPaletteLayer;
      expect(layer.debugBounds?.width, 228);
      expect(layer.debugBounds?.height, 158);
      expect(layer.debugOptionRects, hasLength(3));
      expect(
        layer.debugOptionRects.first.width,
        MapActionPaletteLayerComponent.iconSize,
      );
      expect(
        layer.debugOptionRects[1].left - layer.debugOptionRects[0].right,
        MapActionPaletteLayerComponent.iconGap,
      );
      expect(layer.debugCtaRect, isNotNull);
      final recorder = ui.PictureRecorder();
      layer.render(ui.Canvas(recorder));
      recorder.endRecording().dispose();

      final preview = layer.handleTap(
        _point(layer.debugOptionRects.last.center),
      );
      expect(preview.consumed, isTrue);
      expect(preview.intent, isA<PreviewWorkerImprovementPaletteIntent>());
      expect(
        (preview.intent! as PreviewWorkerImprovementPaletteIntent).improvement,
        FieldImprovementKind.pasture,
      );
      final previous = _point(layer.debugCtaRect!.center);
      final confirm = layer.handleTap(previous);
      expect(confirm.intent, isA<ConfirmWorkerImprovementPaletteIntent>());
      final refreshed = MapWorkerActionPaletteView(
        coordinate: view.coordinate,
        enabled: true,
        unitId: view.unitId,
        options: [view.options.first],
        previewedImprovement: view.previewedImprovement,
        confirmLabel: view.confirmLabel,
      );
      layer.applyPalette(game.world.debugStaticRenderCache!, refreshed);
      expect(refreshed.previewedOption, isNull);
      expect(layer.debugOptionRects, hasLength(1));
      expect(layer.debugCtaRect, isNull);
      expect(
        layer.handleTap(previous).intent,
        isNot(isA<ConfirmWorkerImprovementPaletteIntent>()),
      );
    },
  );
}

({double x, double y}) _point(ui.Offset point) => (x: point.dx, y: point.dy);
