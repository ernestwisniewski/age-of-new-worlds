import 'dart:ui' as ui;

import 'package:aonw_flutter/game/map/map_cinematic_projection.dart';
import 'package:aonw_flutter/game/map/map_marker_density.dart';
import 'package:aonw_flutter/game/map/map_sprite_shadow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final cinematic in [false, true]) {
    test(
      'replays both shadow footprints at every zoom (cinematic: $cinematic)',
      () async {
        Future<ui.Image> render(double zoom, void Function(ui.Canvas) paint) =>
            _render(zoom, paint, cinematic: cinematic);
        final cache = MapSpriteShadowCache();
        addTearDown(cache.clear);
        for (final zoom in [
          0.2,
          0.5,
          0.75,
          0.9,
          1.0,
          1.25,
          1.5,
          2.0,
          3.0,
          5.0,
        ]) {
          final scale = MapMarkerDensity(zoom).spriteScale;
          for (final compact in [false, true]) {
            const center = ui.Offset(50.3, 30.7);
            final actual = await render(
              zoom,
              (canvas) => cache.paintUnit(
                canvas,
                center: center,
                compact: compact,
                spriteScale: scale,
              ),
            );
            final expected = await render(
              zoom,
              (canvas) => MapSpriteShadow.paintUnit(
                canvas,
                center: center,
                compact: compact,
                spriteScale: scale,
              ),
            );
            try {
              final a = (await actual.toByteData())!.buffer.asUint8List();
              final b = (await expected.toByteData())!.buffer.asUint8List();
              expect(a, b, reason: 'zoom $zoom, compact $compact');
            } finally {
              actual.dispose();
              expected.dispose();
            }
          }
          expect(cache.debugPictureCount, 2);
        }
        cache.clear();
        expect(cache.debugPictureCount, 0);
        final rebuilt = await render(
          1,
          (canvas) => cache.paintUnit(
            canvas,
            center: const ui.Offset(50, 30),
            compact: false,
            spriteScale: 1,
          ),
        );
        expect(cache.debugPictureCount, 1);
        rebuilt.dispose();
      },
    );
  }
}

Future<ui.Image> _render(
  double zoom,
  void Function(ui.Canvas) paint, {
  required bool cinematic,
}) async {
  final projection = MapCinematicProjection()..resize(100 * zoom, 80 * zoom);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xffffffff), ui.BlendMode.src)
    ..transform(
      cinematic ? projection.matrix : (MapCinematicProjection().matrix),
    )
    ..scale(zoom);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (100 * zoom).toInt(),
    (80 * zoom).toInt(),
  );
  picture.dispose();
  return image;
}
