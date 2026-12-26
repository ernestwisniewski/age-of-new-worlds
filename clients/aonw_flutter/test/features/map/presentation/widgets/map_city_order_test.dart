import 'package:aonw_flutter/design_system/assets/sprite_animation_adjustments.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_city_order_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

Future<void> _tap(WidgetTester tester, String key) async {
  final button = _key(key);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await SpriteAnimationAdjustments.load();
    // Assert the visible portion of the card with the font used in game.
    await (FontLoader(
      'Lato',
    )..addFont(rootBundle.load('assets/fonts/Lato-Regular.ttf'))).load();
    await (FontLoader('Cinzel')..addFont(
          rootBundle.load('assets/fonts/Cinzel-VariableFont_wght.ttf'),
        ))
        .load();
  });
  const polish = Locale('pl');

  testWidgets('a city shows its current forecast before opening the catalog', (
    tester,
  ) async {
    final fixture = cityOrderFixture();
    await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
    expect(find.text('Na turę'), findsOneWidget);
    expect(find.text('Warsztat'), findsOneWidget);
    expect(find.text('Około 11 tur'), findsOneWidget);
    expect(find.text('37 / 100'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(_key('city-production-progress'))
          .value,
      0.37,
    );
    await _tap(tester, 'open-production');
    expect(fixture.ready.interaction.production!.catalogOpen, isTrue);
    expect(fixture.session.productionCommandCalls, 0);
  });

  testWidgets('a city without an order still shows income and production', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(ToolbarSelectionSample.city);
    await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
    expect(_key('city-turn-income'), findsOneWidget);
    expect(_key('city-current-production'), findsNothing);
    expect(_key('open-production').hitTestable(), findsOneWidget);
  });

  testWidgets('a project shows actual output without completion or progress', (
    tester,
  ) async {
    final fixture = cityOrderFixture(project: true);
    await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
    expect(find.text('4 nauki / turę'), findsOneWidget);
    expect(_key('city-production-progress'), findsNothing);
  });

  testWidgets('a completed unit waiting for a tile is not marked ready', (
    tester,
  ) async {
    final fixture = cityOrderFixture(blocked: true);
    await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
    expect(find.text('Oczekiwanie na wolne pole'), findsOneWidget);
    expect(find.text('100 / 100'), findsOneWidget);
  });

  for (final mismatch in ['target', 'investment']) {
    testWidgets('a mismatched $mismatch cannot supply the queue forecast', (
      tester,
    ) async {
      final fixture = mismatch == 'target'
          ? cityOrderFixture(target: 'granary')
          : cityOrderFixture(invested: 23);
      await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
      expect(_key('city-current-production'), findsOneWidget);
      expect(_key('city-production-progress'), findsNothing);
      expect(find.text('Około 11 tur'), findsNothing);
    });
  }

  testWidgets(
    'worked tiles take priority over an open economy and return to it',
    (tester) async {
      final fixture = cityOrderFixture();
      await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
      await _tap(tester, 'open-city-economy');
      expect(find.byType(CityEconomyPanel), findsOneWidget);
      await _tap(tester, 'start-worked-hex-management');
      expect(find.byType(CityEconomyPanel), findsNothing);
      expect(find.text('Przypięte 1/2'), findsOneWidget);
      expect(find.text('Automatyczne 1'), findsOneWidget);
      expect(find.textContaining('aby je przypiąć'), findsOneWidget);
      expect(find.text('Gotowe'), findsOneWidget);
      await _tap(tester, 'cancel-city-management');
      expect(fixture.ready.interaction.city!.managementMode, isNull);
      expect(find.byType(CityEconomyPanel), findsOneWidget);
      expect(fixture.session.cityCommandCalls, 0);
    },
  );

  for (final limit in [0, 1]) {
    testWidgets('worked tile help explains the manual limit of $limit', (
      tester,
    ) async {
      final fixture = cityOrderFixture(limit: limit);
      await fixture.pump(tester, hasMenu: true, locale: polish, textScale: 1);
      await _tap(tester, 'start-worked-hex-management');
      expect(
        find.textContaining(
          limit == 0 ? 'Nie ma jeszcze pól' : 'Odepnij jedno pole',
        ),
        findsOneWidget,
      );
      expect(find.text('Automatyczne 0'), findsOneWidget);
      await _tap(tester, 'cancel-city-management');
      expect(_key('city-turn-overview'), findsOneWidget);
    });
  }

  for (final language in ['pl', 'en', 'de', 'fr', 'nl', 'es']) {
    testWidgets(
      'city actions stay usable at 200 percent on a narrow phone in $language',
      (tester) async {
        final fixture = cityOrderFixture();
        await fixture.pump(
          tester,
          hasMenu: true,
          locale: Locale(language),
          size: const Size(320, 568),
        );
        final overview = tester.getRect(_key('city-turn-overview'));
        final progress = tester.getRect(_key('city-production-progress'));
        expect(progress.top, greaterThanOrEqualTo(overview.top));
        expect(progress.bottom, lessThanOrEqualTo(overview.bottom));
        await _tap(tester, 'start-worked-hex-management');
        expect(_key('city-worked-tiles'), findsOneWidget);
        expect(_key('cancel-city-management').hitTestable(), findsOneWidget);
        await _tap(tester, 'cancel-city-management');
        expect(_key('open-production').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('short landscape uses the compact production status', (
    tester,
  ) async {
    final fixture = cityOrderFixture();
    await fixture.pump(
      tester,
      hasMenu: true,
      locale: polish,
      size: const Size(568, 320),
      textScale: 1,
    );
    expect(find.textContaining('Około 11 tur'), findsOneWidget);
    await _tap(tester, 'start-worked-hex-management');
    await _tap(tester, 'cancel-city-management');
    expect(tester.takeException(), isNull);
  });
}
