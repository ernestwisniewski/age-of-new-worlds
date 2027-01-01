import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/map_unit_action_intent_fixture.dart';
import 'map_unit_action_toolbar_fixture.dart';

final _confirm = find.byKey(const ValueKey('road-action-confirm'));
final _cancel = find.byKey(const ValueKey('road-action-cancel'));

Finder _button(UnitActionKindView action) =>
    find.byKey(ValueKey(('unit-action', action.name)));

void main() {
  testWidgets('no extra controls when the engine offers no road action', (
    tester,
  ) async {
    final h = UnitActionToolbarFixture(action: UnitActionKindView.fortify);
    await h.pump(tester);
    expect(_button(UnitActionKindView.pillageRoad), findsNothing);
    expect(_button(UnitActionKindView.repairRoad), findsNothing);
  });
  testWidgets('lack of evidence does not promise zero enemy losses', (
    tester,
  ) async {
    final h = UnitActionToolbarFixture(
      action: UnitActionKindView.pillageRoad,
      roadImpact: (cities: 0, units: 0),
    );
    await h.pump(tester);
    await tester.tap(_button(UnitActionKindView.pillageRoad));
    await tester.pumpAndSettle();
    expect(
      find.text('Visible roads alone show no clear losses.'),
      findsOneWidget,
    );
    expect(find.text('Supplied units'), findsNothing);
    expect(find.text('Cities with a connection bonus'), findsNothing);
    await tester.tap(_cancel);
    await tester.pumpAndSettle();
  });
  testWidgets('a repair can restore movement without restoring any supply', (
    tester,
  ) async {
    final h = UnitActionToolbarFixture(
      action: UnitActionKindView.repairRoad,
      roadImpact: (cities: 0, units: 0),
    );
    await h.pump(tester);
    await tester.tap(_button(UnitActionKindView.repairRoad));
    await tester.pumpAndSettle();
    expect(find.text('Restored by this repair'), findsOneWidget);
    expect(find.text('Supplied units'), findsOneWidget);
    expect(find.text('0'), findsAtLeastNWidgets(2));
    expect(find.textContaining('Estimate based'), findsNothing);
    await tester.tap(_cancel);
    await tester.pumpAndSettle();
  });
  for (final (action, other, label, effect) in [
    (
      UnitActionKindView.pillageRoad,
      UnitActionKindView.repairRoad,
      'Splądruj drogę',
      'Wróg może nadal',
    ),
    (
      UnitActionKindView.repairRoad,
      UnitActionKindView.pillageRoad,
      'Napraw drogę',
      'Zaopatrzenie może wrócić',
    ),
  ]) {
    testWidgets('mobile ${action.name} shows cost and effect before cancel', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final h = UnitActionToolbarFixture(action: action);
      await h.pump(tester, locale: const Locale('pl'));
      expect(_button(other), findsNothing);
      final button = tester.widget<AonwToolbarButton>(_button(action));
      expect(button.tooltip, label);
      expect(button.danger, action == UnitActionKindView.pillageRoad);
      await tester.ensureVisible(_button(action));
      await tester.tap(_button(action));
      await tester.pumpAndSettle();
      expect(find.textContaining(effect), findsOneWidget);
      final repair = action == UnitActionKindView.repairRoad;
      expect(find.text('Miasta z premią za połączenie'), findsOneWidget);
      expect(find.text('Zaopatrywane jednostki'), findsOneWidget);
      expect(find.text(repair ? '+2' : '−2'), findsOneWidget);
      expect(find.text(repair ? '+3' : '−3'), findsOneWidget);
      expect(
        find.textContaining('Szacunek'),
        repair ? findsNothing : findsOneWidget,
      );
      expect(find.text('Ruch · 6 → 0'), findsOneWidget);
      expect(find.text('(0, 0)'), findsOneWidget);
      expect(tester.widget<AonwButton>(_confirm).label, label);
      await tester.ensureVisible(_cancel);
      await tester.pumpAndSettle();
      await tester.tap(_cancel);
      await tester.pumpAndSettle();
      expect(h.actions.commands, isEmpty);
      expect(_confirm, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '${action.name} cannot apply a stale dialog after reselecting',
      (tester) async {
        final h = UnitActionToolbarFixture(action: action);
        await h.pump(tester);
        await tester.tap(_button(action));
        await tester.pumpAndSettle();
        expect(_confirm, findsOneWidget);
        await h.selectWithoutRebuild(tester, [intentUnitB, intentUnitA]);
        await tester.pumpAndSettle();
        expect(_confirm, findsNothing);
        expect(find.text('Supplied units'), findsNothing);
        expect(find.textContaining('The game state changed'), findsOneWidget);
        await tester.tap(_cancel);
        await tester.pumpAndSettle();
        expect(h.actions.commands, isEmpty);
      },
    );

    testWidgets(
      '${action.name} rechecks the intent when confirmation races a new selection',
      (tester) async {
        final h = UnitActionToolbarFixture(action: action);
        await h.pump(tester);
        await tester.tap(_button(action));
        await tester.pumpAndSettle();
        final submit = tester.widget<AonwButton>(_confirm).onPressed!;
        await h.selectWithoutRebuild(tester, [intentUnitB]);
        submit();
        await tester.pumpAndSettle();
        expect(h.actions.commands, isEmpty);
      },
    );
  }
}
