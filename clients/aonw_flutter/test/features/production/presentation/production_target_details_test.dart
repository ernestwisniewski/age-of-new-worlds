import 'package:aonw_flutter/features/map/presentation/input/map_gamepad_navigation.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'production_banner_fixture.dart';
import 'production_catalog_fixture.dart';
import 'production_details_fixture.dart';

void main() {
  testWidgets(
    'blocked targets remain inspectable and B returns to the catalog',
    (tester) async {
      final navigation = MapGamepadNavigation(
        onOwnerChanged: () {},
        returnToMap: () {},
      );
      addTearDown(navigation.dispose);
      final actions = <ProductionActionView>[];
      await tester.pumpWidget(
        MapGamepadNavigationScope(
          navigation: navigation,
          child: bannerApp(
            options: catalogOptions(),
            enabled: false,
            modal: true,
            onAction: actions.add,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Details: Port'));
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('production-target-details'));
      expect(details, findsOneWidget);
      expect(
        find.descendant(of: details, matching: find.text('LOCKED')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: details, matching: find.text('18 prod.')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: details,
          matching: find.text('Technology: Navigation'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: details,
          matching: find.text('This building is unavailable.'),
        ),
        findsOneWidget,
      );
      expect(actions, isEmpty);
      navigation.handleCommand(MapInputCommand.cancel);
      await tester.pumpAndSettle();
      expect(details, findsNothing);
      expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
      expect(navigation.hasModal, isTrue);
      await tester.tap(find.byTooltip('Details: Granary'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(details, findsNothing);
      expect(find.byKey(const ValueKey('production-modal')), findsOneWidget);
      expect(actions, isEmpty);
    },
  );

  testWidgets(
    'active production keeps the current forecast in the four detail chips',
    (tester) async {
      await tester.pumpWidget(bannerApp(options: bannerOptions(), modal: true));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Details: Workshop').last);
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('production-target-details'));
      for (final text in [
        'In progress',
        '100 prod.',
        '37/100 • 11 turns',
        '7 prod./turn',
      ]) {
        expect(
          find.descendant(of: panel, matching: find.text(text)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: panel, matching: find.text('Available')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'unit details show movement before combat and compare combat stats on one scale',
    (tester) async {
      const size = Size(1024, 768);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        bannerApp(
          options: detailsOptions(
            const UnitProductionTargetView(VisibleUnitKind.warrior),
          ),
          modal: true,
          size: size,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.help_outline));
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('production-target-details'));
      Finder value(String text) =>
          find.descendant(of: panel, matching: find.text(text));
      final combat = tester.getTopLeft(value('2 → 3 (+1)')).dy;
      for (final text in [
        'Available',
        '18 prod.',
        '2 tiles/turn',
        '0/18 • 6 turns',
        '3 prod./turn',
      ]) {
        expect(tester.getBottomLeft(value(text)).dy, lessThan(combat));
      }
      expect(value('2 → 3 (+1)'), findsOneWidget);
      final bars = find.descendant(
        of: panel,
        matching: find.byType(FractionallySizedBox),
      );
      expect(
        tester
            .widgetList<FractionallySizedBox>(bars)
            .map((bar) => bar.widthFactor),
        containsAllInOrder([0.3, 0.1, 1.0, 0.1]),
      );
    },
  );

  testWidgets(
    'inspection reads refreshed options and resets for another city',
    (tester) async {
      const target = BuildingProductionTargetView('workshop');
      await tester.pumpWidget(
        bannerApp(options: detailsOptions(target), modal: true),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Details: Workshop'));
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('production-target-details'));
      expect(
        find.descendant(of: details, matching: find.text('18 prod.')),
        findsOneWidget,
      );
      await tester.pumpWidget(
        bannerApp(options: detailsOptions(target, cost: 27), modal: true),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: details, matching: find.text('27 prod.')),
        findsOneWidget,
      );
      expect(find.text('18 prod.'), findsNothing);
      await tester.pumpWidget(
        bannerApp(
          options: detailsOptions(target, cityId: 'another-city'),
          modal: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(details, findsNothing);
    },
  );

  for (final language in ['en', 'pl', 'de', 'fr', 'es', 'nl']) {
    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      for (final target in const [
        BuildingProductionTargetView('workshop'),
        UnitProductionTargetView(VisibleUnitKind.warrior),
        WonderProductionTargetView('greatLibrary'),
      ]) {
        testWidgets(
          '$language ${target.runtimeType} details fit $size at 200 percent',
          (tester) async {
            await tester.binding.setSurfaceSize(size);
            addTearDown(() => tester.binding.setSurfaceSize(null));
            await tester.pumpWidget(
              bannerApp(
                options: detailsOptions(target),
                modal: true,
                locale: language,
                size: size,
                scale: 2,
              ),
            );
            await tester.pumpAndSettle();
            final help = find.byIcon(Icons.help_outline);
            final catalogScroll = find
                .descendant(
                  of: find.byKey(const ValueKey('production-catalog-scroll')),
                  matching: find.byType(Scrollable),
                )
                .first;
            await tester.scrollUntilVisible(
              help,
              250,
              scrollable: catalogScroll,
            );
            await tester.pumpAndSettle();
            final catalogPosition = tester
                .state<ScrollableState>(catalogScroll)
                .position;
            final catalogOffset = catalogPosition.pixels;
            await tester.tap(help);
            await tester.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('production-target-details')),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
            expect(catalogPosition.pixels, catalogOffset);
            expect(tester.hasRunningAnimations, isFalse);
            await tester.tap(
              find.byKey(const ValueKey('close-production-details')),
            );
            await tester.pumpAndSettle();
            expect(
              find.byKey(const ValueKey('production-target-details')),
              findsNothing,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
