import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';

void main() {
  for (final mode in MerchantSelectionMode.values) {
    for (final journey in ['A-hex-A', 'reload']) {
      testWidgets(
        'retained saved $mode callback rejects $journey before rebuild',
        (tester) async {
          final h = MerchantToolbarFixture(
            cityCount: 2,
            order: mode == MerchantSelectionMode.tradeRoute
                ? MerchantFixtureOrder.route
                : MerchantFixtureOrder.travel,
          );
          await h.pump(tester);
          final old = _entry(tester, mode);
          final original = h.ready;
          final oldLogistics = original.interaction.unitLogistics!;
          final oldDeck = original.interaction.actionDeck!;
          h.logistics.repeatedOptions[h.unit.id] = oldLogistics.options!;
          await tester.runAsync(() async {
            if (journey == 'reload') {
              await h.controller.load();
            } else {
              h.controller.select((col: 6, row: 6));
              await pumpEventQueue();
              expect(h.ready.interaction.selectedUnitId, isNull);
            }
            h.controller.selectUnit(h.unit.id);
            await pumpEventQueue();
          });
          expect(h.ready.recipient.stamp, original.recipient.stamp);
          expect(
            h.ready.interaction.unitLogistics!.options,
            same(oldLogistics.options),
          );
          expect(
            h.ready.interaction.actionDeck!.options,
            same(oldDeck.options),
          );
          expect(
            h.ready.interaction.actionDeck!.queryCorrelationId,
            isNot(oldDeck.queryCorrelationId),
          );
          expect(_entry(tester, mode), same(old));
          old();
          expect(h.session.unitActionCalls, 0);
          await tester.pumpAndSettle();
          final current = _entry(tester, mode);
          current();
          current();
          expect(h.session.unitActionCalls, 1);
          expect(h.session.lastUnitActionUnitId, h.unit.id);
          await tester.pumpAndSettle();
        },
      );
    }
  }
}

VoidCallback _entry(WidgetTester tester, MerchantSelectionMode mode) => tester
    .widget<AonwToolbarButton>(
      find.byKey(ValueKey(('merchant-mode', mode.name))),
    )
    .onPressed!;
