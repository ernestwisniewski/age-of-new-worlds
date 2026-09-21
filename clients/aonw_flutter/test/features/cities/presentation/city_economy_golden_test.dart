import 'package:aonw_flutter/features/cities/presentation/city_economy_growth.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';

void main() {
  setUpAll(() async {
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
    (
      name: 'sources_phone',
      size: const Size(390, 844),
      locale: 'pl',
      scale: 1.0,
    ),
    (
      name: 'growth_tablet',
      size: const Size(1024, 768),
      locale: 'de',
      scale: 1.0,
    ),
    (
      name: 'project_desktop',
      size: const Size(1440, 900),
      locale: 'en',
      scale: 2.0,
    ),
  ]) {
    testWidgets('city economy ${sample.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sample.size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        economyTestApp(
          locale: sample.locale,
          scale: sample.scale,
          child: economySelection(economy: detailedEconomy()),
        ),
      );
      final open = find.byKey(const ValueKey('open-city-economy'));
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pumpAndSettle();
      if (sample.name == 'growth_tablet') {
        await tester.ensureVisible(find.byType(CityEconomyGrowth));
      } else if (sample.name == 'project_desktop') {
        final scroll = tester.state<ScrollableState>(
          find.descendant(
            of: find.byType(CityEconomyPanel),
            matching: find.byType(Scrollable),
          ),
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.hasRunningAnimations, isFalse);
      await expectLater(
        find.byKey(const ValueKey('city-economy-golden')),
        matchesGoldenFile('goldens/city_economy_${sample.name}.png'),
      );
    });
  }
}
