import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/cities/presentation/city_structures_panel.dart';
import 'package:aonw_flutter/features/production/presentation/production_copy.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';
import 'city_structures_fixture.dart';

void main() {
  final frames = SpriteFrames.createScope();
  tearDownAll(frames.dispose);
  setUpAll(() async {
    await frames.preload([
      const SpriteFrameId('building.housing'),
      const SpriteFrameId('wonder.greatLibrary'),
    ]);
    for (final font in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(font.$1)..addFont(rootBundle.load(font.$2))).load();
    }
  });
  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets('completed structures $locale ${size.width} at 200%', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        ProductionTargetView? inspected;
        await tester.pumpWidget(
          economyTestApp(
            locale: locale,
            scale: 2,
            child: CityStructuresPanel(
              cityName: 'Riverwatch',
              options: completedStructureOptions(),
              onInspect: (target) => inspected = target,
              onClose: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final copy = ProductionCopy.of(
          tester.element(find.byType(CityStructuresPanel)),
        );
        final housing = find.text(
          copy.target(const BuildingProductionTargetView('housing')),
        );
        expect(housing, findsOneWidget);
        expect(
          find.text(copy.target(const BuildingProductionTargetView('granary'))),
          findsNothing,
        );
        await tester.ensureVisible(housing);
        await tester.pumpAndSettle();
        await tester.tap(housing);
        expect(inspected, isA<BuildingProductionTargetView>());
        final wonder = find.text(
          copy.target(const WonderProductionTargetView('greatLibrary')),
        );
        await tester.ensureVisible(wonder);
        await tester.pumpAndSettle();
        await tester.tap(wonder);
        expect(inspected, isA<WonderProductionTargetView>());
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final sample in [
    (name: 'phone', size: const Size(390, 844), locale: 'pl'),
    (name: 'tablet', size: const Size(1024, 768), locale: 'de'),
    (name: 'desktop', size: const Size(1440, 900), locale: 'en'),
  ]) {
    testWidgets('completed structures golden ${sample.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sample.size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        economyTestApp(
          locale: sample.locale,
          child: CityStructuresPanel(
            cityName: 'Riverwatch',
            options: completedStructureOptions(),
            onInspect: (_) {},
            onClose: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('city-economy-golden')),
        matchesGoldenFile('goldens/city_structures_${sample.name}.png'),
      );
    });
  }
}
