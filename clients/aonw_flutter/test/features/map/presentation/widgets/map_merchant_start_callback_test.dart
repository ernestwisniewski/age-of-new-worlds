import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';

const _route = ValueKey(('merchant-mode', 'tradeRoute'));
const _travel = ValueKey(('merchant-mode', 'travelToCity'));

void main() {
  for (final mode in MerchantSelectionMode.values) {
    testWidgets('retained ${mode.name} entry opens before a rebuild', (
      tester,
    ) async {
      final h = MerchantToolbarFixture(cityCount: 1);
      await h.pump(tester);
      final start = _entry(tester, mode);
      start();
      expect(h.ready.interaction.unitLogistics!.merchantSelection!.mode, mode);
      expect(h.logistics.commands, isEmpty);
      expect(h.session.unitActionCalls, 0);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('merchant-destination-picker')),
        findsOneWidget,
      );
    });
  }

  testWidgets(
    'A-B-A rejects retained entry before rebuild despite reused options',
    (tester) async {
      final h = MerchantToolbarFixture(cityCount: 1);
      await h.pump(tester);
      final start = _entry(tester, MerchantSelectionMode.tradeRoute);
      final original = h.ready.interaction.unitLogistics!;
      h.logistics.repeatedOptions[h.unit.id] = original.options!;
      await tester.runAsync(() async {
        h.controller.selectUnit('other-unit');
        await pumpEventQueue();
        h.controller.selectUnit(h.unit.id);
        await pumpEventQueue();
      });
      final refreshed = h.ready.interaction.unitLogistics!;
      expect(refreshed.options, same(original.options));
      expect(refreshed.queryCorrelationId, isNot(original.queryCorrelationId));
      start();
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.logistics.commands, isEmpty);
      await tester.pumpAndSettle();
      _entry(tester, MerchantSelectionMode.tradeRoute)();
      expect(
        h.ready.interaction.unitLogistics!.merchantSelection!.mode,
        MerchantSelectionMode.tradeRoute,
      );
      expect(h.logistics.commands, isEmpty);
    },
  );

  testWidgets(
    'reload rejects retained entry before rebuild with reused options',
    (tester) async {
      final h = MerchantToolbarFixture(cityCount: 1);
      await h.pump(tester);
      final start = _entry(tester, MerchantSelectionMode.tradeRoute);
      final original = h.ready.interaction.unitLogistics!.options!;
      h.logistics.repeatedOptions[h.unit.id] = original;
      await tester.runAsync(() async {
        await h.controller.load();
        h.controller.selectUnit(h.unit.id);
        await pumpEventQueue();
      });
      expect(h.ready.interaction.unitLogistics!.options, same(original));
      start();
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNull);
      expect(h.logistics.commands, isEmpty);
      await tester.pumpAndSettle();
      _entry(tester, MerchantSelectionMode.tradeRoute)();
      expect(h.ready.interaction.unitLogistics!.merchantSelection, isNotNull);
      expect(h.logistics.commands, isEmpty);
    },
  );

  testWidgets('idle entry cannot switch an open selection before rebuild', (
    tester,
  ) async {
    final h = MerchantToolbarFixture(cityCount: 1);
    await h.pump(tester);
    final route = _entry(tester, MerchantSelectionMode.tradeRoute);
    final travel = _entry(tester, MerchantSelectionMode.travelToCity);
    route();
    final active = h.ready.interaction.unitLogistics!.merchantSelection;
    travel();
    route();
    expect(h.ready.interaction.unitLogistics!.merchantSelection, same(active));
    expect(h.logistics.commands, isEmpty);
    await tester.pumpAndSettle();
  });
}

VoidCallback _entry(WidgetTester tester, MerchantSelectionMode mode) => tester
    .widget<AonwToolbarButton>(
      find.byKey(mode == MerchantSelectionMode.tradeRoute ? _route : _travel),
    )
    .onPressed!;
