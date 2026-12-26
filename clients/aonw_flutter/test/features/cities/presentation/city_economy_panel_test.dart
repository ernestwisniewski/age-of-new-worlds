import 'package:aonw_flutter/features/cities/presentation/city_economy_copy.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_panel.dart';
import 'package:aonw_flutter/features/cities/presentation/city_economy_widgets.dart';
import 'package:aonw_flutter/features/cities/read_model/city_economy_view.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_input.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'city_economy_fixture.dart';

void main() {
  testWidgets(
    'shows supplied settlement values, signed cap and project output',
    (tester) async {
      await tester.pumpWidget(
        economyTestApp(child: economySelection(economy: detailedEconomy())),
      );
      await _open(tester);
      final food = find.byKey(const ValueKey('city-balance-food'));
      for (final amount in ['9', '-4', '5']) {
        expect(
          find.descendant(of: food, matching: find.text(amount)),
          findsOneWidget,
        );
      }
      expect(find.text('Food -4'), findsOneWidget);
      expect(find.text('Worked by population ×2'), findsOneWidget);
      expect(_metric('Food surplus', '5'), findsOneWidget);
      expect(_metric('Food after buildings', '7'), findsOneWidget);
      expect(_metric('Food deposited per turn', '8'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        3 / 19,
      );
      expect(_metric('Science cap adjustment', '-3'), findsOneWidget);
      expect(_metric('Total', '12'), findsOneWidget);
      expect(_metric('Core city', 'Firstwatch'), findsOneWidget);
      expect(_metric('Distance from core', '6'), findsOneWidget);
      expect(_metric('Cohesion cost', '3'), findsOneWidget);
      expect(_metric('Production converted', '8'), findsOneWidget);
      expect(_metric('Project output', '4'), findsOneWidget);
      expect(find.text('Disconnected from the core city'), findsOneWidget);
      expect(find.text('Growth in 2 turns at this rate'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keeps read-only inspection available without submitting actions',
    (tester) async {
      var commands = 0;
      await tester.pumpWidget(
        economyTestApp(
          child: economySelection(
            economy: detailedEconomy(),
            enabled: false,
            onCommand: () => commands++,
          ),
        ),
      );
      final management = tester.widget<ButtonStyleButton>(
        find.byKey(const ValueKey('start-worked-hex-management')),
      );
      expect(management.onPressed, isNull);
      await _open(tester);
      expect(find.byType(CityEconomyPanel), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('close-city-economy')));
      await tester.pumpAndSettle();
      expect(find.text('Riverwatch'), findsOneWidget);
      expect(commands, 0);
    },
  );

  testWidgets(
    'refreshes visible values and resets after selection or recipient invalidation',
    (tester) async {
      Widget app(CityEconomyView economy, {bool inspection = true}) =>
          economyTestApp(
            child: economySelection(
              economy: economy,
              hasInspection: inspection,
            ),
          );
      await tester.pumpWidget(app(detailedEconomy()));
      await _open(tester);
      final halted = detailedEconomy(growth: _haltedGrowth);
      await tester.pumpWidget(app(halted));
      expect(find.text('Growth halted'), findsOneWidget);
      expect(find.textContaining('The estimate assumes'), findsNothing);
      expect(find.text('Growth in 2 turns at this rate'), findsNothing);
      await tester.pumpWidget(app(halted, inspection: false));
      expect(find.byType(CityEconomyPanel), findsNothing);
      expect(find.text('Science cap adjustment'), findsNothing);
      await tester.pumpWidget(app(detailedEconomy()));
      expect(find.byType(CityEconomyPanel), findsNothing);
      await _open(tester);
      await tester.pumpWidget(app(detailedEconomy(cityId: 'another-city')));
      expect(find.byType(CityEconomyPanel), findsNothing);
    },
  );

  testWidgets(
    'renders missing ETA and absent project without inventing a conversion',
    (tester) async {
      await tester.pumpWidget(
        economyTestApp(
          child: economySelection(
            economy: detailedEconomy(
              growth: const CityGrowthDetailsView(
                storedFood: 3,
                growthCost: 19,
                populationUpkeep: 4,
                netFood: 0,
                foodAfterBuildings: 0,
                stabilityFoodBonus: 0,
                foodDeposit: 0,
                growthHalted: false,
                estimatedTurns: null,
              ),
              project: null,
            ),
          ),
        ),
      );
      await _open(tester);
      expect(find.text('No growth at the current rate'), findsOneWidget);
      expect(find.textContaining('The estimate assumes'), findsNothing);
      expect(find.text('Project output'), findsNothing);
      expect(find.text('Growth halted'), findsNothing);
    },
  );

  testWidgets('captures gamepad scrolling and closes with B or Escape', (
    tester,
  ) async {
    final navigation = MapGamepadNavigation(
      onOwnerChanged: () {},
      returnToMap: () {},
    );
    addTearDown(navigation.dispose);
    await tester.pumpWidget(
      economyTestApp(
        child: MapGamepadNavigationScope(
          navigation: navigation,
          child: economySelection(economy: detailedEconomy()),
        ),
      ),
    );
    await _open(tester);
    expect(navigation.hasOpenPanel, isTrue);
    final scrollable = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(CityEconomyPanel),
        matching: find.byType(Scrollable),
      ),
    );
    navigation.handleFrame(
      const MapGamepadFrame(cursorStep: MapInputCommand.cursorDown),
    );
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
    navigation.handleCommand(MapInputCommand.cancel);
    await tester.pumpAndSettle();
    expect(find.byType(CityEconomyPanel), findsNothing);
    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(CityEconomyPanel), findsNothing);
    expect(navigation.hasOpenPanel, isFalse);
  });

  for (final locale in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      testWidgets(
        '$locale ${size.width} fits at 200% and localizes every source',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          await tester.pumpWidget(
            economyTestApp(
              locale: locale,
              scale: 2,
              child: economySelection(economy: detailedEconomy()),
            ),
          );
          await _open(tester);
          final copy = CityEconomyCopy.of(
            tester.element(find.byType(CityEconomyPanel)),
          );
          for (final source in CityEconomySourceKindView.values) {
            expect(copy.source(source), isNot('—'));
            expect(copy.source(source), isNot(source.name));
          }
          for (final text in CityEconomyText.values) {
            expect(copy.text(text), isNot('—'));
          }
          final scrollable = tester.state<ScrollableState>(
            find.descendant(
              of: find.byType(CityEconomyPanel),
              matching: find.byType(Scrollable),
            ),
          );
          scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
          await tester.pumpAndSettle();
          expect(
            find.text(copy.text(CityEconomyText.projectOutput)).hitTestable(),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

Finder _metric(String label, String value) => find.byWidgetPredicate(
  (widget) =>
      widget is CityEconomyMetric &&
      widget.label == label &&
      widget.value == value,
);

Future<void> _open(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('open-city-economy'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

const _haltedGrowth = CityGrowthDetailsView(
  storedFood: 3,
  growthCost: 19,
  populationUpkeep: 4,
  netFood: 5,
  foodAfterBuildings: 7,
  stabilityFoodBonus: 1,
  foodDeposit: 0,
  growthHalted: true,
  estimatedTurns: null,
);
