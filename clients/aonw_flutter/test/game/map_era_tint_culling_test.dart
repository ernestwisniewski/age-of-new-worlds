import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/camera/map_viewport_projection.dart';
import 'package:aonw_flutter/features/map/presentation/layers/map_canvas_paths.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/map_era_tint_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flutter/rendering.dart' show Matrix4;
import 'package:flutter_test/flutter_test.dart';

import '../support/map_era_test_fixture.dart';
import '../support/map_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'odd-q outlines cover exactly the hexes of full and partial regions',
    () {
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 40, rows: 30).map,
      );
      for (final (col, row, width, height) in [
        (0, 0, 1, 1),
        (1, 1, 1, 6),
        (1, 0, 7, 1),
        (0, 0, 8, 8),
        (3, 5, 6, 9),
        (32, 24, 8, 6),
        (0, 0, 40, 30),
      ]) {
        final outline = aonwProjectedRegionOutline(
          cache.projection,
          firstCol: col,
          firstRow: row,
          lastCol: col + width - 1,
          lastRow: row + height - 1,
        );
        final tiles = ui.Path();
        for (var x = col; x < col + width; x++) {
          for (var y = row; y < row + height; y++) {
            tiles.addPath(cache.tilePaths[(col: x, row: y)]!, ui.Offset.zero);
          }
        }
        final difference = ui.Path.combine(
          ui.PathOperation.xor,
          outline,
          tiles,
        );
        expect(
          difference.computeMetrics(),
          isEmpty,
          reason: '($col, $row) ${width}x$height',
        );
      }
    },
  );

  test(
    'culls map regions while preserving the continuous era gradient',
    () async {
      final cache = MapStaticRenderCache.build(
        testMapScene(cols: 40, rows: 30).map,
      );
      final layer = MapEraTintLayerComponent()
        ..applySnapshot(eraSnapshot(PlayerTechnologyEraView.foundation), cache);
      expect(layer.debugRegionCount, 20);
      expect(layer.debugRegionContourCount, layer.debugRegionCount);
      final center = cache.projection.hexCenter((col: 8, row: 24));
      final clip = ui.Rect.fromCenter(
        center: ui.Offset(center.x, center.y),
        width: 220,
        height: 180,
      );
      final actual = await _render(clip, layer.render);
      expect(layer.debugRenderedRegionCount, inInclusiveRange(1, 4));
      // Render the full reference grid in board space, then scale the canvas.
      const perspective = MapViewportProjection.perspectiveY;
      final bounds = cache.geometry.bounds;
      final path = cache.gridPath.transform(
        Matrix4.diagonal3Values(1, 1 / perspective, 1).storage,
      );
      final paint = ui.Paint()
        ..shader = ui.Gradient.linear(
          ui.Offset.zero,
          ui.Offset(bounds.width, bounds.height),
          const [
            ui.Color(0x0cf6c365),
            ui.Color(0x22f6c365),
            ui.Color(0x13f6c365),
          ],
          const [0, 0.55, 1],
        );
      final expected = await _render(
        clip,
        (canvas) => canvas
          ..scale(1, perspective)
          ..drawPath(path, paint),
      );
      final actualBytes = (await actual.toByteData())!.buffer.asUint8List();
      final expectedBytes = (await expected.toByteData())!.buffer.asUint8List();
      var maximumDifference = 0;
      for (var index = 0; index < actualBytes.length; index++) {
        maximumDifference = math.max(
          maximumDifference,
          (actualBytes[index] - expectedBytes[index]).abs(),
        );
      }
      // Match the map goldens' tolerance for anti-aliasing roundoff.
      expect(maximumDifference, lessThanOrEqualTo(1));
      actual.dispose();
      expected.dispose();
      final outside = await _render(
        ui.Rect.fromLTWH(-500, -500, 220, 180),
        layer.render,
      );
      expect(layer.debugRenderedRegionCount, 0);
      outside.dispose();
    },
  );
}

Future<ui.Image> _render(ui.Rect clip, void Function(ui.Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xff808080), ui.BlendMode.src)
    ..translate(-clip.left, -clip.top)
    ..clipRect(clip);
  draw(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(clip.width.toInt(), clip.height.toInt());
  picture.dispose();
  return image;
}
