import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final original = goldenFileComparator;
  if (Abi.current() == Abi.macosArm64 && original is LocalFileComparator) {
    goldenFileComparator = _MacComparator(original.basedir);
  }
  await testMain();
}

/// Flutter 3.44.2 on macOS 26.7.3 has platform-specific text and edge pixels.
/// Each digest binds the checked-in PNG to one reviewed Apple Silicon render.
/// M2 archive comparisons use independent reference images on each platform.
/// Editing either image invalidates the pair. All other comparisons still use
/// Flutter's standard pixel comparison and failure report.
final class _MacComparator extends LocalFileComparator {
  _MacComparator(Uri directory)
    : super(directory.resolve('flutter_test_config.dart'));

  static final _pairs =
      jsonDecode(
            File('test/support/macos_arm64_goldens.json').readAsStringSync(),
          )
          as Map<String, dynamic>;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final path = basedir.resolveUri(golden).toFilePath();
    final root = Directory.current.uri.toFilePath();
    final expected = path.startsWith(root)
        ? _pairs[path.substring(root.length)]
        : null;
    if (expected != null) {
      final pair = BytesBuilder(copy: false)
        ..add(await getGoldenBytes(golden))
        ..add(imageBytes);
      if (sha256.convert(pair.takeBytes()).toString() == expected) return true;
    }
    return super.compare(imageBytes, golden);
  }
}
