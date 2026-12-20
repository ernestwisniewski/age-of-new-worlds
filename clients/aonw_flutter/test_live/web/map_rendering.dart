import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';

/// Exercise the same reference layer the player sees. Measure cache creation
/// separately from rasterization and pixel readback. Timings are diagnostics,
/// not a frame-rate benchmark or a pass threshold.
Future<String> checkMapRendering(
  MapView map,
  MapReferenceLayerComponent layer,
) async {
  final setup = <int>[];
  final draws = <int>[];
  final timer = Stopwatch();
  late MapStaticRenderCache cache;
  for (var i = 0; i < 8; i++) {
    timer
      ..reset()
      ..start();
    cache = MapStaticRenderCache.build(map);
    timer.stop();
    if (cache.tilePaths.length != map.cols * map.rows) {
      throw StateError('Incomplete map geometry');
    }
    if (i > 0) setup.add(timer.elapsedMicroseconds);

    final center = cache.size.center(ui.Offset.zero);
    final viewport = center.translate((i - 4) * 80.0, 0);
    timer
      ..reset()
      ..start();
    await _checkCrop(layer, viewport);
    timer.stop();
    if (i > 0) draws.add(timer.elapsedMicroseconds);
  }
  // Cross page boundaries while keeping the board clip active, then come
  // back. A stale recording of the first page leaves the far corner blank.
  final last = cache.projection.hexCenter((
    col: map.cols - 1,
    row: map.rows - 1,
  ));
  await _checkCrop(layer, ui.Offset.zero, corner: true);
  await _checkCrop(layer, ui.Offset(last.x - 256, last.y - 160));
  await _checkCrop(layer, ui.Offset.zero, corner: true);
  String median(List<int> times) {
    times.sort();
    return (times[times.length ~/ 2] / 1000).toStringAsFixed(2);
  }

  return '${map.mapId} (${map.cols}x${map.rows}) medians: '
      'graphic cache ${median(setup)} ms, '
      'reference crop + readback ${median(draws)} ms';
}

Future<void> _checkCrop(
  MapReferenceLayerComponent layer,
  ui.Offset center, {
  bool corner = false,
}) async {
  const width = 512;
  const height = 320;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..clipRect(const ui.Rect.fromLTWH(0, 0, 512, 320), doAntiAlias: false)
    ..translate(width / 2 - center.dx, height / 2 - center.dy);
  layer.render(canvas);
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (rgba == null) throw StateError('No map pixels returned');
      int alpha(int x, int y) => rgba.getUint8((y * width + x) * 4 + 3);
      if (corner) {
        if (alpha(257, 161) != 0 || alpha(316, 193) == 0) {
          throw StateError('Missing or unclipped map corner');
        }
      } else {
        for (final y in [40, 160, 280]) {
          for (final x in [32, 256, 480]) {
            if (alpha(x, y) == 0) throw StateError('Empty map crop at $center');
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
