import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../../../tool/assets/compile/ui_ornaments.dart';

void main() {
  test(
    'bundled ornaments match the selected source pixels and manifest',
    () async {
      await compileUiOrnaments(Directory('../..'), check: true);
    },
  );

  test('crop retains alpha and rejects invalid coordinate contracts', () {
    final sheet = img.Image(width: 4, height: 4, numChannels: 4);
    sheet.setPixelRgba(1, 2, 40, 80, 120, 64);
    final region = {
      'rotated': false,
      'trimmed': false,
      'frame': {'x': 1, 'y': 2, 'w': 2, 'h': 1},
    };
    final cropped = cropUiOrnament(sheet, region);
    final pixel = cropped.getPixel(0, 0);
    expect([pixel.r, pixel.g, pixel.b, pixel.a], [40, 80, 120, 64]);
    expect(cropped.getPixel(1, 0).a, 0);
    for (final invalid in [
      {...region, 'rotated': true},
      {
        ...region,
        'frame': {'x': 3, 'y': 3, 'w': 2, 'h': 2},
      },
    ]) {
      expect(() => cropUiOrnament(sheet, invalid), throwsFormatException);
    }
  });
}
