import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/map_palette.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('outer tiles retain full edge coverage at half pixels', () async {
    final map = testMapScene(cols: 1, rows: 7).map;
    final cache = MapStaticRenderCache.build(map);
    final layer = MapTerrainLayerComponent()
      ..applyCache(cache)
      ..setViewMode(MapViewMode.tile);
    addTearDown(layer.onRemove);
    // At 75% zoom both 1× and 3× displays put the left tip of the first
    // tile at a half-pixel position within this viewport.
    for (final scale in [0.75, 2.25]) {
      final clip = ui.Rect.fromLTWH(-30, -6, 240 / scale, 180 / scale);
      final actual = await _render(clip, scale, layer.render);
      final expected = await _render(clip, scale, (canvas) {
        canvas.translate(0, -12 * 0.62);
        for (final tile in map.tiles) {
          canvas.drawPath(
            cache.tilePaths[tile.coordinate]!,
            ui.Paint()..color = MapPalette.terrain(tile.displayTerrain),
          );
        }
      });
      final a = (await actual.toByteData())!.buffer.asUint8List();
      final b = (await expected.toByteData())!.buffer.asUint8List();
      actual.dispose();
      expected.dispose();
      var maxDelta = 0;
      for (var i = 0; i < a.length; i++) {
        maxDelta = math.max(maxDelta, (a[i] - b[i]).abs());
      }
      expect(maxDelta, lessThanOrEqualTo(1), reason: 'scale $scale');
    }
  });

  test(
    'records terrain on demand and releases pictures when the map changes',
    () async {
      final layer = MapTerrainLayerComponent()
        ..applyCache(
          MapStaticRenderCache.build(testMapScene(cols: 40, rows: 30).map),
        )
        ..setViewMode(MapViewMode.tile);
      addTearDown(layer.onRemove);
      const clip = ui.Rect.fromLTWH(90, 90, 240, 180);
      expect(layer.debugCachedPictureCount, 0);
      for (final (dx, cached) in [(0.0, 1), (10.0, 1), (530.0, 2), (0.0, 2)]) {
        final image = await _render(
          clip.shift(ui.Offset(dx, 0)),
          1,
          layer.render,
        );
        image.dispose();
        expect(layer.debugRenderedRegionCount, 1);
        expect(layer.debugCachedPictureCount, cached);
      }
      layer.applyCache(MapStaticRenderCache.build(testMapScene().map));
      expect(layer.debugCachedPictureCount, 0);
      (await _render(clip, 1, layer.render)).dispose();
      expect(layer.debugCachedPictureCount, 1);
      layer.clearCache();
      expect(layer.debugCachedPictureCount, 0);
    },
  );

  test(
    'terrain culling retains pixels across region boundaries and zoom levels',
    () async {
      final source = testMapScene(cols: 40, rows: 30).map;
      for (final map in [source, _uniform(source)]) {
        final cache = MapStaticRenderCache.build(map);
        final layer = MapTerrainLayerComponent()
          ..applyCache(cache)
          ..setViewMode(MapViewMode.tile);
        addTearDown(layer.onRemove);
        const center = (x: 512.0, y: 512.0);
        for (final zoom in [0.2, 0.5, 1.0, 2.75, 5.0]) {
          final clip = ui.Rect.fromCenter(
            center: ui.Offset(center.x + 0.3, center.y + 0.7),
            width: 240 / zoom,
            height: 180 / zoom,
          );
          final actual = await _render(clip, zoom, layer.render);
          expect(layer.debugRenderedRegionCount, inInclusiveRange(1, 16));
          final expected = await _render(clip, zoom, (canvas) {
            canvas.translate(0, -12 * 0.62);
            // Independent, uncropped painter's order from the original client.
            final tiles = map.tiles.toList()
              ..sort(
                (a, b) => cache.projection
                    .hexCenter(a.coordinate)
                    .y
                    .compareTo(cache.projection.hexCenter(b.coordinate).y),
              );
            for (final tile in tiles) {
              canvas.drawPath(
                cache.tilePaths[tile.coordinate]!,
                ui.Paint()..color = MapPalette.terrain(tile.displayTerrain),
              );
            }
          });
          final a = (await actual.toByteData())!.buffer.asUint8List();
          final b = (await expected.toByteData())!.buffer.asUint8List();
          var maximumDifference = 0;
          var totalDifference = 0;
          var changed = 0;
          for (var i = 0; i < a.length; i++) {
            totalDifference += (a[i] - b[i]).abs();
            if ((a[i] - b[i]).abs() > 1) changed++;
            maximumDifference = math.max(
              maximumDifference,
              (a[i] - b[i]).abs(),
            );
          }
          // Path tessellation rounds coverage at edges differently after batching.
          // Keep mean channel error below 0.004% and limit larger differences
          // to fewer than 0.15% of channels, including at minimum zoom.
          expect(totalDifference / a.length, lessThan(0.01));
          expect(changed / a.length, lessThan(0.0015));
          expect(maximumDifference, lessThanOrEqualTo(26));
          actual.dispose();
          expected.dispose();
        }
        final outside = await _render(
          const ui.Rect.fromLTWH(-500, -500, 240, 180),
          1,
          layer.render,
        );
        expect(layer.debugRenderedRegionCount, 0);
        outside.dispose();
      }
    },
  );
}

Future<ui.Image> _render(
  ui.Rect clip,
  double zoom,
  void Function(ui.Canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xff808080), ui.BlendMode.src)
    ..scale(zoom)
    ..translate(-clip.left, -clip.top)
    ..clipRect(clip);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(240, 180);
  picture.dispose();
  return image;
}

MapView _uniform(MapView map) => MapView(
  mapId: map.mapId,
  contentHash: map.contentHash,
  gridLayout: map.gridLayout,
  cols: map.cols,
  rows: map.rows,
  defaultZoom: map.defaultZoom,
  objectives: map.objectives,
  tiles: [
    for (final tile in map.tiles)
      MapTileView(
        coordinate: tile.coordinate,
        displayTerrain: MapTerrain.values.first,
        yieldTerrain: tile.yieldTerrain,
        movementTerrains: tile.movementTerrains,
        terrainTags: tile.terrainTags,
        resources: tile.resources,
        height: tile.height,
      ),
  ],
);
