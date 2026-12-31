import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/bypass_review_fixture.dart';
import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  for (final (size, bypass, replacing) in [
    (const Size(1024, 768), false, false),
    (const Size(360, 640), false, false),
    (const Size(844, 390), false, false),
    (const Size(390, 844), true, false),
    (const Size(360, 640), true, true),
    (const Size(1280, 800), true, true),
  ]) {
    testWidgets(
      'map worker reviews and confirms once at $size, replacing $replacing',
      (tester) async {
        final (worker, plan) = _route(bypass: bypass, replacing: replacing);
        final game = AonwFlameGame();
        final session = _session(worker, plan);
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(
            session,
            activity: testWorkerActivity(session),
          ),
        );
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LocalizedTestApp(
            home: MapScreen(
              controller: controller,
              flameGameFactory: () => game,
              onReturnToMenu: size.width == 1024 ? null : () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (replacing) {
          await tester.tap(find.byKey(const ValueKey('turn-route-close')));
          await tester.pumpAndSettle();
        }
        controller.selectUnit(worker.id);
        await tester.pumpAndSettle();
        final open = find.byKey(const ValueKey('worker-road-plan'));
        final confirm = find.byKey(const ValueKey('worker-road-confirm'));
        if (replacing) {
          expect(
            (controller.state as GameSessionReady)
                .interaction
                .hasExclusiveOrder,
            isTrue,
          );
          expect(
            find.byTooltip(tester.element(open).aonwL10n.workerBypassChange),
            findsOneWidget,
          );
        }
        await tester.ensureVisible(open);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        expect(game.world.actionPaletteLayer.debugView, isNull);
        expect(find.byType(CityPanel), findsNothing);
        expect(
          find.byKey(const ValueKey('open-diplomacy')).hitTestable(),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('map-side-rail')), findsNothing);
        expect(
          find.byKey(const ValueKey('open-empire')).hitTestable(),
          findsNothing,
        );
        expect(game.world.roadPlanLayer.debugSiteCount, 1);
        _expectComparison(
          tester,
          confirm,
          bypass: bypass,
          replacing: replacing,
        );
        expect(confirm.hitTestable(), findsOneWidget);
        expect(session.workerCommandCalls, 0);
        final cancel = find.byKey(const ValueKey('cancel-map-decision'));
        expect(cancel.hitTestable(), findsOneWidget);
        await tester.tap(cancel);
        await tester.pumpAndSettle();
        expect(confirm, findsNothing);
        expect(session.workerCommandCalls, 0);
        if (replacing) {
          final state = controller.state as GameSessionReady;
          expect(
            state.recipient.controlledUnitById(worker.id)!.workerJob,
            same(worker.workerJob),
          );
        }
        expect(
          find.byKey(const ValueKey('open-empire')).hitTestable(),
          findsOneWidget,
        );
        expect(game.world.roadPlanLayer.debugSiteCount, replacing ? 2 : 0);
        await tester.ensureVisible(open);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        if (replacing) session.unitActionOptionsResult = _activeJob(1);
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(session.workerCommandCalls, 1);
        expect(
          (session.lastWorkerAction as BuildRoadActionView).plan,
          same(plan),
        );
        expect(
          (controller.state as GameSessionReady)
              .interaction
              .worker
              ?.previewedRoad,
          isNull,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

(VisibleUnitView, RoadPlanView) _route({
  required bool bypass,
  required bool replacing,
}) {
  final worker = testVisibleUnit(
    kind: VisibleUnitKind.worker,
    workerJob: replacing
        ? const RoadConstructionJobView(
            target: (col: 0, row: 0),
            remainingTurns: 1,
            totalTurns: 1,
            destination: 'west',
            path: [(col: 0, row: 0), (col: 0, row: 1), (col: 1, row: 0)],
            bypass: (col: 1, row: 0),
          )
        : null,
  );
  final plan = RoadPlanView(
    destination: bypass ? 'west' : 'east',
    destinationName: bypass ? 'Roma' : 'Port',
    bypass: bypass ? (col: 1, row: 0) : null,
    restoredUnits: bypass ? 2 : 0,
    path: const [(col: 0, row: 0), (col: 1, row: 0)],
    buildHexes: const [(col: 1, row: 0)],
    turns: 3,
    gold: bypass ? 0 : 2,
    supply: bypass ? 0 : 2,
  );
  return (worker, plan);
}

void _expectComparison(
  WidgetTester tester,
  Finder confirm, {
  required bool bypass,
  required bool replacing,
}) {
  if (bypass) {
    final l10n = tester.element(confirm).aonwL10n;
    expect(find.text(l10n.workerBypassTarget('Roma', 1, 0)), findsOneWidget);
    expect(find.text(l10n.workerBypassRestored(2)), findsOneWidget);
    expect(find.text(l10n.empireRoadBenefit(0, 0)), findsNothing);
  } else {
    expect(find.text('Road to Port'), findsOneWidget);
  }
  if (replacing) {
    final l10n = tester.element(confirm).aonwL10n;
    expect(find.text(l10n.workerBypassReason('unsafe')), findsOneWidget);
    expect(find.text(l10n.workerBypassCurrent), findsOneWidget);
    expect(find.textContaining(l10n.turnCountLabel(5)), findsOneWidget);
    expect(find.textContaining(l10n.workerBypassRestored(0)), findsOneWidget);
    expect(find.text(l10n.workerBypassAlternative), findsOneWidget);
    expect(find.text(l10n.workerBypassReplace), findsOneWidget);
  }
  expect(find.textContaining('New segments'), findsNWidgets(replacing ? 2 : 1));
}

UnitActionOptionsView _activeJob(int revision) => testUnitActionOptions(
  stamp: testSessionStamp(revision: revision),
  activeOrder: const ActiveUnitOrderView(
    kind: ActiveUnitOrderKindView.workerJob,
    cancelCommand: ActiveUnitOrderCancelCommandView.workerJobCancel,
    cancellationRejectionCode: null,
  ),
);

FakeGameSession _session(VisibleUnitView unit, RoadPlanView plan) {
  final replacing = unit.workerJob != null;
  final position = replacing ? unit.coordinate : plan.path.last;
  final cities = [
    testCityView(id: 'west', name: 'Roma', center: (col: 0, row: 0)),
    testCityView(id: 'east', name: 'Port', center: (col: 2, row: 0)),
  ];
  return FakeGameSession.success(
    testMapScene(units: [unit], cities: cities),
    reachableResult: testReachableView(unitId: unit.id),
    cityInspection: testCityInspectionView(cityId: 'west'),
    unitActionOptionsResult: replacing ? _activeJob(0) : null,
    workerOptionsResult: WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: unit.id,
      coordinate: unit.coordinate,
      roadPlans: [plan],
      bypassReview: replacing
          ? const BypassReviewView(
              reason: BypassReviewReasonView.unsafe,
              turns: 5,
              segments: 2,
              restoredUnits: 0,
            )
          : null,
      improvements: const [],
      canAssign: false,
      canBuildRoad: false,
      automation: null,
    ),
    workerResult: WorkerCommandResultView.accepted(
      player: PlayerMapView.preview(
        actorPlayerId: unit.ownerPlayerId,
        pendingAction: null,
        stamp: testSessionStamp(revision: 1),
        turn: 1,
        cities: cities,
        units: [
          testVisibleUnit(
            kind: VisibleUnitKind.worker,
            coordinate: position,
            workerJob: RoadConstructionJobView(
              target: position,
              remainingTurns: replacing ? 1 : 3,
              totalTurns: replacing ? 1 : 3,
              destination: plan.destination,
              bypass: plan.bypass,
              path: replacing ? plan.path : [position],
            ),
          ),
        ],
      ),
      automation: null,
    ),
  );
}
