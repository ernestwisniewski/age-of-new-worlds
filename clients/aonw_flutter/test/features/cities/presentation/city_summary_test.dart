import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_repository.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_sprite_thumbnail.dart';
import 'package:aonw_flutter/features/cities/presentation/city_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';
import 'city_summary_fixture.dart';

void main() {
  late SpriteFrameScope assets;
  setUp(() async {
    assets = SpriteFrames.createScope();
    await assets.preload([
      const SpriteFrameId('city.growthCivic.0'),
      const SpriteFrameId('city.growthCivic.4'),
    ]);
  });
  tearDown(() => assets.dispose());
  testWidgets('shows disclosed owner, stored food and effective capacity', (
    tester,
  ) async {
    await tester.pumpWidget(
      economyTestApp(
        child: CitySummary(
          city: summaryCity(),
          owner: summaryOwner,
          economy: detailedEconomy(),
        ),
      ),
    );
    expect(find.text('Riverwatch'), findsOneWidget);
    expect(find.text('Owner: Ada'), findsOneWidget);
    expect(find.textContaining('owner-id'), findsNothing);
    expect(find.text('Population: 10'), findsOneWidget);
    expect(find.text('Territory: 2/8'), findsOneWidget);
    expect(find.text('Stored food: 3/19'), findsOneWidget);
    expect(find.text('Buildings: 3'), findsOneWidget);
    expect(find.text('Wonders: 1'), findsOneWidget);
    expect(find.text('Specialization: Science'), findsOneWidget);
    final image = tester.widget<AonwSpriteThumbnail>(
      find.byType(AonwSpriteThumbnail),
    );
    expect(image.frame, const SpriteFrameId('city.growthCivic.4'));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'foreign summary omits private fields and uses the public city artwork',
    (tester) async {
      await tester.pumpWidget(
        economyTestApp(
          child: CitySummary(
            city: summaryCity(owned: false),
            owner: summaryOwner,
            economy: null,
          ),
        ),
      );
      expect(find.text('Owner: Ada'), findsOneWidget);
      expect(find.text('Health: 17'), findsOneWidget);
      for (final label in [
        'Population:',
        'Stored food:',
        'Territory:',
        'Buildings:',
        'Wonders:',
        'Specialization:',
      ]) {
        expect(find.textContaining(label), findsNothing);
      }
      final image = tester.widget<AonwSpriteThumbnail>(
        find.byType(AonwSpriteThumbnail),
      );
      expect(image.frame, const SpriteFrameId('city.growthCivic.0'));
    },
  );

  testWidgets(
    'loading summary does not substitute base territory or growth rules',
    (tester) async {
      await tester.pumpWidget(
        economyTestApp(
          child: CitySummary(city: summaryCity(), owner: null, economy: null),
        ),
      );
      expect(find.text('Owner: Unknown owner'), findsOneWidget);
      expect(find.textContaining('owner-id'), findsNothing);
      expect(find.text('Territory: 2'), findsOneWidget);
      expect(find.text('Territory: 2/4'), findsNothing);
      expect(find.text('Stored food: 3'), findsOneWidget);
    },
  );

  testWidgets(
    'changing art releases the previous atlas and closing releases the last one',
    (tester) async {
      final large = SpriteFrames.createScope();
      final small = SpriteFrames.createScope();
      addTearDown(large.dispose);
      addTearDown(small.dispose);
      await tester.runAsync(
        () => large.preload([const SpriteFrameId('city.growthCivic.4')]),
      );
      await tester.pumpWidget(
        economyTestApp(
          child: CitySummary(
            city: summaryCity(),
            owner: summaryOwner,
            economy: detailedEconomy(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      large.dispose();
      assets.dispose();
      expect(
        SpriteFrames.debugAtlasBytes,
        contains('cities_growthCivic_level_4'),
      );
      await tester.runAsync(
        () => small.preload([const SpriteFrameId('city.growthCivic.0')]),
      );
      await tester.pumpWidget(
        economyTestApp(
          child: CitySummary(
            city: summaryCity(population: 1),
            owner: summaryOwner,
            economy: detailedEconomy(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      small.dispose();
      expect(
        SpriteFrames.debugAtlasBytes,
        isNot(contains('cities_growthCivic_level_4')),
      );
      expect(
        SpriteFrames.debugAtlasBytes,
        contains('cities_growthCivic_level_0'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(
        SpriteFrames.debugAtlasBytes,
        isNot(contains('cities_growthCivic_level_0')),
      );
    },
  );

  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets('summary $locale ${size.width} fits at 200%', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(
          economyTestApp(
            locale: locale,
            scale: 2,
            child: CitySummary(
              city: summaryCity(),
              owner: summaryOwner,
              economy: detailedEconomy(),
            ),
          ),
        );
        expect(find.text('Riverwatch').hitTestable(), findsOneWidget);
        expect(find.textContaining('Ada').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
