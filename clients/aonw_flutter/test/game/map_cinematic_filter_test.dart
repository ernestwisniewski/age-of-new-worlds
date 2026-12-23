import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/cinematic_viewport_probe.dart';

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
          await expectCinematicViewport(dpr);
        },
      );
    }
  }
}
