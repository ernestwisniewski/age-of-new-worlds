import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/presentation/worker_improvement_confirmation.dart';
import 'package:aonw_flutter/features/workers/presentation/worker_panel.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

const _confirm = ValueKey('worker-improvement-confirm');

void main() {
  testWidgets(
    'external confirmation is unique and retains exact worker identity',
    (tester) async {
      final actions = <WorkerActionView>[];
      final state = _state();
      final unit = testVisibleUnit(kind: VisibleUnitKind.worker);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              WorkerPanel(
                state: state,
                unit: unit,
                showDecisionActions: false,
                onOpenChanged: (_) {},
                onPreview: (_) {},
                onAction: actions.add,
              ),
              WorkerImprovementConfirmation(
                state: state,
                onAction: actions.add,
              ),
            ],
          ),
        ),
      );
      expect(find.byKey(_confirm), findsOneWidget);
      expect(
        find.byKey(
          const ValueKey(('worker-improvement', FieldImprovementKind.farm)),
        ),
        findsOneWidget,
      );
      expect(find.text('Confirm improvement · Farm'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Confirm improvement · Farm'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_confirm));
      final action = actions.single as ConfirmWorkerImprovementActionView;
      expect(action.unitId, state.options!.unitId);
      expect(action.improvement, FieldImprovementKind.farm);
      semantics.dispose();
    },
  );

  testWidgets(
    'viewer can close inspection when writable dock actions are absent',
    (tester) async {
      final changes = <bool>[];
      await tester.pumpWidget(
        _app(
          WorkerPanel(
            state: _state(),
            unit: testVisibleUnit(kind: VisibleUnitKind.worker),
            readOnly: true,
            showDecisionActions: false,
            onOpenChanged: changes.add,
            onPreview: (_) {},
            onAction: (_) => fail('Read-only inspection must not dispatch.'),
          ),
        ),
      );
      expect(find.byKey(_confirm), findsNothing);
      await tester.tap(find.byKey(const ValueKey('worker-actions-toggle')));
      expect(changes, [false]);
    },
  );

  testWidgets('open preview must still belong to the current worker options', (
    tester,
  ) async {
    final state = _state();
    for (final invalid in [
      state.copyWith(actionsOpen: false),
      state.copyWith(clearPreview: true),
      state.copyWith(clearOptions: true),
      state.copyWith(previewedImprovement: FieldImprovementKind.mine),
      state.copyWith(options: _options('different-worker')),
    ]) {
      await tester.pumpWidget(
        _app(
          WorkerImprovementConfirmation(
            state: invalid,
            onAction: (_) => fail('An invalid preview must not dispatch.'),
          ),
        ),
      );
      expect(find.byKey(_confirm), findsNothing);
    }
  });

  testWidgets(
    'pending, loading, disabled and read-only confirmations do not dispatch',
    (tester) async {
      var commands = 0;
      final state = _state();
      for (final sample in [
        (state: state.copyWith(loading: true), enabled: true, readOnly: false),
        (
          state: state.copyWith(
            inFlightAction: const CancelWorkerJobActionView(
              unitId: 'preview-commander',
            ),
          ),
          enabled: true,
          readOnly: false,
        ),
        (state: state, enabled: false, readOnly: false),
        (state: state, enabled: true, readOnly: true),
      ]) {
        await tester.pumpWidget(
          _app(
            WorkerImprovementConfirmation(
              state: sample.state,
              enabled: sample.enabled,
              readOnly: sample.readOnly,
              onAction: (_) => commands++,
            ),
          ),
        );
        final button = find.byKey(_confirm);
        expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
        await tester.tap(button);
      }
      expect(commands, 0);
    },
  );
}

WorkerState _state() => WorkerState(
  unitId: 'preview-commander',
  actionsOpen: true,
  previewedImprovement: FieldImprovementKind.farm,
  options: _options('preview-commander'),
);

WorkerOptionsView _options(String unitId) => WorkerOptionsView(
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
  canBuildRoad: false,
  automation: null,
);

Widget _app(Widget child) => LocalizedTestApp(home: Scaffold(body: child));
