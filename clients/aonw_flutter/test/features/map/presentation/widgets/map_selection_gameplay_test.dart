import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'map_selection_toolbar_fixture.dart';

SelectionToolbarFixture _warrior() => SelectionToolbarFixture(
  ToolbarSelectionSample.soldier,
  canHeal: false,
  unitName: 'Warrior',
  attack: UnitAttackOptionsView(
    supportsAttack: true,
    rejectionCode: CombatRejectionCodeView.attackerExhausted,
    targets: const [],
  ),
);

void main() {
  for (final visible in [false, true]) {
    testWidgets('selected health takes precedence with visible HP $visible', (
      tester,
    ) async {
      final fixture = SelectionToolbarFixture(
        ToolbarSelectionSample.soldier,
        hasKnownHealth: visible,
        selectedHealth: (7, 11),
      );
      await fixture.pump(tester, hasMenu: true, textScale: 1);
      expect(find.text('Move 6/6 • HP 7/11'), findsOneWidget);
      expect(fixture.session.unitActionCalls, 0);
    });
  }

  testWidgets('opening deck presents movement, attack, skip and fortify', (
    tester,
  ) async {
    final fixture = _warrior();
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    if (!fixture.ready.interaction.moveTargeting) {
      fixture.controller.toggleMoveTargeting();
      await tester.pumpAndSettle();
    }
    expect(fixture.ready.interaction.moveTargeting, isTrue);
    final strip = find.byKey(const ValueKey('map-selection-action-scroll'));
    final buttons = find.descendant(
      of: strip,
      matching: find.byType(AonwToolbarButton),
    );
    expect(
      tester.widgetList<AonwToolbarButton>(buttons).map((w) => w.key),
      const [
        ValueKey('unit-move-targeting'),
        ValueKey('unit-attack-targeting'),
        ValueKey(('unit-action', 'skip')),
        ValueKey(('unit-action', 'fortify')),
      ],
    );
    for (final (index, left) in [81.0, 143.0, 205.0, 261.0].indexed) {
      expect(
        tester.getRect(buttons.at(index)),
        Rect.fromLTWH(left, 664, 48, 48),
      );
    }
    expect(tester.widget<AonwToolbarButton>(buttons.at(1)).onPressed, isNull);
    await tester.tap(buttons.first);
    await tester.pumpAndSettle();
    expect(fixture.ready.interaction.moveTargeting, isFalse);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a destination keeps explicit confirmation and cancel', (
    tester,
  ) async {
    final fixture = _warrior();
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    if (!fixture.ready.interaction.moveTargeting) {
      fixture.controller.toggleMoveTargeting();
      await tester.pumpAndSettle();
    }
    fixture.controller.select((col: 1, row: 0));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('confirm-move')).hitTestable(),
      findsOneWidget,
    );
    final cancel = find.byKey(const ValueKey('cancel-map-decision'));
    expect(cancel.hitTestable(), findsOneWidget);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(fixture.ready.interaction.route, isNull);
    expect(fixture.ready.interaction.selectedUnitId, fixture.unit.id);
    expect(fixture.session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'large-text inspection opens from the keyboard with movement active',
    (tester) async {
      final fixture = _warrior();
      await fixture.pump(tester, hasMenu: true, locale: const Locale('pl'));
      if (!fixture.ready.interaction.moveTargeting) {
        fixture.controller.toggleMoveTargeting();
        await tester.pumpAndSettle();
      }
      final token = find.byKey(
        const ValueKey(('map-selection-context-token', 0)),
      );
      final label = find.descendant(of: token, matching: find.byType(Text));
      Focus.of(tester.element(label)).requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(fixture.ready.inspection, isA<HexInspectionReady>());
      expect(fixture.ready.interaction.moveTargeting, isTrue);
      expect(fixture.session.unitActionCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final index in [0, 1]) {
    testWidgets(
      'unit context control $index opens inspection without an order',
      (tester) async {
        final fixture = _warrior();
        await fixture.pump(tester, hasMenu: true, textScale: 1);
        expect(find.byKey(const ValueKey('inspect-selection')), findsNothing);
        final interaction = fixture.ready.interaction;
        final token = find.byKey(
          ValueKey(('map-selection-context-token', index)),
        );
        await tester.ensureVisible(token);
        await tester.pumpAndSettle();
        await tester.tap(token);
        await tester.pumpAndSettle();
        expect(fixture.ready.inspection, isA<HexInspectionReady>());
        expect(fixture.ready.interaction, same(interaction));
        expect(fixture.inspection.requests, [
          (revision: 0, coordinate: fixture.unit.coordinate),
        ]);
        expect(fixture.session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
