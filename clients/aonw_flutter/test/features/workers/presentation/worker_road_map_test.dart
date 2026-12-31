import 'package:aonw_flutter/features/cities/presentation/city_panel.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/localized_test_app.dart';
import '../../../support/map_test_fixture.dart';

void main() {
  for (final (size, bypass) in [
    (const Size(1024, 768), false),
    (const Size(360, 640), false),
    (const Size(844, 390), false),
    (const Size(390, 844), true),
  ]) {
    testWidgets('map worker reviews a road and confirms once at $size', (
      tester,
    ) async {
      final worker = testVisibleUnit(kind: VisibleUnitKind.worker);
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
      final game = AonwFlameGame();
      final session = _session(worker, plan);
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(
          session,
          activity: _activity(session),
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
      controller.selectUnit(worker.id);
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('worker-road-plan'));
      final confirm = find.byKey(const ValueKey('worker-road-confirm'));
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
      if (bypass) {
        final l10n = tester.element(confirm).aonwL10n;
        expect(
          find.text(l10n.workerBypassTarget('Roma', 1, 0)),
          findsOneWidget,
        );
        expect(find.text(l10n.workerBypassRestored(2)), findsOneWidget);
        expect(find.text(l10n.empireRoadBenefit(0, 0)), findsNothing);
      } else {
        expect(find.text('Road to Port'), findsOneWidget);
      }
      expect(find.textContaining('New segments'), findsOneWidget);
      expect(confirm.hitTestable(), findsOneWidget);
      expect(session.workerCommandCalls, 0);
      final cancel = find.byKey(const ValueKey('cancel-map-decision'));
      expect(cancel.hitTestable(), findsOneWidget);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(confirm, findsNothing);
      expect(
        find.byKey(const ValueKey('open-empire')).hitTestable(),
        findsOneWidget,
      );
      expect(game.world.roadPlanLayer.debugSiteCount, 0);
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pumpAndSettle();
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
    });
  }
}

FakeActivitySession _activity(FakeGameSession session) {
  final initial = session.scene!.player;
  final changed = session.workerResult!.player!;
  return FakeActivitySession(player: initial)
    ..onHistory = (revision, cursor, category) =>
        FakeActivitySession(
          player: revision == initial.stamp.revision ? initial : changed,
        ).activityHistory(
          expectedRevision: revision,
          beforeSequence: cursor,
          category: category,
        );
}

FakeGameSession _session(VisibleUnitView unit, RoadPlanView plan) {
  final cities = [
    testCityView(id: 'west', name: 'Roma', center: (col: 0, row: 0)),
    testCityView(id: 'east', name: 'Port', center: (col: 2, row: 0)),
  ];
  return FakeGameSession.success(
    testMapScene(units: [unit], cities: cities),
    reachableResult: testReachableView(unitId: unit.id),
    cityInspection: testCityInspectionView(cityId: 'west'),
    workerOptionsResult: WorkerOptionsView(
      stamp: testSessionStamp(),
      unitId: unit.id,
      coordinate: unit.coordinate,
      roadPlans: [plan],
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
            coordinate: (col: 1, row: 0),
            workerJob: RoadConstructionJobView(
              target: (col: 1, row: 0),
              remainingTurns: 3,
              totalTurns: 3,
              destination: plan.destination,
              bypass: plan.bypass,
              path: const [(col: 1, row: 0)],
            ),
          ),
        ],
      ),
      automation: null,
    ),
  );
}
