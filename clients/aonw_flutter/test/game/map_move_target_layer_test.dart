import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_selection_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/map/presentation/widgets/map_withdrawal_fixture.dart';
import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';

const _destination = (col: 1, row: 0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('withdrawal markers', _withdrawalTests);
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

void _withdrawalTests() {
  const origin = (col: 1, row: 1);
  final exit = withdrawalTiles.first.coordinate;
  final scene = testMapScene(
    cols: 5,
    rows: 4,
    units: [testVisibleUnit(coordinate: origin)],
  );
  final player = promisedWithdrawal(scene.player);
  final cache = MapStaticRenderCache.build(scene.map);
  final moving = MapInteractionState(
    selected: origin,
    selectedUnitId: 'preview-commander',
    moveTargeting: true,
    reachable: testReachableView(tiles: withdrawalTiles),
  );

  for (final mode in MapViewMode.values) {
    test('$mode distinguishes checked rims from ordinary corners', () async {
      final layer = MapSelectionLayerComponent();
      layer.applySelection(
        cache,
        moving.copyWith(viewMode: mode),
        player,
        map: scene.map,
      );
      expect(layer.debugWithdrawalTargets, {exit});
      final safe = await _render(layer, cache, destination: exit);
      expect(_pixel(safe, 0, 0).alpha, 0);
      expect(_pixel(safe, 60, 0).alpha, 0);
      final rim = _pixel(safe, 0, -25);
      final check = _pixel(safe, -2, 18);
      for (final pixel in [rim, check]) {
        expect(pixel.alpha, greaterThan(200));
        expect(pixel.green, greaterThan(pixel.blue));
        expect(pixel.green, greaterThan(pixel.red));
      }
      final ordinary = await _render(layer, cache);
      expect(_pixel(ordinary, 0, -25).alpha, 0);
      expect(_pixel(ordinary, -2, 18).alpha, 0);
      expect(_pixel(ordinary, 45, 0).blue, greaterThan(160));
    });
  }

  test(
    'a lone exit survives hover and clears on recipient change and teardown',
    () {
      final layer = MapSelectionLayerComponent();
      final single = moving.copyWith(
        reachable: testReachableView(tiles: [withdrawalTiles.first]),
      );
      layer.applySelection(cache, single, player, map: scene.map);
      expect(layer.isVisible, isTrue);
      final previous = layer.debugWithdrawalTargets;
      expect(previous, {exit});
      layer.applyCursor(cache, exit);
      expect(layer.debugHoverIntent, MapTargetFeedbackKind.move);
      expect(layer.debugWithdrawalTargets, same(previous));
      layer.applyCursor(cache, null);
      expect(layer.debugUpdateCount, 1);
      layer.applySelection(cache, single, scene.player, map: scene.map);
      expect(layer.debugMoveTargets, [exit]);
      expect(layer.debugWithdrawalTargets, isEmpty);
      layer.applySelection(cache, single, player, map: scene.map);
      layer.clearLayer();
      expect(layer.debugWithdrawalTargets, isEmpty);
      expect(layer.isVisible, isFalse);
    },
  );
}

Future<Uint8List> _render(
  MapSelectionLayerComponent layer,
  MapStaticRenderCache cache, {
  MapHexCoordinate destination = _destination,
}) async {
  final center = mapProjectedTopFaceCenter(cache, destination);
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
