import 'package:aonw_flutter/design_system/widgets/aonw_toolbar_button.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/presentation/worker_panel.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets('toolbar forwards road and automation options from the engine', (
    tester,
  ) async {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    const automation = WorkerAutomationOptionView(
      target: (col: 2, row: 1),
      action: ImproveWorkerAutomationActionView(
        improvement: FieldImprovementKind.mine,
      ),
      movementCostUnits: 8,
      metrics: WorkerAutomationMetricsView(
        tilesExamined: 3,
        legalityEvaluations: 5,
        routesPlanned: 2,
      ),
    );
    final commands = <WorkerActionView>[];
    var opened = false;
    await tester.pumpWidget(
      _toolbar(
        unit: unit,
        state: WorkerState(
          unitId: unit.id,
          options: _options(unit.id, automation: automation),
        ),
        onAction: commands.add,
        onOpenChanged: (value) => opened = value,
      ),
    );

    expect(find.byType(AonwToolbarButton), findsNWidgets(3));
    expect(
      tester
          .widgetList<AonwToolbarButton>(find.byType(AonwToolbarButton))
          .map((button) => button.icon),
      [
        AonwToolbarIconData.production,
        AonwToolbarIconData.road,
        AonwToolbarIconData.autoWork,
      ],
    );
    expect(find.byTooltip('Assign to hex'), findsNothing);
    await tester.tap(find.byTooltip('Build road · 2 turns'));
    expect(commands.single, isA<BuildRoadActionView>());
    await tester.tap(find.byTooltip('Automate · Southeast · Mine'));
    final action = commands.last as AutomateWorkerActionView;
    expect(action.unitId, unit.id);
    expect(action.option, same(automation));
    await tester.tap(find.byKey(const ValueKey('worker-actions-toggle')));
    expect(opened, isTrue);
    expect(commands, hasLength(2));
  });

  testWidgets('automation tooltip previews the scaled cost before sending', (
    tester,
  ) async {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    const option = WorkerAutomationOptionView(
      target: (col: 2, row: 1),
      action: ImproveWorkerAutomationActionView(
        improvement: FieldImprovementKind.mine,
      ),
      movementCostUnits: 7,
      metrics: WorkerAutomationMetricsView(
        tilesExamined: 3,
        legalityEvaluations: 5,
        routesPlanned: 2,
      ),
    );
    final commands = <WorkerActionView>[];
    await tester.pumpWidget(
      _toolbar(
        unit: unit,
        state: WorkerState(
          unitId: unit.id,
          options: _options(unit.id, automation: option),
        ),
        movementUnitsPerPoint: 2,
        onAction: commands.add,
        onOpenChanged: (_) {},
      ),
    );
    const message = 'Automate · Southeast · Mine · 3.5 movement points';
    final control = find.byTooltip(message);
    await tester.longPress(control);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(message, findRichText: true), findsOneWidget);
    expect(commands, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(control);
    expect((commands.single as AutomateWorkerActionView).option, same(option));
    await tester.pumpAndSettle();
  });

  testWidgets('viewer toolbar allows inspection and disables commands', (
    tester,
  ) async {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    var opened = false;
    final commands = <WorkerActionView>[];
    await tester.pumpWidget(
      _toolbar(
        unit: unit,
        state: WorkerState(unitId: unit.id, options: _options(unit.id)),
        readOnly: true,
        onAction: commands.add,
        onOpenChanged: (value) => opened = value,
      ),
    );
    final road = tester.widget<AonwToolbarButton>(
      find.byKey(
        ValueKey((
          'worker-action',
          BuildRoadActionView,
          'Build road · 2 turns',
        )),
      ),
    );
    expect(road.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('worker-actions-toggle')));
    expect(opened, isTrue);
    expect(commands, isEmpty);
  });

  testWidgets('toolbar suppresses commands during improvement selection', (
    tester,
  ) async {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    await tester.pumpWidget(
      _toolbar(
        unit: unit,
        state: WorkerState(
          unitId: unit.id,
          options: _options(unit.id),
          actionsOpen: true,
        ),
        onAction: (_) {},
        onOpenChanged: (_) {},
      ),
    );
    expect(find.byType(AonwToolbarButton), findsNothing);
  });

  testWidgets('pending command disables the compact controls', (tester) async {
    final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
    await tester.pumpWidget(
      _toolbar(
        unit: unit,
        state: WorkerState(
          unitId: unit.id,
          options: _options(unit.id),
          inFlightAction: BuildRoadActionView(unitId: unit.id),
        ),
        onAction: (_) {},
        onOpenChanged: (_) {},
      ),
    );
    for (final control in tester.widgetList<AonwToolbarButton>(
      find.byType(AonwToolbarButton),
    )) {
      expect(control.onPressed, isNull);
    }
  });

  testWidgets(
    'panel retains choices and errors with ordinary commands hidden',
    (tester) async {
      final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
      FieldImprovementKind? preview;
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: WorkerPanel(
              unit: unit,
              state: WorkerState(
                unitId: unit.id,
                options: _options(unit.id),
                actionsOpen: true,
                failure: const WorkerFailureView(
                  WorkerFailureCode.requestFailed,
                ),
              ),
              showCommands: false,
              showDecisionActions: false,
              onAction: (_) {},
              onOpenChanged: (_) {},
              onPreview: (value) => preview = value,
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('worker-actions-toggle')), findsNothing);
      expect(find.text('Build road'), findsNothing);
      expect(
        find.byKey(const ValueKey('worker-improvement-confirm')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('worker-error')), findsOneWidget);
      await tester.tap(
        find.byKey(
          const ValueKey(('worker-improvement', FieldImprovementKind.farm)),
        ),
      );
      expect(preview, FieldImprovementKind.farm);
    },
  );
}

Widget _toolbar({
  required VisibleUnitView unit,
  required WorkerState state,
  required ValueChanged<bool> onOpenChanged,
  required ValueChanged<WorkerActionView> onAction,
  bool readOnly = false,
  int? movementUnitsPerPoint,
}) => LocalizedTestApp(
  home: Scaffold(
    body: Builder(
      builder: (context) => FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Wrap(
          children: WorkerPanel.toolbarActions(
            context,
            unit: unit,
            state: state,
            movementUnitsPerPoint: movementUnitsPerPoint,
            readOnly: readOnly,
            onOpenChanged: onOpenChanged,
            onAction: onAction,
            onPreview: (_) {},
          ),
        ),
      ),
    ),
  ),
);

WorkerOptionsView _options(
  String unitId, {
  WorkerAutomationOptionView? automation,
}) => WorkerOptionsView(
  stamp: testSessionStamp(),
  unitId: unitId,
  coordinate: (col: 0, row: 0),
  improvements: const [
    WorkerImprovementOptionView(
      improvement: FieldImprovementKind.farm,
      buildTurns: 3,
    ),
  ],
  canAssign: false,
  canBuildRoad: true,
  roadBuildTurns: 2,
  automation: automation,
);
