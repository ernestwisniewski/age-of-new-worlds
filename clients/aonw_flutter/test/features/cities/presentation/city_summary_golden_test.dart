import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/presentation/city_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';
import 'city_summary_fixture.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([const SpriteFrameId('city.growthCivic.4')]);
    await (FontLoader('Cinzel')..addFont(
          rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ))
        .load();
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), locale: 'pl', scale: 1.0),
    (name: 'tablet', size: const Size(1024, 768), locale: 'de', scale: 2.0),
    (name: 'desktop', size: const Size(1440, 900), locale: 'en', scale: 1.0),
  ]) {
    testWidgets('city summary ${sample.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sample.size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        economyTestApp(
          locale: sample.locale,
          scale: sample.scale,
          child: CitySummary(
            city: summaryCity(),
            owner: summaryOwner,
            economy: detailedEconomy(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.hasRunningAnimations, isFalse);
      await expectLater(
        find.byKey(const ValueKey('city-economy-golden')),
        matchesGoldenFile('goldens/city_summary_${sample.name}.png'),
      );
    });
  }
}
