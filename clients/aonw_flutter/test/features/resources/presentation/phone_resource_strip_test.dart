import 'package:aonw_flutter/design_system/widgets/aonw_hud_frame.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_overlay.dart';
import 'package:aonw_flutter/features/resources/presentation/resource_strip.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import '../../../support/localized_test_app.dart';
import 'resource_test_fixture.dart';

void main() {
  testWidgets('menu and counters have separate targets inside safe insets', (
    tester,
  ) async {
    _screen(tester, const Size(320, 680));
    tester.view.padding = const FakeViewPadding(left: 12, top: 25, right: 8);
    addTearDown(tester.view.resetPadding);
    var clicks = 0;
    await tester.pumpWidget(_app(const Locale('pl'), () => clicks++));
    final bar = find.byKey(const ValueKey('map-resource-bar'));
    final menu = find.byKey(const ValueKey('test-menu'));
    expect(tester.getRect(bar), const Rect.fromLTWH(24, 37, 276, 50));
    expect(tester.getSize(menu), const Size.square(50));
    expect(
      find.descendant(of: bar, matching: find.byType(Scrollable)),
      findsNothing,
    );
    final gold = find.byKey(const ValueKey('resource-gold'));
    expect(tester.getRect(gold).overlaps(tester.getRect(menu)), isFalse);
    await tester.tap(menu);
    expect(clicks, 1);
    await tester.tap(gold);
    await tester.pumpAndSettle();
    final popup = find.byKey(const ValueKey('resource-details-gold'));
    expect(popup, findsOneWidget);
    await tester.tapAt(tester.getCenter(menu));
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    expect(clicks, 1);
  });

  testWidgets('turn opens strategic resources and victory from the same bar', (
    tester,
  ) async {
    _screen(tester, const Size(390, 844));
    await tester.pumpWidget(_app(const Locale('pl'), () {}));
    final turn = find.byKey(const ValueKey('resource-turn'));
    expect(
      find.descendant(of: turn, matching: find.textContaining('Tura ')),
      findsOneWidget,
    );
    for (final kind in ['resources', 'victory']) {
      final target = find.byKey(ValueKey('resource-$kind'));
      expect(target, findsNothing);
      await tester.tap(turn);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('resource-details-$kind')), findsOneWidget);
      expect(find.byKey(const ValueKey('resource-details-turn')), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });

  for (final locale in AonwLocalizations.supportedLocales) {
    testWidgets('large counters remain reachable in ${locale.languageCode}', (
      tester,
    ) async {
      _screen(tester, const Size(390, 844));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app(locale, () {}, treasury: 1234567));
      final compact = NumberFormat.compact(locale: locale.toString());
      final gold = find.byKey(const ValueKey('resource-gold'));
      expect(
        find.descendant(of: gold, matching: find.text(compact.format(1234567))),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(gold).getSemanticsData().label,
        contains('1234567'),
      );
      for (final size in [
        const Size(390, 844),
        const Size(667, 375),
        const Size(1440, 900),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final bar = tester.getRect(
          find.byKey(const ValueKey('map-resource-bar')),
        );
        expect(bar.width, (size.width - 24).clamp(0, 600));
        for (final kind in ['gold', 'science', 'stability', 'turn']) {
          final target = find.byKey(ValueKey('resource-$kind'));
          expect(target.hitTestable(), findsOneWidget);
          expect(tester.getSize(target).height, 50);
          expect(tester.getSize(target).width, greaterThanOrEqualTo(48));
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}

void _screen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _app(Locale locale, VoidCallback onMenu, {int treasury = 29}) {
  ResourcePopup? current;
  return LocalizedTestApp(
    locale: locale,
    home: Material(
      child: AonwHudFrame(
        hasMenu: true,
        hasGuide: false,
        child: StatefulBuilder(
          builder: (context, update) => ResourceOverlay(
            menu: InkWell(key: const ValueKey('test-menu'), onTap: onMenu),
            player: resourcePlayerFixture(treasury: treasury, netPerTurn: 3),
            open: current,
            onOpen: (kind) =>
                update(() => current = current == kind ? null : kind),
            onClose: () => update(() => current = null),
          ),
        ),
      ),
    ),
  );
}
