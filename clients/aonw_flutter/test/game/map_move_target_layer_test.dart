import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_selection_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';

const _destination = (col: 1, row: 0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final scene = testMapScene(units: [testVisibleUnit()]);
  final cache = MapStaticRenderCache.build(scene.map);
  final moving = MapInteractionState(
    selected: const (col: 0, row: 0),
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    reachable: testReachableView(),
  );

  test('cyan corners sit inside the face and leave its center clear', () async {
    final layer = MapSelectionLayerComponent();
    layer.applySelection(cache, moving, scene.player, map: scene.map);
    final pixels = await _render(layer, cache);
    expect(_pixel(pixels, 0, 0).alpha, 0);
    expect(_pixel(pixels, 60, 0).alpha, 0);
    expect(_pixel(pixels, 0, -24).alpha, 0);
    for (final dx in [-45, 45]) {
      final tick = _pixel(pixels, dx, 0);
      expect(tick.alpha, greaterThan(160));
      expect(tick.blue, greaterThan(tick.red));
      expect(tick.green, greaterThan(tick.red));
    }
    layer.setReducedMotion(true);
    expect(await _render(layer, cache), orderedEquals(pixels));
  });

  test('rejected movement replaces the hint with a backed red cross', () async {
    final rejected = moving.copyWith(
      selected: _destination,
      route: testRoutePlanView(),
      movementError: const MapMovementFailure.rejected(
        CommandRejectionCodeView.movePathNotFound,
      ),
    );
    final layer = MapSelectionLayerComponent();
    layer.applySelection(cache, rejected, scene.player, map: scene.map);
    final pixels = await _render(layer, cache);
    expect(_pixel(pixels, 45, 0).alpha, 0);
    final cross = _pixel(pixels, 0, 0);
    final backing = _pixel(pixels, 8, 0);
    expect(cross.red, greaterThan(cross.green * 2));
    expect(backing.alpha, 255);
    expect(cross.red - backing.red, greaterThan(100));
  });

  test('recipient changes and layer teardown clear the movement path', () {
    final layer = MapSelectionLayerComponent();
    for (final player in [
      targetFeedbackPlayer(scene.player, stamp: testSessionStamp(revision: 1)),
      targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          discoveredHexes: const [_destination],
          visibleHexes: const [(col: 0, row: 0)],
        ),
      ),
    ]) {
      layer.applySelection(cache, moving, scene.player, map: scene.map);
      expect(layer.debugMoveTargets, [_destination]);
      layer.applySelection(cache, moving, player, map: scene.map);
      expect(layer.debugMoveTargets, isEmpty);
      expect(layer.isVisible, isFalse);
    }
    layer.applySelection(cache, moving, scene.player, map: scene.map);
    layer.clearLayer();
    expect(layer.debugMoveTargets, isEmpty);
    expect(layer.isVisible, isFalse);
  });
}

Future<Uint8List> _render(
  MapSelectionLayerComponent layer,
  MapStaticRenderCache cache,
) async {
  final center = mapProjectedTopFaceCenter(cache, _destination);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..translate(80 - center.dx, 48 - center.dy);
  layer.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(160, 96);
  final bytes = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List();
}

({int red, int green, int blue, int alpha}) _pixel(
  Uint8List data,
  int dx,
  int dy,
) {
  final offset = 4 * (160 * (48 + dy) + 80 + dx);
  return (
    red: data[offset],
    green: data[offset + 1],
    blue: data[offset + 2],
    alpha: data[offset + 3],
  );
}
