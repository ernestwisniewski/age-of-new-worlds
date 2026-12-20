import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/fog_map_layer.dart';
import 'package:aonw_flutter/game/map/map_clipped_viewport.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flame/components.dart';

// A fully hidden interior region must cover the last row and column of a
// phone viewport, including when its dimensions are not multiples of 64.
Future<void> checkFogEdges(AonwFlameGame game, MapView map) async {
  final cache = MapStaticRenderCache.build(map);
  final layer = MapFogLayerComponent();
  final world = World(children: [layer]);
  final camera = CameraComponent(world: world, viewport: MapClippedViewport());
  // Mount the probe with Flame's normal lifecycle. The outer world keeps
  // this isolated camera out of the player's screen render.
  final probe = World(children: [camera, world]);
  game.add(probe);
  try {
    await game.ready();
    layer.applyFog(
      cache,
      MapFogView(
        enabled: true,
        discoveredHexes: const [],
        visibleHexes: const [],
      ),
    );
    const tile = (col: 14, row: 15);
    final center = cache.projection.hexCenter(tile);
    camera.viewfinder
      ..position = Vector2(center.x, center.y)
      ..zoom = 0.75;
    for (final (width, height) in [(402, 714), (714, 402)]) {
      await _checkViewport(camera, width, height, revealed: false);
    }
    layer.applyFog(
      cache,
      MapFogView(
        enabled: true,
        discoveredHexes: const [tile],
        visibleHexes: const [tile],
      ),
    );
    for (final zoom in [0.75, 1.25]) {
      camera.viewfinder.zoom = zoom;
      await _checkViewport(camera, 714, 402, revealed: true);
    }
  } finally {
    probe.removeFromParent();
    await game.ready();
  }
}

Future<void> _checkViewport(
  CameraComponent camera,
  int width,
  int height, {
  required bool revealed,
}) async {
  camera.viewport.size = Vector2(width.toDouble(), height.toDouble());
  final recorder = ui.PictureRecorder();
  camera.renderTree(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (rgba == null) throw StateError('No fog pixels returned');
      int alpha(int x, int y) => rgba.getUint8((y * width + x) * 4 + 3);
      void opaque(int x, int y) {
        if (alpha(x, y) != 255) {
          throw StateError('Fog gap at ($x, $y) in ${width}x$height');
        }
      }

      final x = width ~/ 2;
      final y = height ~/ 2;
      if (alpha(x, y) != (revealed ? 0 : 255)) {
        throw StateError('Unexpected center visibility in ${width}x$height');
      }
      // The projected hex plus its blur margin spans 136 by 84 world units.
      final zoom = revealed ? camera.viewfinder.zoom : 0.0;
      for (var i = 0; i < width; i++) {
        opaque(i, 0);
        opaque(i, height - 1);
        if ((i + 0.5 - x).abs() > 68 * zoom) opaque(i, y);
      }
      for (var j = 0; j < height; j++) {
        opaque(0, j);
        opaque(width - 1, j);
        if ((j + 0.5 - y).abs() > 42 * zoom) opaque(x, j);
      }
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}
