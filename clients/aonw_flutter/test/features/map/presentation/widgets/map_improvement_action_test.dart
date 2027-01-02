import 'package:aonw_flutter/design_system/widgets/aonw_button.dart';
import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../application/map_unit_action_intent_fixture.dart';
import 'map_unit_action_toolbar_fixture.dart';

final _confirm = find.byKey(const ValueKey('improvement-action-confirm'));
final _cancel = find.byKey(const ValueKey('improvement-action-cancel'));
Finder _button(UnitActionKindView action) =>
    find.byKey(ValueKey(('unit-action', action.name)));

const _raid = ImprovementImpactView(
  action: UnitActionKindView.pillageImprovement,
  improvement: FieldImprovementKind.farm,
  yields: YieldValueView(food: 3, production: 0, gold: 0, defense: 0),
);
const _repair = ImprovementImpactView(
  action: UnitActionKindView.repairImprovement,
  improvement: FieldImprovementKind.oilWell,
  yields: YieldValueView(food: 0, production: 2, gold: 0, defense: 0),
  resource: MapResource.oil,
  amountPerTurn: 1,
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final impact in [_raid, _repair]) {
    final action = impact.action;
    testWidgets(
      'mobile ${action.name} previews only the tile and consumes no movement on cancel',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 720));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final h = UnitActionToolbarFixture(
          action: action,
          improvementImpact: impact,
        );
        await h.pump(tester, locale: const Locale('pl'));
        final button = tester.widget<AonwToolbarButton>(_button(action));
        expect(button.danger, action.isPillage);
        expect(
          button.tooltip,
          action.isPillage ? 'Splądruj ulepszenie' : 'Napraw ulepszenie',
        );
        await _tap(tester, _button(action));
        expect(find.text('Ruch · 6 → 0'), findsOneWidget);
        expect(find.text(action.isPillage ? '−3' : '+2'), findsOneWidget);
        expect(
          find.text('+1'),
          action.isPillage ? findsNothing : findsOneWidget,
        );
        expect(
          find.textContaining(' na turę'),
          action.isPillage ? findsNothing : findsOneWidget,
        );
        await _tap(tester, _cancel);
        expect(h.actions.commands, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'road and tile actions coexist and dispatch only the chosen target',
    (tester) async {
      final h = UnitActionToolbarFixture(
        action: UnitActionKindView.pillageRoad,
        improvementImpact: _raid,
      );
      await h.pump(tester);
      await _tap(tester, _button(UnitActionKindView.pillageRoad));
      expect(find.text('−3'), findsOneWidget);
      expect(find.text('Supplied units'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('road-action-cancel')));
      await _tap(tester, _button(_raid.action));
      expect(find.text('Supplied units'), findsNothing);
      expect(find.text('Farm'), findsOneWidget);
      await tester.ensureVisible(_confirm);
      await tester.pumpAndSettle();
      await tester.tap(_confirm);
      await tester.pump();
      expect(h.actions.commands.single.action, _raid.action);
      expect(h.actions.commands.single.unitId, intentUnitA);
      await h.finishCommand(tester);
    },
  );

  testWidgets(
    'a worker selection change invalidates the displayed repair forecast',
    (tester) async {
      final h = UnitActionToolbarFixture(
        action: _repair.action,
        improvementImpact: _repair,
      );
      await h.pump(tester);
      await _tap(tester, _button(_repair.action));
      final submit = tester.widget<AonwButton>(_confirm).onPressed!;
      await h.selectWithoutRebuild(tester, [intentUnitB]);
      submit();
      await tester.pumpAndSettle();
      expect(h.actions.commands, isEmpty);
    },
  );
}
