import 'package:aonw_flutter/design_system/aonw_theme.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_state.dart';
import 'package:aonw_flutter/features/workers/presentation/worker_panel.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  testWidgets(
    'a resumed bypass identifies the work site instead of promising a road to town',
    (tester) async {
      final unit = testVisibleUnit(
        kind: VisibleUnitKind.worker,
        workerJob: const RoadConstructionJobView(
          target: (col: 0, row: 0),
          remainingTurns: 1,
          totalTurns: 2,
          destination: 'east',
          path: [(col: 0, row: 0), (col: 1, row: 0)],
          bypass: (col: 1, row: 0),
        ),
      );
      final options = WorkerOptionsView(
        stamp: testSessionStamp(),
        unitId: unit.id,
        coordinate: unit.coordinate,
        activeRoadCity: 'Port',
        bypassReview: const BypassReviewView(
          reason: BypassReviewReasonView.onTrack,
          turns: 3,
          restoredUnits: 4,
          segments: 1,
        ),
        improvements: const [],
        canAssign: false,
        canBuildRoad: false,
        automation: null,
      );
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: WorkerPanel(
              unit: unit,
              state: WorkerState(unitId: unit.id, options: options),
              onAction: (_) {},
              onOpenChanged: (_) {},
              onPreview: (_) {},
            ),
          ),
        ),
      );
      final l10n = tester.element(find.byType(WorkerPanel)).aonwL10n;
      expect(find.text(l10n.workerBypassTarget('Port', 1, 0)), findsOneWidget);
      expect(find.text(l10n.workerRoadActive('Port')), findsNothing);
      expect(find.text(l10n.workerBypassReason('onTrack')), findsOneWidget);
      expect(find.textContaining(l10n.workerBypassRestored(4)), findsOneWidget);
      expect(find.byKey(const ValueKey('worker-road-plan')), findsNothing);
      expect(find.byKey(const ValueKey('worker-job-progress')), findsOneWidget);
    },
  );

  for (final (language, width, scale) in [
    ('en', 860.0, 1.0),
    ('pl', 320.0, 2.0),
    ('de', 320.0, 2.0),
  ]) {
    testWidgets('a road plan requires confirmation in $language at $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final commands = <WorkerActionView>[];
      final worker = testVisibleUnit(kind: VisibleUnitKind.worker);
      final plans = [
        _plan('east', 'Port', 4),
        _plan('east', 'Port', 3, bypass: true),
        RoadPlanView.repair(
          path: const [(col: 0, row: 0)],
          turns: 0,
          restoredCities: 1,
          restoredUnits: 2,
        ),
        _plan('south', 'Nowe Miasto nad Pilicą i Dolina Słońca', 7),
      ];
      final options = WorkerOptionsView(
        stamp: testSessionStamp(),
        unitId: worker.id,
        coordinate: worker.coordinate,
        roadPlans: plans,
        improvements: const [],
        canAssign: false,
        canBuildRoad: false,
        automation: null,
      );
      var state = WorkerState(unitId: worker.id, options: options);
      await tester.pumpWidget(
        LocalizedTestApp(
          locale: Locale(language),
          theme: AonwTheme.dark,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 568),
                textScaler: TextScaler.linear(scale),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: StatefulBuilder(
                  builder: (context, setState) => WorkerPanel(
                    state: state,
                    unit: worker,
                    onAction: (action) {
                      if (action case PreviewRoadPlanActionView(:final plan)) {
                        setState(
                          () => state = state.copyWith(
                            actionsOpen: true,
                            previewedRoad: plan,
                          ),
                        );
                      } else {
                        commands.add(action);
                      }
                    },
                    onOpenChanged: (_) {},
                    onPreview: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('worker-road-plan'));
      final confirm = find.byKey(const ValueKey('worker-road-confirm'));
      expect(confirm, findsNothing);
      final l10n = tester.element(open).aonwL10n;
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(state.previewedRoad, same(plans.first));
      expect(find.text(l10n.workerRoadActive('Port')), findsOneWidget);
      expect(find.text(l10n.empireRoadBenefit(2, 2)), findsOneWidget);
      expect(find.textContaining(l10n.workerRoadSegments(1)), findsOneWidget);
      expect(commands, isEmpty);
      final change = find.byKey(const ValueKey('worker-road-destination'));
      await tester.tap(change);
      await tester.pumpAndSettle();
      final bypass = find.byKey(
        const ValueKey(('worker-bypass-target', (col: 1, row: 0))),
      );
      await tester.ensureVisible(bypass);
      await tester.pumpAndSettle();
      await tester.tap(bypass);
      await tester.pumpAndSettle();
      expect(state.previewedRoad, same(plans[1]));
      expect(find.text(l10n.workerBypassTarget('Port', 1, 0)), findsOneWidget);
      expect(find.text(l10n.workerBypassRestored(0)), findsOneWidget);
      expect(find.text(l10n.workerBypassSafety), findsOneWidget);
      expect(find.text(l10n.empireRoadBenefit(2, 2)), findsOneWidget);
      expect(commands, isEmpty);
      await tester.tap(change);
      await tester.pumpAndSettle();
      final repair = find.byKey(
        const ValueKey(('worker-repair-target', (col: 0, row: 0))),
      );
      await tester.ensureVisible(repair);
      await tester.pumpAndSettle();
      await tester.tap(repair);
      await tester.pumpAndSettle();
      expect(state.previewedRoad, same(plans[2]));
      expect(find.text(l10n.roadRepairNow), findsOneWidget);
      expect(find.text(l10n.repairRoadEffect), findsOneWidget);
      expect(find.text(l10n.roadRepairSafety), findsNothing);
      expect(commands, isEmpty);
      await tester.tap(change);
      await tester.pumpAndSettle();
      final south = find.byKey(const ValueKey(('worker-road-target', 'south')));
      await tester.ensureVisible(south);
      await tester.pumpAndSettle();
      await tester.tap(south);
      await tester.pumpAndSettle();
      expect(commands, isEmpty);
      expect(state.previewedRoad, same(plans.last));
      expect(find.textContaining(l10n.turnCountLabel(7)), findsOneWidget);
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      expect((commands.single as BuildRoadActionView).plan, same(plans.last));
      expect(tester.takeException(), isNull);
    });
  }
}

RoadPlanView _plan(String id, String name, int turns, {bool bypass = false}) =>
    RoadPlanView(
      bypass: bypass ? (col: 1, row: 0) : null,
      destination: id,
      destinationName: name,
      path: const [(col: 0, row: 0), (col: 1, row: 0)],
      buildHexes: const [(col: 1, row: 0)],
      turns: turns,
      gold: 2,
      supply: 2,
    );
