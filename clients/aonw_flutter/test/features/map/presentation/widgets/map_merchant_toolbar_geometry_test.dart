import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/presentation/merchant_destination_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(1440, 900)]) {
    testWidgets('20 named destinations fit $size PL200 with pinned cancel', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture();
      await fixture.pump(tester, size: size, scale: 2);
      await fixture.open(tester);
      final first = find.byKey(
        merchantDestinationKey(MerchantSelectionMode.tradeRoute, 'city-0'),
      );
      final close = find.byKey(const ValueKey('cancel-merchant-selection'));
      final scroll = find.byKey(const ValueKey('merchant-detail-scroll'));
      expect(first.hitTestable(), findsOneWidget);
      expect(close.hitTestable(), findsOneWidget);
      final pinned = tester.getRect(close);
      await tester.drag(scroll, const Offset(0, -1800));
      await tester.pumpAndSettle();
      final last = find.byKey(
        merchantDestinationKey(MerchantSelectionMode.tradeRoute, 'city-19'),
      );
      await tester.scrollUntilVisible(
        last,
        220,
        scrollable: find.descendant(
          of: scroll,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(tester.getRect(close), pinned);
      expect(close.hitTestable(), findsOneWidget);
      expect(
        find.byKey(const ValueKey('end-turn')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.widget<AonwToolbarButton>(close).onPressed, isNotNull);
      expect(fixture.logistics.commands, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  for (final bottom in [0.0, 21.0, 24.0]) {
    testWidgets(
      'landscape PL200 shows complete first city with inset $bottom',
      (tester) async {
        tester.view.padding = FakeViewPadding(bottom: bottom);
        addTearDown(tester.view.resetPadding);
        final fixture = MerchantToolbarFixture();
        await fixture.pump(tester, size: const Size(667, 375), scale: 2);
        await fixture.open(tester);
        final first = find.byKey(
          merchantDestinationKey(MerchantSelectionMode.tradeRoute, 'city-0'),
        );
        final scroll = find.byKey(const ValueKey('merchant-detail-scroll'));
        final firstRect = tester.getRect(first);
        final scrollRect = tester.getRect(scroll);
        expect(firstRect.height, greaterThanOrEqualTo(48));
        expect(firstRect.top, greaterThanOrEqualTo(scrollRect.top));
        expect(firstRect.bottom, lessThanOrEqualTo(scrollRect.bottom));
        expect(first.hitTestable(), findsOneWidget);
        final cancel = find.byKey(const ValueKey('cancel-merchant-selection'));
        final turn = find.byKey(const ValueKey('end-turn'));
        expect(cancel.hitTestable(), findsOneWidget);
        expect(turn.hitTestable(), findsOneWidget);
        expect(tester.getRect(turn).bottom, lessThanOrEqualTo(375 - bottom));
        final row = tester.widget<MerchantDestinationRow>(first);
        expect(row.cost, '3 PR');
        expect(row.eta, '7 tur');
        final pinned = tester.getRect(cancel);
        await tester.drag(scroll, const Offset(0, -1800));
        await tester.pumpAndSettle();
        final last = find.byKey(
          merchantDestinationKey(MerchantSelectionMode.tradeRoute, 'city-19'),
        );
        expect(last.hitTestable(), findsOneWidget);
        expect(cancel.hitTestable(), findsOneWidget);
        expect(tester.getRect(cancel), pinned);
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(find.byType(MerchantDestinationRow), findsNothing);
        expect(fixture.logistics.commands, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
