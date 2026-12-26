import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/combat/read_model/combat_view.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_selection_action_strip.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/attack_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';
import 'map_merchant_toolbar_fixture.dart';
import 'map_selection_toolbar_fixture.dart';

final _commands = find.descendant(
  of: find.byType(MapSelectionActionStrip),
  matching: find.byType(AonwToolbarButton),
);
final _attack = find.byKey(const ValueKey('unit-attack-targeting'));
final _fortify = find.byKey(const ValueKey(('unit-action', 'fortify')));
final _skip = find.byKey(const ValueKey(('unit-action', 'skip')));

void main() {
  for (final kind in VisibleUnitKind.values) {
    testWidgets('live orders for a healthy ${kind.name}', (tester) async {
      await _selectUnit(tester, kind);
      final icons = _expectedIcons(kind);
      final buttons = tester.widgetList<AonwToolbarButton>(_commands);
      expect(buttons.map((button) => button.icon), icons);
      expect(_commands.hitTestable(), findsNWidgets(icons.length));
      for (final button in buttons) {
        expect(button.onPressed, isNotNull, reason: button.tooltip);
        expect(button.iconOverlay, isNull, reason: button.tooltip);
        final rect = tester.getRect(find.byKey(button.key!));
        expect(rect.shortestSide, greaterThanOrEqualTo(48));
      }
      final fortify = tester.widget<AonwToolbarButton>(_fortify);
      final l10n = tester.element(_fortify).aonwL10n;
      expect(fortify.tooltip, contains(l10n.unitOrderHint('fortify')));
      expect(tester.widget<AonwToolbarButton>(_skip).selected, isFalse);
      if (icons.contains(AonwToolbarIconData.crossedSwords)) {
        final attack = tester.widget<AonwToolbarButton>(_attack);
        expect(attack.tooltip, contains(l10n.unitOrderHint('noTarget')));
        expect(attack.badgeLabel, isNull);
        await tester.tap(_attack);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('attack-targeting-instruction')),
          findsOneWidget,
        );
      } else {
        expect(_attack, findsNothing);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an explicit unsupported attack overrides the warrior sample', (
    tester,
  ) async {
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      attack: const UnitAttackOptionsView.unavailable(),
    );
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    expect(_attack, findsNothing);
    expect(_fortify.hitTestable(), findsOneWidget);
    expect(fixture.controller.canStartAttackTargeting, isFalse);
  });

  testWidgets('a blocked attack stays visible and preserves its reason', (
    tester,
  ) async {
    final blocked = UnitAttackOptionsView(
      supportsAttack: true,
      rejectionCode: CombatRejectionCodeView.attackerExhausted,
      targets: const [],
    );
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      attack: blocked,
    );
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    expect(
      fixture.ready.interaction.actionDeck!.options!.attack,
      same(blocked),
    );
    final button = tester.widget<AonwToolbarButton>(_attack);
    expect(button.icon, AonwToolbarIconData.crossedSwords);
    expect(button.onPressed, isNull);
    final l10n = tester.element(_attack).aonwL10n;
    expect(
      button.tooltip,
      contains(l10n.unitActionFailure('combatFailureAttackerExhausted')),
    );
    expect(fixture.controller.canStartAttackTargeting, isFalse);
  });

  testWidgets('a disclosed target replaces the empty-range hint with a badge', (
    tester,
  ) async {
    final target = attackTestTarget();
    final fixture = SelectionToolbarFixture(
      ToolbarSelectionSample.soldier,
      attack: attackTestOptions(targets: [target]).attack,
      additionalUnits: [
        testVisibleUnit(
          id: target.target.id,
          ownerPlayerId: 'other',
          coordinate: target.coordinate,
        ),
      ],
    );
    await fixture.pump(tester, hasMenu: true, textScale: 1);
    final button = tester.widget<AonwToolbarButton>(_attack);
    expect(button.tooltip, tester.element(_attack).aonwL10n.combatAttackAction);
    expect(button.badgeLabel, '1');
    expect(button.onPressed, isNotNull);
    expect(button.prominent, isTrue);
    expect(
      find.descendant(of: _attack, matching: find.text('1')),
      findsOneWidget,
    );
  });
}

Future<void> _selectUnit(WidgetTester tester, VisibleUnitKind kind) async {
  if (kind == VisibleUnitKind.merchant) {
    final fixture = MerchantToolbarFixture(cityCount: 2);
    await fixture.pump(tester, hasMenu: true);
    expect(fixture.unit.kind, kind);
    expect(fixture.logistics.queries, greaterThan(0));
    return;
  }
  final fixture = SelectionToolbarFixture(
    kind == VisibleUnitKind.worker
        ? ToolbarSelectionSample.worker
        : ToolbarSelectionSample.soldier,
    kind: kind,
    unitName: kind.name,
  );
  await fixture.pump(tester, hasMenu: true, textScale: 1);
  expect(fixture.unit.kind, kind);
  final options = fixture.ready.interaction.actionDeck!.options!;
  expect(options.hitPoints, isNotNull);
  expect(options.hitPoints, options.maximumHitPoints);
  expect(options.canHeal, isFalse);
  if (kind == VisibleUnitKind.settler) {
    expect(
      find.byKey(const ValueKey('open-city-founding')).hitTestable(),
      findsOneWidget,
    );
    expect(_fortify, findsNothing);
    await tester.tap(find.byKey(const ValueKey('more-unit-actions')));
    await tester.pumpAndSettle();
  }
}

List<AonwToolbarIconData> _expectedIcons(VisibleUnitKind kind) {
  const civilians = {
    VisibleUnitKind.settler,
    VisibleUnitKind.worker,
    VisibleUnitKind.merchant,
  };
  return [
    if (kind == VisibleUnitKind.settler) AonwToolbarIconData.foundCity,
    if (kind == VisibleUnitKind.merchant) ...[
      AonwToolbarIconData.commerce,
      AonwToolbarIconData.city,
    ] else
      AonwToolbarIconData.move,
    if (!civilians.contains(kind)) AonwToolbarIconData.crossedSwords,
    if (kind == VisibleUnitKind.commander) AonwToolbarIconData.army,
    if (kind == VisibleUnitKind.scout) AonwToolbarIconData.visibility,
    if (kind == VisibleUnitKind.worker) ...[
      AonwToolbarIconData.production,
      AonwToolbarIconData.workedHexes,
      AonwToolbarIconData.road,
      AonwToolbarIconData.autoWork,
    ],
    AonwToolbarIconData.defense,
    AonwToolbarIconData.skipTurn,
  ];
}
