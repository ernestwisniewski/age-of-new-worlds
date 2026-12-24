import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_merchant_toolbar_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

void main() {
  testWidgets('saved Move cancels once without entering local movement', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      queuedMove: const QueuedUnitMoveView(futureTurns: 3),
      isTurnSkipped: true,
      rejectedAction: UnitActionKindView.cancel,
    );
    await fixture.pump(tester);
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(fixture.controller.canToggleMoveTargeting, isFalse);
    final move = tester.widget<AonwToolbarButton>(
      find.byKey(const ValueKey('unit-move-targeting')),
    );
    final skip = tester.widget<AonwToolbarButton>(
      find.byKey(const ValueKey(('unit-action', 'skip'))),
    );
    expect(move.selected, isTrue);
    expect(move.danger, isTrue);
    expect(move.icon, AonwToolbarIconData.close);
    expect(move.showLabel, isTrue);
    expect(find.text(move.tooltip), findsOneWidget);
    expect(move.onPressed, isNotNull);
    expect(skip.selected, isTrue);
    expect(skip.danger, isTrue);

    move.onPressed!();
    move.onPressed!();

    expect(fixture.session.unitActionCalls, 1);
    expect(fixture.session.lastUnitAction, UnitActionKindView.cancel);
    expect(fixture.session.lastUnitActionUnitId, fixture.unit.id);
    expect(
      fixture.session.lastUnitActionExpectedRevision,
      fixture.ready.recipient.stamp.revision,
    );
    expect(fixture.ready.interaction.actionDeck!.commandPending, isTrue);
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(fixture.ready.interaction.route, isNull);
    await tester.pumpAndSettle();
    expect(fixture.session.unitActionCalls, 1);
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(tester.takeException(), isNull);
  });

  for (final futureTurns in <int?>[null, 37]) {
    testWidgets('saved Merchant travel preserves native ETA $futureTurns', (
      tester,
    ) async {
      final fixture = MerchantToolbarFixture(
        cityCount: 1,
        order: MerchantFixtureOrder.travel,
        savedTravelFutureTurns: futureTurns,
      );
      await fixture.pump(tester);
      final options = fixture.ready.interaction.unitLogistics!.options!;
      expect(options.merchantTravelDestinations.single.estimatedTurns, 4);
      final finder = find.byKey(
        const ValueKey(('merchant-mode', 'travelToCity')),
      );
      final travel = tester.widget<AonwToolbarButton>(finder);
      expect(travel.selected, isTrue);
      expect(travel.danger, isTrue);
      expect(travel.onPressed, isNotNull);
      expect(travel.badgeLabel, futureTurns?.toString());
      if (futureTurns != null) {
        expect(
          find.descendant(of: finder, matching: find.text('37')),
          findsOneWidget,
        );
      }
      expect(
        fixture.ready.interaction.unitLogistics!.merchantSelection,
        isNull,
      );
      expect(fixture.session.unitActionCalls, 0);
      expect(fixture.logistics.commands, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}
