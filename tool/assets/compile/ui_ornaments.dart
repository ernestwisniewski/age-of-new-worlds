import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

/// Converts only selected JSON Hash regions; original sheets stay untouched.
Future<void> main(List<String> arguments) async {
  if (arguments.length != 1 || !{'build', 'check'}.contains(arguments.single)) {
    throw ArgumentError('Usage: ui_ornaments.dart <build|check>');
  }
  await compileUiOrnaments(
    Directory.current,
    check: arguments.single == 'check',
  );
}

Future<void> compileUiOrnaments(Directory root, {required bool check}) async {
  const selections = {
    'corner': (sheet: '1', region: 'corner.top.left.outer.webp'),
    'divider': (sheet: '3', region: 'divider.gold.webp'),
  };
  final output = Directory(
    '${root.path}/clients/aonw_flutter/assets/ui_ornaments',
  );
  final entries = <String, Object>{};
  for (final selection in selections.entries) {
    final source = '${root.path}/assets/ui/${selection.value.sheet}';
    final sourceBytes = await File('$source.webp').readAsBytes();
    final jsonBytes = await File('$source.json').readAsBytes();
    final json = jsonDecode(utf8.decode(jsonBytes)) as Map<String, dynamic>;
    final sheet = img.decodeWebP(sourceBytes);
    if (sheet == null) throw FormatException('Invalid WebP: $source');
    final region = (json['frames'] as Map)[selection.value.region] as Map;
    final cropped = cropUiOrnament(sheet, region);
    final bytes = img.encodePng(cropped, level: 9);
    await _writeOrCheck(
      File('${output.path}/${selection.key}.png'),
      bytes,
      check,
    );
    entries[selection.key] = {
      'source': 'assets/ui/${selection.value.sheet}.webp',
      'sourceSha256': sha256.convert(sourceBytes).toString(),
      'coordinatesSha256': sha256.convert(jsonBytes).toString(),
      'region': selection.value.region,
      'width': cropped.width,
      'height': cropped.height,
      'sha256': sha256.convert(bytes).toString(),
    };
  }
  final manifest = utf8.encode(
    '${const JsonEncoder.withIndent('  ').convert({'version': 1, 'regions': entries})}\n',
  );
  await _writeOrCheck(File('${output.path}/manifest.json'), manifest, check);
}

img.Image cropUiOrnament(img.Image sheet, Map<dynamic, dynamic> region) {
  if (region['rotated'] != false || region['trimmed'] != false) {
    throw const FormatException('UI ornaments must be unrotated and untrimmed');
  }
  final frame = region['frame'] as Map;
  final x = frame['x'] as int;
  final y = frame['y'] as int;
  final width = frame['w'] as int;
  final height = frame['h'] as int;
  if (x < 0 ||
      y < 0 ||
      width <= 0 ||
      height <= 0 ||
      x + width > sheet.width ||
      y + height > sheet.height) {
    throw const FormatException('UI ornament lies outside its sheet');
  }
  return img.copyCrop(sheet, x: x, y: y, width: width, height: height);
}

Future<void> _writeOrCheck(File file, List<int> bytes, bool check) async {
  if (!check) {
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    return;
  }
  if (!await file.exists() ||
      sha256.convert(await file.readAsBytes()) != sha256.convert(bytes)) {
    throw StateError('Stale UI ornament: ${file.path}');
  }
}
