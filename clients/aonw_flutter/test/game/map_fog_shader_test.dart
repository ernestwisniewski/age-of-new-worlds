import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/fog_map_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/map/presentation/widgets/starter_map_golden_support.dart';
import '../support/archived_golden.dart';
import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';
import 'map_image_golden.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('matches the archived fog edges and mist after 1.25 seconds', () async {
    final layer = await _layer();
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 4, rows: 3).map,
    );
    layer.applyFog(cache, _fog(cache));
    expect(layer.needsAnimation(ui.Rect.largest), isTrue);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    for (final x in [0.0, 440.0]) {
      if (x > 0) layer.advanceMist(1.25);
      canvas.save();
      canvas.translate(x + 25, 20);
      canvas.clipRect(
        const ui.Rect.fromLTWH(-25, -20, 440, 280),
        doAntiAlias: false,
      );
      layer.render(canvas);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(880, 280);
    addTearDown(picture.dispose);
    addTearDown(image.dispose);
    expect(layer.debugMaskBuilds, 1);
    // FogOfWarOverlay at c6473641, with the original 0.62 grid projection.
    await expectMapGolden(image, archivedGolden('archived_fog.png'));
  });

  test(
    'a fully revealed board keeps its outer fade without an animation clock',
    () async {
      final layer = await _layer();
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 4, rows: 3).map,
      );
      final tiles = cache.tilePaths.keys.toList();
      layer.applyFog(
        cache,
        MapFogView(enabled: true, discoveredHexes: tiles, visibleHexes: tiles),
      );
      const viewport = ui.Rect.fromLTWH(0, 0, 390, 240);
      expect(layer.isVisible, isTrue);
      expect(layer.needsAnimation(viewport), isFalse);
      expect(layer.debugHiddenHexCount, 0);
      expect(layer.debugDiscoveredHexCount, 0);
      final pixels = await _pixels(layer, viewport);
      final center = cache.projection.hexCenter((col: 0, row: 0));
      int alpha(int y) => pixels[(y * 390 + center.x.round()) * 4 + 3];
      expect(alpha(0), inExclusiveRange(0, 255));
      expect(alpha(center.y.round()), 0);
      layer.applyFog(cache, MapFogView.disabled());
      expect(layer.isVisible, isFalse);
      expect(layer.debugMaskSize, isNull);
    },
  );

  testWidgets('tile relief leaves the archived fog edge in place', (
    tester,
  ) async {
    final map = await loadStarterMapGoldenFixture(tester);
    final cache = MapStaticRenderCache.build(map.map);
    final fog = _fog(cache);
    final player = targetFeedbackPlayer(
      testMapScene(cols: 7, rows: 7, contentHash: map.map.contentHash).player,
      fog: fog,
    );
    final world = AonwWorld();
    final layer = world.fogLayer;
    addTearDown(layer.onRemove);
    const clip = ui.Rect.fromLTWH(0, 0, 390, 320);
    await tester.runAsync(() async {
      await layer.onLoad();
      final reference = await _layer();
      reference.applyFog(cache, fog);
      final expected = await _pixels(reference, clip);
      for (final mode in [
        MapViewMode.graphic,
        MapViewMode.tile,
        MapViewMode.graphic,
      ]) {
        world.replaceScene(
          MapRenderSnapshot(
            map: map.map,
            reference: map.reference,
            interaction: MapInteractionState(viewMode: mode),
            player: player,
          ),
        );
        expect(world.terrainLayer.isVisible, mode.showsTerrain);
        expect(await _pixels(layer, clip), orderedEquals(expected));
        expect(layer.debugMaskBuilds, 1);
      }
    });
    expect(tester.takeException(), isNull);
  });

  for (final zoom in [1.25, 1.5]) {
    test('cropping preserves nearest fog texels at zoom $zoom', () async {
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 7, rows: 7).map,
      );
      final fog = _fog(cache);
      final full = await _layer()
        ..applyFog(cache, fog);
      final cropped = await _layer()
        ..applyFog(cache, fog);
      await _pixels(full, const ui.Rect.fromLTWH(-200, -150, 1100, 900));
      final clip = ui.Rect.fromCenter(
        center: const ui.Offset(330, 242),
        width: 720 / zoom,
        height: 540 / zoom,
      );
      final reference = await _pixels(full, clip, zoom: zoom);
      final actual = await _pixels(cropped, clip, zoom: zoom);
      expect(cropped.debugMaskSize!.width, lessThan(full.debugMaskSize!.width));
      var maximum = 0;
      for (var i = 0; i < reference.length; i++) {
        final difference = (reference[i] - actual[i]).abs();
        if (difference > maximum) maximum = difference;
      }
      expect(maximum, lessThanOrEqualTo(1));
    });
  }

  test('a cropped mask samples the same edge as the full board', () async {
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 9, rows: 9).map,
    );
    final fog = _fog(cache);
    final full = await _layer()
      ..applyFog(cache, fog);
    final cropped = await _layer()
      ..applyFog(cache, fog);
    // Warm up the entire mask, including its 3-hex padding. The hex height
    // is irrational, so its physical texture is taller than its logical size.
    await _pixels(full, const ui.Rect.fromLTWH(-200, -150, 1320, 1000));
    const clip = ui.Rect.fromLTWH(0, 460, 410, 189);
    final reference = await _pixels(full, clip);
    final actual = await _pixels(cropped, clip);
    expect(full.debugMaskBuilds, 1);
    expect(cropped.debugMaskSize!.height, lessThan(full.debugMaskSize!.height));
    var total = 0;
    var maximum = 0;
    for (var i = 0; i < reference.length; i++) {
      final difference = (reference[i] - actual[i]).abs();
      total += difference;
      if (difference > maximum) maximum = difference;
    }
    expect(total / reference.length, lessThan(0.001), reason: 'max $maximum');
    expect(maximum, lessThanOrEqualTo(1));
  });

  test(
    'a short return pan keeps one mask across both ends of the sweep',
    () async {
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 40, rows: 30).map,
      );
      final fog = _fog(cache);
      final layer = await _layer()
        ..applyFog(cache, fog);
      const middle = ui.Rect.fromLTWH(200, 320, 402, 320);
      final left = middle.shift(const ui.Offset(-180, 0));
      final right = middle.shift(const ui.Offset(180, 0));
      // The automatic unit focus starts out one column off the pan center.
      await _pixels(layer, middle.shift(const ui.Offset(90, 0)));
      final before = await _pixels(layer, left);
      await _pixels(layer, middle);
      await _pixels(layer, right);
      final builds = layer.debugMaskBuilds;
      expect(await _pixels(layer, left), orderedEquals(before));
      await _pixels(layer, right);
      expect(layer.debugMaskBuilds, builds);
      expect(layer.debugMaskSize!.width, lessThan(1024));
    },
  );

  test('a continuous pan never widens the mask behind the camera', () async {
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 40, rows: 30).map,
    );
    final layer = await _layer()
      ..applyFog(cache, _fog(cache));
    const viewport = ui.Rect.fromLTWH(300, 240, 402, 100);
    await _pixels(layer, viewport);
    final initial = layer.debugMaskSize!;
    for (final dx in [200.0, 400.0, 600.0]) {
      await _pixels(layer, viewport.shift(ui.Offset(dx, 0)));
      expect(layer.debugMaskSize, initial);
    }
    expect(layer.debugMaskBuilds, 4);
  });

  test('a wide return pan never trades mask resolution for history', () async {
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 40, rows: 30).map,
    );
    final layer = await _layer()
      ..applyFog(cache, _fog(cache));
    const viewport = ui.Rect.fromLTWH(300, 240, 1600, 100);
    final before = await _pixels(layer, viewport);
    final size = layer.debugMaskSize!;
    expect(size.width, lessThan(2048));
    await _pixels(layer, viewport.shift(const ui.Offset(250, 0)));
    expect(layer.debugMaskSize, size);
    expect(await _pixels(layer, viewport), orderedEquals(before));
  });

  test(
    'reuses the mask across frames and small pans, but never across fog changes',
    () async {
      final layer = await _layer();
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 40, rows: 30).map,
      );
      final fog = _fog(cache);
      layer.applyFog(cache, fog);
      const viewport = ui.Rect.fromLTWH(0, 0, 480, 300);
      final initial = await _pixels(layer, viewport);
      layer.advanceMist(1.25);
      expect(await _pixels(layer, viewport), isNot(orderedEquals(initial)));
      expect(
        layer.needsAnimation(viewport.shift(const ui.Offset(-1500, 0))),
        isFalse,
      );
      layer.setReducedMotion(true);
      expect(layer.needsAnimation(viewport), isFalse);
      layer.advanceMist(2);
      expect(await _pixels(layer, viewport), orderedEquals(initial));
      layer.applyFog(cache, _fog(cache));
      await _pixels(layer, viewport.shift(const ui.Offset(20, 40)));
      expect(layer.debugMaskBuilds, 1);
      await _pixels(layer, viewport.shift(const ui.Offset(2000, 1100)));
      expect(layer.debugMaskBuilds, 2);
      expect(layer.debugMaskSize!.width, lessThan(1024));
      expect(await _pixels(layer, viewport), orderedEquals(initial));
      expect(layer.debugMaskBuilds, 3);
      final recorder = ui.PictureRecorder();
      layer.render(ui.Canvas(recorder));
      recorder.endRecording().dispose();
      expect(layer.debugMaskSize!.width, lessThanOrEqualTo(2048));
      expect(layer.debugMaskSize!.height, lessThanOrEqualTo(2048));
      layer.applyFog(
        cache,
        MapFogView(
          enabled: true,
          discoveredHexes: const [],
          visibleHexes: const [],
        ),
      );
      expect(layer.debugMaskSize, isNull);
      layer.setReducedMotion(false);
      expect(layer.needsAnimation(viewport), isFalse);
      final hidden = await _pixels(layer, viewport);
      final center = cache.projection.hexCenter((col: 2, row: 1));
      final index = (center.y.floor() * 480 + center.x.floor()) * 4;
      expect(initial[index + 3], 0);
      expect(hidden[index + 3], 255);
      layer.applyFog(cache, MapFogView.disabled());
      expect(layer.debugMaskSize, isNull);
      expect(layer.needsAnimation(viewport), isFalse);
    },
  );
}

Future<MapFogLayerComponent> _layer() async {
  final layer = MapFogLayerComponent();
  await layer.onLoad();
  addTearDown(layer.onRemove);
  return layer;
}

MapFogView _fog(MapStaticRenderCache cache) => MapFogView(
  enabled: true,
  discoveredHexes: cache.tilePaths.keys.where((hex) => hex.col > 0).toList(),
  visibleHexes: cache.tilePaths.keys.where((hex) => hex.col > 1).toList(),
);

Future<List<int>> _pixels(
  MapFogLayerComponent layer,
  ui.Rect clip, {
  double zoom = 1,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..scale(zoom)
    ..translate(-clip.left, -clip.top)
    ..clipRect(clip);
  layer.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (clip.width * zoom).round(),
    (clip.height * zoom).round(),
  );
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}
