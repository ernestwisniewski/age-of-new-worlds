import 'dart:ui' as ui;

import 'package:aonw_flutter/game/map/map_cinematic_projection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final platform in [TargetPlatform.macOS, TargetPlatform.linux]) {
    for (final dpr in [1.0, 2.0]) {
      test(
        'cinematic markers follow picking after resize on $platform at ${dpr}x',
        () async {
          final previous = debugDefaultTargetPlatformOverride;
          addTearDown(() => debugDefaultTargetPlatformOverride = previous);
          debugDefaultTargetPlatformOverride = platform;
          final projection = MapCinematicProjection();
          await _checkViewport(projection, dpr, 240, 144);
          await _checkViewport(projection, dpr, 144, 240);
        },
      );
    }
  }
}

Future<void> _checkViewport(
  MapCinematicProjection projection,
  double dpr,
  double width,
  double height,
) async {
  projection.resize(width, height);
  const origin = ui.Offset(17, 13);
  final markers = [
    const ui.Offset(6, 5),
    ui.Offset(width - 6, 5),
    ui.Offset(6, height - 6),
    ui.Offset(width - 6, height - 6),
    ui.Offset(width * 0.35, height * 0.42),
  ];
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..scale(dpr)
    ..translate(origin.dx, origin.dy);
  final transform = canvas.getTransform();
  final saves = canvas.getSaveCount();
  projection.paint(canvas, (map) {
    // On native macOS the map itself should see only scale and translation.
    final affine = !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
    expect(
      map.getTransform(),
      affine ? equals(transform) : isNot(equals(transform)),
    );
    map.drawRect(ui.Rect.fromLTWH(0, 0, width, height), ui.Paint());
    final white = ui.Paint()..color = const ui.Color(0xffffffff);
    for (final marker in markers) {
      map.drawRect(
        ui.Rect.fromCenter(center: marker, width: 10, height: 10),
        white,
      );
    }
  });
  expect(canvas.getSaveCount(), saves);
  expect(canvas.getTransform(), orderedEquals(transform));

  final picture = recorder.endRecording();
  addTearDown(picture.dispose);
  final image = await picture.toImage(
    ((width + 2 * origin.dx) * dpr).ceil(),
    ((height + 2 * origin.dy) * dpr).ceil(),
  );
  addTearDown(image.dispose);
  final bytes = (await image.toByteData())!;
  int rgba(double x, double y) {
    final col = ((origin.dx + x) * dpr).floor();
    final row = ((origin.dy + y) * dpr).floor();
    return bytes.getUint32(4 * (row * image.width + col));
  }

  for (final marker in markers) {
    final point = projection.project((x: marker.dx, y: marker.dy));
    expect(rgba(point.x, point.y), 0xffffffff, reason: 'marker at $marker');
  }
  expect(rgba(width / 2, height / 2), 0x000000ff);
  expect(rgba(width / 2, 4), 0);
  expect(rgba(2, height * 0.3), 0);
  expect(rgba(width - 2, height * 0.3), 0);
  expect(rgba(width / 2, height + 4), 0);
}
