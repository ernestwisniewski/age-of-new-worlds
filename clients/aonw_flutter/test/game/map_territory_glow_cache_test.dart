import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/camera/map_viewport_projection.dart';
import 'package:aonw_flutter/game/map/city_territory_style.dart';
import 'package:aonw_flutter/game/map/map_cinematic_projection.dart';
import 'package:aonw_flutter/game/map/territory_glow_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final cinematic in [false, true]) {
    test('retains strategic glow gradients (cinematic: $cinematic)', () async {
      Future<ui.Image> render(double zoom, void Function(ui.Canvas) paint) =>
          _render(zoom, paint, cinematic: cinematic);
      final cache = MapTerritoryGlowCache();
      addTearDown(cache.clear);
      final path = ui.Path()
        ..moveTo(30, 20)
        ..lineTo(90, 20)
        ..lineTo(90, 70)
        ..lineTo(55, 50)
        ..lineTo(30, 70)
        ..close();
      final style = MapCityTerritoryStyle(
        const ui.Color(0xff009bff),
        strategicView: true,
      );
      for (final paint in [
        style.borderGlowPaint,
        style.strategicCenterGlowPaint,
      ]) {
        for (final zoom in [0.2, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0, 5.0]) {
          cache.setZoom(zoom);
          final actual = await render(
            zoom,
            (canvas) => cache.draw(canvas, path, paint),
          );
          // Recording the cached texture before projection preserves its pixels.
          final recorder = ui.PictureRecorder();
          cache.draw(ui.Canvas(recorder), path, paint);
          final recorded = recorder.endRecording();
          final expected = await render(
            zoom,
            (canvas) => cinematic && (zoom == 1 || zoom == 2)
                ? canvas.drawPicture(recorded)
                : canvas.drawPath(path, paint),
          );
          recorded.dispose();
          final a = (await actual.toByteData())!.buffer.asUint8List();
          final b = (await expected.toByteData())!.buffer.asUint8List();
          var total = 0;
          var maximum = 0;
          for (var i = 0; i < a.length; i++) {
            final delta = (a[i] - b[i]).abs();
            total += delta;
            maximum = math.max(maximum, delta);
          }
          if (cinematic || (zoom != 1 && zoom != 2)) expect(a, b);
          // Resampling only affects diffuse gradients: mean channel error < 0.3%.
          expect(
            total / (a.length * 255),
            lessThan(0.003),
            reason: 'zoom $zoom',
          );
          expect(maximum, lessThanOrEqualTo(14), reason: 'zoom $zoom');

          actual.dispose();
          expected.dispose();
        }
      }
      expect(cache.debugImageCount, 2);
      expect(cache.debugBuildCount, 2);
    });
  }

  test(
    'projected masks keep the direct border at both native densities',
    () async {
      final cache = MapTerritoryGlowCache();
      addTearDown(cache.clear);
      final path = ui.Path()..addOval(const ui.Rect.fromLTWH(20, 10, 78, 70));
      for (final zoom in [1.0, 2.0]) {
        cache.setZoom(zoom);
        for (final color in const [
          ui.Color(0xff009bff),
          ui.Color(0xffffc820),
        ]) {
          final paint = MapCityTerritoryStyle(
            color,
            strategicView: true,
          ).borderGlowPaint;
          final actual = await _render(
            zoom,
            (canvas) => cache.draw(canvas, path, paint),
            cinematic: false,
            pan: ui.Offset.zero,
          );
          final expected = await _render(
            zoom,
            (canvas) => canvas.drawPath(path, paint),
            cinematic: false,
            pan: ui.Offset.zero,
          );
          final a = (await actual.toByteData())!.buffer.asUint8List();
          final b = (await expected.toByteData())!.buffer.asUint8List();
          actual.dispose();
          expected.dispose();
          var maximum = 0;
          for (var i = 0; i < a.length; i++) {
            maximum = math.max(maximum, (a[i] - b[i]).abs());
          }
          expect(maximum, lessThanOrEqualTo(1), reason: 'zoom $zoom');
        }
      }
      // Color changes reuse the same coverage mask at each density.
      expect(cache.debugBuildCount, 2);
    },
  );

  test('strategic inner borders strengthen when zooming out', () {
    final style = MapCityTerritoryStyle(
      const ui.Color(0xff009bff),
      strategicView: true,
    );
    for (final (emphasis, alpha) in [(0.0, 130), (0.5, 155), (1.0, 180)]) {
      expect(
        (style.innerBorderHighlightPaint(emphasis).color.a * 255).round(),
        alpha,
      );
    }
  });

  test('bounds pixel memory and releases textures on clear', () {
    final cache = MapTerritoryGlowCache();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final glow = MapCityTerritoryStyle(
      const ui.Color(0xff009bff),
      strategicView: true,
    ).borderGlowPaint;
    for (var i = 0; i < 20; i++) {
      cache.draw(
        canvas,
        ui.Path()..addRect(const ui.Rect.fromLTWH(0, 0, 500, 500)),
        glow,
      );
    }
    expect(cache.debugPixelCount, lessThanOrEqualTo(2 * 1024 * 1024));
    expect(cache.debugImageCount, inInclusiveRange(1, 19));
    final retainedPixels = cache.debugPixelCount;
    cache.draw(
      canvas,
      ui.Path()..addRect(const ui.Rect.fromLTWH(0, 0, 5000, 5000)),
      glow,
    );
    expect(cache.debugPixelCount, retainedPixels);
    recorder.endRecording().dispose();
    cache.clear();
    expect(cache.debugImageCount, 0);
    expect(cache.debugPixelCount, 0);
  });
}

Future<ui.Image> _render(
  double zoom,
  void Function(ui.Canvas) paint, {
  required bool cinematic,
  ui.Offset pan = const ui.Offset(0.3, 0.7),
}) async {
  final projection = MapCinematicProjection()..resize(120 * zoom, 100 * zoom);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xff808080), ui.BlendMode.src)
    ..transform(
      cinematic ? projection.matrix : (MapCinematicProjection().matrix),
    )
    ..scale(zoom)
    ..translate(pan.dx, pan.dy)
    ..scale(1, MapViewportProjection.perspectiveY);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (120 * zoom).toInt(),
    (100 * zoom).toInt(),
  );
  picture.dispose();
  return image;
}
