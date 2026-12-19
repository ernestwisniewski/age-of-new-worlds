import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/camera/map_viewport_projection.dart';
import 'package:aonw_flutter/features/map/presentation/geometry/odd_q_flat_top_geometry.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/map/unit_marker_details.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a larger hit area preserves the settler badge at fractional positions',
    () async {
      for (final zoom in [0.75, 1.0, 1.5]) {
        final reference = await _render(16, zoom);
        final current = await _render(23, zoom);
        expect(reference.any((byte) => byte != 0), isTrue);
        expect(listEquals(current, reference), isTrue, reason: 'zoom $zoom');
      }
    },
  );
}

Future<Uint8List> _render(double radius, double zoom) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  // Use the staggered opening positions and camera from Dravonia.
  const projection = MapViewportProjection(
    AonwOddQFlatTopGeometry(cols: 12, rows: 9, radius: aonwMapHexRadius),
  );
  final warrior = projection.hexCenter((col: 9, row: 7));
  final settler = projection.hexCenter((col: 10, row: 7));
  final center = ui.Offset(radius, radius);
  canvas
    ..translate(195, 422)
    ..scale(zoom)
    ..translate(-warrior.x, -warrior.y)
    ..translate(settler.x - radius, settler.y - 12 - radius);
  // First idle frame, including its vertical adjustment and visible bounds.
  const statusOffset = -86 * 0.66 - 6 + 92 / 380 * 86;
  MapUnitMarkerDetails.paint(
    canvas,
    center: center,
    unit: testVisibleUnit(kind: VisibleUnitKind.settler),
    ownerColor: const ui.Color(0xff3d5a80),
    selected: false,
    skippedTurn: false,
    onCity: false,
    statusTop: radius + statusOffset,
    statusWidth: 64 * 0.68,
    workBadgeLabel: null,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(390, 480);
  try {
    return Uint8List.sublistView((await image.toByteData())!);
  } finally {
    image.dispose();
    picture.dispose();
  }
}
