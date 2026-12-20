import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/infrastructure/map_page_jpeg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  for (final entry in LocalGameCatalog.entries) {
    test('reads every ${entry.mapId} page size from its JPEG header', () async {
      final file = File(entry.assets.bundleManifest);
      final manifest =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final pages = (manifest['pages'] as List).cast<Map<String, dynamic>>();
      expect(pages, isNotEmpty);
      for (final page in pages) {
        final image = File('${file.parent.path}/${page['file']}');
        final data = await image.readAsBytes();
        expect(mapPageJpegSize(data), (
          page['pixelWidth'],
          page['pixelHeight'],
        ), reason: image.path);
      }
    });
  }

  final jpeg = img.encodeJpg(img.Image(width: 17, height: 9, numChannels: 3));
  test('reads a page from a nonzero asset buffer offset', () {
    final buffer = Uint8List(jpeg.length + 7)..setAll(3, jpeg);
    final slice = Uint8List.sublistView(buffer, 3, 3 + jpeg.length);
    expect(mapPageJpegSize(slice), (17, 9));
  });

  test('leaves unrecognized frame types and metadata to Flutter', () {
    final frame = jpeg.indexOf(0xc0);
    expect(frame, greaterThan(0));
    for (final changed in [
      Uint8List.fromList(jpeg)..[3] = 0xe1, // APP1 may specify orientation.
      Uint8List.fromList(jpeg)..[frame] = 0xc2, // Progressive frame.
      Uint8List.fromList(jpeg)..[frame + 3] = 12, // Unsupported precision.
      Uint8List.fromList(jpeg)..[frame + 5] = 0, // Zero height.
      Uint8List.fromList(jpeg)..[jpeg.length - 1] = 0,
    ]) {
      expect(mapPageJpegSize(changed), isNull);
    }
  });

  test('malformed lengths and truncated segments never overrun the page', () {
    for (final length in [0, 1, 2, 0xffff]) {
      final page = Uint8List.fromList(jpeg);
      ByteData.sublistView(page).setUint16(4, length);
      expect(mapPageJpegSize(page), isNull);
    }
    final scan = jpeg.indexOf(0xda);
    expect(scan, greaterThan(0));
    for (var end = 0; end <= scan; end++) {
      final prefix = Uint8List(end + 2)..setRange(0, end, jpeg);
      prefix[end] = 0xff;
      prefix[end + 1] = 0xd9;
      expect(mapPageJpegSize(prefix), isNull, reason: 'cut at $end');
    }
  });
}
