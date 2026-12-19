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
    for (final (width, height) in [(402, 714), (714, 402)]) {
      await _checkHiddenViewport(camera, width, height);
    }
  } finally {
    probe.removeFromParent();
    await game.ready();
  }
}

Future<void> _checkHiddenViewport(
  CameraComponent camera,
  int width,
  int height,
) async {
  camera.viewport.size = Vector2(width.toDouble(), height.toDouble());
  camera.viewfinder
    ..position = Vector2(1300, 1000)
    ..zoom = 0.75;
  final recorder = ui.PictureRecorder();
  camera.renderTree(ui.Canvas(recorder));
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (rgba == null) throw StateError('No fog pixels returned');
      for (final y in [0, height ~/ 2, height - 1]) {
        for (final x in [0, width ~/ 2, width - 1]) {
          if (rgba.getUint8((y * width + x) * 4 + 3) == 0) {
            throw StateError('Missing fog at ($x, $y) in ${width}x$height');
          }
        }
      }
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}
