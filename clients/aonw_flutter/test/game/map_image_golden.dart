import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Plain tests have no widget-test teardown to fail on exceptions captured
/// by the binding's runAsync. Compare PNG bytes so failures reach expectLater.
Future<void> expectMapGolden(ui.Image image, String key) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await expectLater(
    bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    matchesGoldenFile(key),
  );
}
