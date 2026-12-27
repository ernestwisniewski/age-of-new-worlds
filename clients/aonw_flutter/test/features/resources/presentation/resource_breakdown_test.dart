import 'package:aonw_flutter/features/resources/presentation/resource_breakdown_card.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_overlay.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';
import '../../../support/resource_hud_test_host.dart';
import 'resource_test_fixture.dart';

void main() {
  testWidgets(
    'gold and turn details share the same frame and keep raw totals',
    (tester) async {
      String? selectedCity;
      final player = resourcePlayerFixture(
        netPerTurn: -77,
        cities: [testCityView(id: 'city', name: 'Warsaw')],
      );
      for (final kind in [ResourcePopup.gold, ResourcePopup.turn]) {
        await tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: ResourceOverlay(
                player: player,
                open: kind,
                onClose: () {},
                onOpen: null,
                onCity: (value) => selectedCity = value,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final panel = find.byKey(ValueKey('resource-details-${kind.name}'));
        expect(tester.getRect(panel).width, 330);
        expect(tester.getRect(panel).topRight, const Offset(788, 50));
        if (kind == ResourcePopup.gold) {
          expect(
            find.descendant(of: panel, matching: find.text('-77')),
            findsOneWidget,
          );
          expect(find.text('999'), findsOneWidget);
          expect(find.byType(ResourceBreakdownCard), findsNWidgets(4));
          expect(find.text('City income'), findsOneWidget);
          expect(find.text('Projects'), findsNWidgets(2));
          final source = find.text('Warsaw: Wealth');
          await tester.ensureVisible(source);
          await tester.pumpAndSettle();
          await tester.tap(source);
          expect(selectedCity, 'city');
        }
      }
    },
  );

  testWidgets('the science popup keeps its archived anchor and source links', (
    tester,
  ) async {
    String? selectedCity;
    final player = resourcePlayerFixture(
      cities: [testCityView(id: 'city', name: 'Warsaw')],
    );
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: ResourceOverlay(
            player: player,
            open: ResourcePopup.science,
            onClose: () {},
            onOpen: null,
            onCity: (value) => selectedCity = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final popup = find.byKey(const ValueKey('resource-details-science'));
    final rect = tester.getRect(popup);
    expect(rect.width, 330);
    expect(rect.height, lessThanOrEqualTo(380));
    expect(rect.topRight, const Offset(788, 50));
    final close = find.byKey(const ValueKey('close-resource-details'));
    expect(tester.getRect(close).right, rect.right - 12);
    expect(tester.getSize(close), const Size.square(48));
    expect(find.byType(ResourceBreakdownCard), findsNWidgets(2));
    expect(
      find.descendant(of: popup, matching: find.text('+11')),
      findsOneWidget,
    );
    expect(find.text('7 / 31'), findsOneWidget);
    expect(find.text('+6'), findsOneWidget);
    await tester.tap(find.text('+6'));
    expect(selectedCity, 'city');
  });

  testWidgets(
    'portrait sheet respects safe areas, scrolls and dismisses at the top',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        LocalizedTestApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(bottom: 34),
              textScaler: TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: Scaffold(
              body: ResourceHudTestHost(
                player: resourcePlayerFixture(),
                sessionIdentity: 0,
              ),
            ),
          ),
        ),
      );
      final trigger = find.byKey(const ValueKey('resource-stability'));
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      final popup = find.byKey(const ValueKey('resource-details-stability'));
      final rect = tester.getRect(popup);
      expect(rect.left, 10);
      expect(rect.width, 370);
      expect(rect.height, closeTo(844 * 0.72, 0.01));
      expect(rect.bottom, 800);
      expect(find.byType(ResourceBreakdownCard), findsNWidgets(3));
      final close = find.byKey(const ValueKey('close-resource-details'));
      final headerPosition = tester.getRect(close);
      await tester.drag(popup, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(close), headerPosition);
      expect(close.hitTestable(), findsOneWidget);
      await tester.drag(popup, const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(popup, findsOneWidget);
      final handle = find.byKey(const ValueKey('resource-sheet-handle'));
      await tester.ensureVisible(handle);
      await tester.pumpAndSettle();
      await tester.drag(handle, const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('landscape keeps a popover at the portrait breakpoint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(510, 310);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: ResourceHudTestHost(
            player: resourcePlayerFixture(),
            sessionIdentity: 0,
          ),
        ),
      ),
    );
    final trigger = find.byKey(const ValueKey('resource-victory'));
    await tester.ensureVisible(trigger);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final popup = find.byKey(const ValueKey('resource-details-victory'));
    expect(tester.getRect(popup).topRight, const Offset(498, 50));
    expect(tester.getRect(popup).bottom, lessThanOrEqualTo(310));
    expect(find.byKey(const ValueKey('resource-sheet-handle')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
