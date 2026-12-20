import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/layers/map_canvas_paths.dart';
import 'package:aonw_flutter/game/map/map_canvas_clip.dart';
import 'package:aonw_flutter/game/map/map_cinematic_projection.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reference clipping preserves projected edges and interior pixels',
    () async {
      final map = testMapScene(cols: 40, rows: 30).map;
      final cache = MapStaticRenderCache.build(map);
      final original = aonwProjectedMapClipPath(map, cache.projection);
      final board = ui.Offset.zero & cache.size;
      for (final cinematic in [false, true]) {
        for (final center in [
          board.center,
          board.topCenter,
          board.bottomCenter,
          board.centerLeft,
          board.centerRight,
        ]) {
          final expected = await _render(center, cinematic, (canvas) {
            canvas.clipPath(original);
          });
          final actual = await _render(center, cinematic, (canvas) {
            final clip = cache.needsReferenceClip(mapCanvasClipBounds(canvas));
            expect(clip, center != board.center);
            if (clip) canvas.clipPath(cache.clipPath);
          });
          expect(
            actual,
            orderedEquals(expected),
            reason: 'center $center, cinematic $cinematic',
          );
        }
      }
    },
  );

  test('a zoomed-out board and unknown viewport retain the full clip', () {
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 7, rows: 7).map,
    );
    expect(cache.needsReferenceClip(ui.Offset.zero & cache.size), isTrue);
    expect(cache.needsReferenceClip(ui.Rect.largest), isTrue);
  });
}

Future<List<int>> _render(
  ui.Offset center,
  bool cinematic,
  void Function(ui.Canvas) clip,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..clipRect(const ui.Rect.fromLTWH(0, 0, 240, 180), doAntiAlias: false);
  if (cinematic) {
    final projection = MapCinematicProjection()..resize(240, 180);
    canvas.transform(projection.matrix);
  }
  canvas.translate(120 - center.dx, 90 - center.dy);
  clip(canvas);
  canvas.drawColor(const ui.Color(0xffcc9966), ui.BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(240, 180);
  picture.dispose();
  final bytes = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  return bytes;
}
