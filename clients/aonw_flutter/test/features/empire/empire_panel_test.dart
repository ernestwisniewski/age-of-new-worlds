import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frame_id.dart';
import 'package:aonw_flutter/design_system/assets/sprite_frames.dart';
import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/presentation/empire_overview_overlay.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

void main() {
  final scope = SpriteFrames.createScope();
  tearDownAll(scope.dispose);
  setUpAll(() async {
    await scope.preload([
      const SpriteFrameId('city.growthCivic.4'),
      const SpriteFrameId('unit.commander.idle.0'),
    ]);
    for (final (family, asset) in [
      ('Cinzel', 'assets/fonts/Cinzel-VariableFont_wght.ttf'),
      ('Lato', 'assets/fonts/Lato-Regular.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  final scene = testMapScene(
    units: [testVisibleUnit()],
    cities: [testCityView(population: 11)],
  );

  Widget app({
    String locale = 'en',
    double scale = 1,
    EmpireOverviewState? state,
    ValueChanged<String>? onCity,
    ValueChanged<String>? onUnit,
  }) => LocalizedTestApp(
    locale: Locale(locale),
    theme: AonwTheme.dark,
    home: Scaffold(
      body: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(
            key: const ValueKey('empire-golden'),
            child: EmpireOverviewOverlay(
              open: true,
              state:
                  state ??
                  EmpireOverviewReady(testEmpireOverview(scene.player)),
              player: scene.player,
              onOpenChanged: (_) {},
              onRetry: () {},
              onUnit: onUnit ?? (_) {},
              onCity: onCity ?? (_) {},
            ),
          ),
        ),
      ),
    ),
  );

  for (final size in [
    const Size(390, 844),
    const Size(844, 390),
    const Size(1024, 768),
    const Size(1440, 900),
  ]) {
    for (final locale in ['en', 'pl', 'fr', 'de', 'es', 'nl']) {
      testWidgets(
        'empire $locale ${size.width} supports 200% text and all sections',
        (tester) async {
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(app(locale: locale, scale: 2));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final list = tester.state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('empire-overview-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          for (var i = 0; i < 8; i++) {
            list.position.jumpTo(
              (list.position.pixels + size.height / 2).clamp(
                0,
                list.position.maxScrollExtent,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          expect(
            find.byKey(const ValueKey('close-empire')).hitTestable(),
            findsOneWidget,
          );
          expect(tester.hasRunningAnimations, isFalse);
        },
      );
    }
  }

  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('tablet', const Size(1024, 768)),
    ('desktop', const Size(1440, 900)),
  ]) {
    testWidgets('empire golden $name', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byKey(const ValueKey('empire-golden')),
        matchesGoldenFile('goldens/empire_$name.png'),
      );
    });
  }

  testWidgets('the selected empire tab returns to the statistics heading', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final cities = find.byKey(const ValueKey(('empire-filter', 'cities')));
    final stats = find.text('EMPIRE STATUS');
    expect(tester.getSemantics(stats), isSemantics(isHeader: true));
    expect(tester.getSemantics(cities), isSemantics(isSelected: false));
    await tester.tap(cities);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(cities), isSemantics(isSelected: true));
    expect(stats, findsNothing);
    expect(find.text('CITIES 1 · UNITS 1'), findsOneWidget);
    await tester.tap(cities);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(cities), isSemantics(isSelected: false));
    expect(stats, findsOneWidget);
  });

  testWidgets('city and expanded unit rows select the supplied IDs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final units = <String>[];
    final cities = <String>[];
    await tester.pumpWidget(app(onCity: cities.add, onUnit: units.add));
    await tester.pumpAndSettle();
    expect(find.text('CITIES 1 · UNITS 1'), findsOneWidget);
    expect(find.text('CITY COMPARISON'), findsOneWidget);
    final scroll = find.byKey(const ValueKey('empire-overview-scroll'));
    await tester.scrollUntilVisible(
      find.byKey(
        const ValueKey(('empire-unit-group', VisibleUnitKind.commander)),
      ),
      250,
      scrollable: find
          .descendant(of: scroll, matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(
      find.byKey(
        const ValueKey(('empire-unit-group', VisibleUnitKind.commander)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey(('empire-unit', 'preview-commander'))),
    );
    await tester.tap(
      find.byKey(const ValueKey(('empire-unit', 'preview-commander'))),
    );
    expect(units, ['preview-commander']);
    await tester.ensureVisible(
      find.byKey(const ValueKey(('empire-city', 'preview-city'))),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey(('empire-city', 'preview-city'))),
        matching: find.text('Preview City'),
      ),
    );
    await tester.pumpAndSettle();
    final cityButton = find.text('Show city on the map');
    await tester.ensureVisible(cityButton);
    await tester.pumpAndSettle();
    await tester.tap(cityButton);
    expect(cities, ['preview-city']);
  });

  testWidgets('failure is retryable without showing stale census', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        state: const EmpireOverviewFailure(
          EmpireOverviewFailureCode.requestFailed,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('EMPIRE STATUS'), findsNothing);
    expect(find.text('CITIES 1 · UNITS 1'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
