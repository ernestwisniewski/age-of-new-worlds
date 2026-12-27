import 'package:aonw_flutter/features/map/presentation/input/map_viewport_intent.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

const _detour = [
  (col: 0, row: 1),
  (col: 3, row: 0),
  (col: 6, row: 6),
  (col: 9, row: 2),
];

void main() {
  late MapStaticRenderCache cache;
  late FlameMapCameraController camera;

  setUp(() {
    cache = MapStaticRenderCache.build(testMapScene(cols: 40, rows: 8).map);
    camera = FlameMapCameraController(CameraComponent());
  });

  void open({bool tiles = true}) {
    camera.resize(Vector2(568, 320));
    camera.replaceMap(cache: cache, authoredZoom: 1.1, useTileSurface: tiles);
  }

  ({double x, double y}) marker(MapHexCoordinate hex) {
    final world = cache.projection.hexTopFaceCenter(hex);
    return camera.projectScreenPoint(
      camera.debugTransform!.worldToScreen(world),
    );
  }

  for (final tiles in [true, false]) {
    for (final tilted in [false, true]) {
      test(
        'fits the entire detour between panels, tiles=$tiles tilt=$tilted',
        () {
          open(tiles: tiles);
          camera.setCinematicEnabled(tilted);
          for (final size in [
            Vector2(568, 320),
            Vector2(390, 844),
            Vector2(920, 600),
          ]) {
            camera.resize(size);
            final count = camera.debugTransformUpdateCount;
            expect(camera.frameReview(_detour, top: 58, bottom: 110), isTrue);
            expect(camera.debugTransformUpdateCount, count + 1);
            final clearance = size.y >= 600 ? 47 : 31;
            for (final tile in _detour) {
              final point = marker(tile);
              expect(point.x, inInclusiveRange(31, size.x - 31));
              expect(
                point.y,
                inInclusiveRange(58 + clearance, size.y - 110 - clearance),
              );
              expect(camera.hexAtScreen(point), tile);
            }
          }
        },
      );
    }
  }

  test('a stop remains readable beyond the whole-route zoom limit', () {
    open();
    camera.setCinematicEnabled(true);
    const destination = (col: 39, row: 7);
    const route = [(col: 0, row: 0), destination];
    expect(camera.frameReview(route, top: 75, bottom: 110), isTrue);
    expect(camera.zoom, camera.debugTransform!.minZoom);
    camera.smoothCenterOnWorld((x: 100, y: 120));
    expect(camera.hasMotion, isTrue);
    camera.frameReview(route, top: 75, bottom: 110, focus: destination);
    expect(camera.hasMotion, isFalse);
    expect(camera.zoom, greaterThan(1));
    expect(camera.zoom, lessThanOrEqualTo(camera.debugTransform!.maxZoom));
    final point = marker(destination);
    expect(point.x, closeTo(284, 1e-6));
    expect(point.y, closeTo(142.5, 1e-6));
  });

  test('restores pan and zoom exactly while keeping the new viewport', () {
    open();
    camera.applyIntent(const MapPanIntent((x: 70, y: 29)));
    camera.applyIntent(
      const MapZoomIntent(focalPoint: (x: 24, y: 35), factor: 2),
    );
    final original = camera.debugTransform!;
    final saved = camera.reviewTransform;
    camera.frameReview(_detour, top: 40, bottom: 100);
    camera.applyIntent(const MapPanIntent((x: 400, y: 80)));
    camera.resize(Vector2(390, 844));
    camera.followWorldPoint(() => (x: 500, y: 300));
    expect(camera.restoreReview(saved), isTrue);
    expect(camera.hasMotion, isFalse);
    final restored = camera.debugTransform!;
    expect(restored.worldCenter, original.worldCenter);
    expect(restored.zoom, original.zoom);
    expect(restored.viewport, (width: 390.0, height: 844.0));
  });

  test('ignores malformed inputs and a bookmark from another map', () {
    expect(camera.reviewTransform, isNull);
    expect(camera.frameReview(_detour, top: 0, bottom: 40), isFalse);
    open();
    final saved = camera.reviewTransform;
    final initial = camera.debugTransform;
    expect(camera.frameReview(const [], top: 0, bottom: 20), isFalse);
    expect(camera.frameReview(_detour, top: 240, bottom: 110), isFalse);
    expect(camera.frameReview(_detour, top: double.nan, bottom: 20), isFalse);
    expect(camera.frameReview([(col: 40, row: 0)], top: 0, bottom: 0), isFalse);
    expect(camera.debugTransform, same(initial));
    camera.clear();
    expect(camera.restoreReview(saved), isFalse);
    cache = MapStaticRenderCache.build(testMapScene(cols: 16, rows: 8).map);
    open();
    final next = camera.debugTransform;
    expect(camera.restoreReview(saved), isFalse);
    expect(camera.debugTransform, same(next));
  });
}
