import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/map_unit_action_intent_fixture.dart';
import 'map_unit_action_toolbar_fixture.dart';

void main() {
  for (final action in UnitActionKindView.values) {
    _retainedCallbackTests(action);
  }
  testWidgets(
    'local attack replaces retained routine callbacks before rebuild',
    (tester) async {
      final h = UnitActionToolbarFixture(
        action: UnitActionKindView.skip,
        attackAvailable: true,
      );
      await h.pump(tester);
      final skip = _entry(tester, UnitActionKindView.skip);
      final fortify = _entry(tester, UnitActionKindView.fortify);
      final original = h.ready.interaction.actionDeck!;
      final stamp = h.ready.recipient.stamp;
      tester
          .widget<AonwToolbarButton>(
            find.byKey(const ValueKey('unit-attack-targeting')),
          )
          .onPressed!();
      final decision = h.ready.interaction.attackTargeting;
      expect(decision, isNotNull);
      expect(h.options, same(original.options));
      expect(
        h.ready.interaction.actionDeck!.queryCorrelationId,
        original.queryCorrelationId,
      );
      expect(h.ready.recipient.stamp, same(stamp));
      expect(_entry(tester, UnitActionKindView.skip), same(skip));
      expect(_entry(tester, UnitActionKindView.fortify), same(fortify));
      skip();
      fortify();
      expect(h.actions.commands, isEmpty);
      expect(h.ready.interaction.attackTargeting, same(decision));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(('unit-action', 'skip'))), findsNothing);
      expect(
        find.byKey(const ValueKey(('unit-action', 'fortify'))),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('cancel-attack-targeting')),
        findsOneWidget,
      );
    },
  );
}

void _retainedCallbackTests(UnitActionKindView action) {
  testWidgets('fresh toolbar ${action.name} dispatches once before rebuild', (
    tester,
  ) async {
    final h = UnitActionToolbarFixture(action: action);
    await h.pump(tester);
    await _dispatchFresh(tester, h, action, intentUnitA);
  });

  testWidgets('retained toolbar ${action.name} cannot act on selected B', (
    tester,
  ) async {
    final h = UnitActionToolbarFixture(action: action);
    await h.pump(tester);
    final old = _entry(tester, action);
    await h.selectWithoutRebuild(tester, [intentUnitB]);
    expect(h.ready.interaction.selectedUnitId, intentUnitB);
    expect(_entry(tester, action), same(old));
    old();
    expect(h.actions.commands, isEmpty);
    await tester.pumpAndSettle();
    await _dispatchFresh(tester, h, action, intentUnitB);
  });

  testWidgets(
    'A-B-A rejects retained toolbar ${action.name} with exact cached options',
    (tester) async {
      final h = UnitActionToolbarFixture(action: action);
      await h.pump(tester);
      final old = _entry(tester, action);
      final original = h.ready.interaction.actionDeck!;
      await h.selectWithoutRebuild(tester, [intentUnitB, intentUnitA]);
      final refreshed = h.ready.interaction.actionDeck!;
      expect(refreshed.options, same(original.options));
      expect(refreshed.queryCorrelationId, isNot(original.queryCorrelationId));
      expect(_entry(tester, action), same(old));
      old();
      expect(h.actions.commands, isEmpty);
      await tester.pumpAndSettle();
      await _dispatchFresh(tester, h, action, intentUnitA);
    },
  );

  testWidgets(
    'same-stamp reload rejects retained toolbar ${action.name} before rebuild',
    (tester) async {
      final h = UnitActionToolbarFixture(action: action);
      await h.pump(tester);
      final old = _entry(tester, action);
      final original = h.options;
      final scope = h.controller.clientSessionIdentity;
      await tester.runAsync(() async {
        await h.controller.load();
        h.controller.selectUnit(intentUnitA);
        await pumpEventQueue();
      });
      expect(h.options, same(original));
      expect(h.ready.recipient.stamp, original.stamp);
      expect(h.controller.clientSessionIdentity, isNot(scope));
      expect(_entry(tester, action), same(old));
      old();
      expect(h.actions.commands, isEmpty);
      await tester.pumpAndSettle();
      await _dispatchFresh(tester, h, action, intentUnitA);
    },
  );
}

VoidCallback _entry(WidgetTester tester, UnitActionKindView action) => tester
    .widget<AonwToolbarButton>(
      find.byKey(ValueKey(('unit-action', action.name))),
    )
    .onPressed!;

Future<void> _dispatchFresh(
  WidgetTester tester,
  UnitActionToolbarFixture h,
  UnitActionKindView action,
  String unitId,
) async {
  final fresh = _entry(tester, action);
  fresh();
  fresh();
  if (action.affectsRoad || action.affectsImprovement) {
    await tester.pumpAndSettle();
    expect(h.actions.commands, isEmpty);
    final confirm = find.byKey(
      ValueKey(
        action.affectsRoad
            ? 'road-action-confirm'
            : 'improvement-action-confirm',
      ),
    );
    expect(confirm, findsOneWidget);
    await tester.ensureVisible(confirm);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pump();
  }
  expect(h.actions.commands, hasLength(1));
  final command = h.actions.commands.single;
  expect(command.unitId, unitId);
  expect(command.action, action);
  expect(command.revision, h.ready.recipient.stamp.revision);
  expect(h.ready.interaction.actionDeck!.commandPending, isTrue);
  await h.finishCommand(tester);
}
