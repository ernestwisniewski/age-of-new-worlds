import 'dart:async';

import 'package:aonw_flutter/features/empire/application/empire_overview_state.dart';
import 'package:aonw_flutter/features/empire/read_model/empire_overview_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/localized_test_app.dart';
import '../../support/map_test_fixture.dart';

void main() {
  testWidgets(
    'showing a road blockade preserves the selected unit and issues no orders',
    (tester) async {
      const hex = (col: 2, row: 1);
      final scene = testMapScene(
        units: [testVisibleUnit()],
        roads: const [
          RoadView(
            coordinate: hex,
            condition: TransportConditionView.operational,
            network: RoadNetworkStatusView.blockaded,
          ),
        ],
      );
      final port = FakeEmpireOverviewSession(player: scene.player);
      final session = FakeGameSession.success(
        scene,
        reachableResult: testReachableView(),
      );
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session, empire: port),
      );
      addTearDown(controller.dispose);
      await tester.binding.setSurfaceSize(const Size(1024, 768));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(home: MapScreen(controller: controller)),
      );
      await tester.pumpAndSettle();
      controller.selectUnit('preview-commander');
      await tester.pumpAndSettle();
      final selected = (controller.state as GameSessionReady).interaction;
      for (final key in const <Key>[
        ValueKey('open-empire'),
        ValueKey(('empire-filter', 'economy')),
        ValueKey('empire-road-network'),
        ValueKey(('empire-road-blockade', hex)),
      ]) {
        final item = find.byKey(key);
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('close-empire')), findsNothing);
      expect(
        (controller.state as GameSessionReady).interaction,
        same(selected),
      );
      expect(session.endTurnCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  for (final replay in [false, true]) {
    testWidgets(
      'empire opens on demand and Escape preserves selection; replay=$replay',
      (tester) async {
        final scene = testMapScene(units: [testVisibleUnit()]);
        final port = FakeEmpireOverviewSession(player: scene.player);
        final session = FakeGameSession.success(
          scene,
          reachableResult: testReachableView(),
        );
        final capabilities = testGameSessionCapabilities(session, empire: port);
        final controller = MapPresentationController(
          capabilities: replay
              ? capabilities.forViewer(map: session)
              : capabilities,
        );
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(const Size(1024, 768));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LocalizedTestApp(home: MapScreen(controller: controller)),
        );
        await tester.pumpAndSettle();
        controller.selectUnit('preview-commander');
        await tester.pumpAndSettle();
        expect(port.requests, isEmpty);
        final selected = (controller.state as GameSessionReady).interaction;
        await tester.tap(find.byKey(const ValueKey('open-empire')));
        await tester.pumpAndSettle();
        expect(port.requests, [0]);
        expect(
          (controller.state as GameSessionReady).empireOverview,
          isA<EmpireOverviewReady>(),
        );
        await tester.pump(const Duration(seconds: 3));
        expect(port.requests, [0]);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('close-empire')), findsNothing);
        expect((controller.state as GameSessionReady).empireOverview, isNull);
        expect(
          (controller.state as GameSessionReady).interaction,
          same(selected),
        );
        expect(session.endTurnCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'inspection preserves pending research and ignores a response after close',
    (tester) async {
      final scene = testMapScene(
        pendingAction: const PendingResearchSelectionView(),
      );
      final pending = Completer<EmpireOverviewView>();
      final port = FakeEmpireOverviewSession(
        player: scene.player,
        onInspect: (_) => pending.future,
      );
      final session = FakeGameSession.success(scene);
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session, empire: port),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        LocalizedTestApp(home: MapScreen(controller: controller)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('open-empire')));
      await tester.pump();
      expect(find.byKey(const ValueKey('close-empire')), findsOneWidget);
      expect(
        (controller.state as GameSessionReady).recipient.pendingAction,
        isA<PendingResearchSelectionView>(),
      );
      expect(
        find.byKey(const ValueKey('close-empire')).hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('close-empire')));
      await tester.pump();
      pending.complete(testEmpireOverview(scene.player));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect((controller.state as GameSessionReady).empireOverview, isNull);
      expect(
        (controller.state as GameSessionReady).recipient.pendingAction,
        isA<PendingResearchSelectionView>(),
      );
      expect(find.byKey(const ValueKey('close-empire')), findsNothing);
      expect(session.researchCancellationCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
