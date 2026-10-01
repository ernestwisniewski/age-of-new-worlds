import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_active_order_callback_fixture.dart';

void main() {
  for (final command in ActiveUnitOrderCancelCommandView.values) {
    testWidgets(
      'fresh ${command.name} callback dispatches once before rebuild',
      (tester) async {
        final h = ActiveOrderCallbackFixture(command);
        await h.pump(tester);
        final callback = _cancel(tester);
        callback();
        callback();
        expect(h.harness.commandCount, 1);
        expect(h.harness.workers.queryCount, 0);
        expect(h.harness.ready.interaction.actionDeck!.commandPending, isTrue);
        await h.finish(tester);
      },
    );

    for (final journey in ['A-B', 'A-B-A', 'reload']) {
      testWidgets(
        'retained ${command.name} callback rejects $journey before rebuild',
        (tester) async {
          final h = ActiveOrderCallbackFixture(command);
          await h.pump(tester);
          final old = _cancel(tester);
          final oldOptions = h.harness.options;
          final oldQuery =
              h.harness.ready.interaction.actionDeck!.queryCorrelationId;
          await h.changeWithoutRebuild(tester, journey);
          if (journey != 'A-B') expect(h.harness.options, same(oldOptions));
          expect(
            h.harness.ready.interaction.actionDeck!.queryCorrelationId,
            isNot(oldQuery),
          );
          expect(_cancel(tester), same(old));
          old();
          expect(h.harness.commandCount, 0);
          expect(h.harness.workers.queryCount, 0);
          await tester.pumpAndSettle();
          final fresh = _cancel(tester);
          fresh();
          fresh();
          expect(h.harness.commandCount, 1);
          await h.finish(tester);
        },
      );
    }
  }
}

VoidCallback _cancel(WidgetTester tester) => tester
    .widget<AonwToolbarButton>(
      find.byKey(const ValueKey(('unit-action', 'cancel'))),
    )
    .onPressed!;
