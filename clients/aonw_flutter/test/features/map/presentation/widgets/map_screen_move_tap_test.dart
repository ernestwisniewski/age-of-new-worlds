import 'dart:ui' show PointerDeviceKind;

import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('a second ${kind.name} tap below the move pill confirms once', (
      tester,
    ) async {
      const target = (col: 1, row: 0);
      final session = FakeGameSession.success(
        testMapScene(units: [testVisibleUnit()]),
        reachableResult: testReachableView(),
        routeResult: testRoutePlanView(),
        moveResult: MoveUnitResultView.accepted(
          player: PlayerMapView.preview(
            actorPlayerId: 'preview-player',
            stamp: testSessionStamp(revision: 1, stateDigest: 'd' * 64),
            turn: 1,
            pendingAction: null,
            units: [testVisibleUnit(coordinate: target, movementUnits: 8)],
          ),
          execution: testMoveUnitExecutionView(),
        ),
      );
      final controller = MapPresentationController(
        capabilities: testGameSessionCapabilities(session),
      );
      final game = AonwFlameGame();
      addTearDown(controller.dispose);
      await tester.binding.setSurfaceSize(const Size(900, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LocalizedTestApp(
          home: Scaffold(
            body: MapScreen(
              controller: controller,
              flameGameFactory: () => game,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final viewport = find.byKey(const ValueKey('map-viewport'));
      final offset = tester.getTopLeft(viewport);
      final origin = game.debugScreenForHex((col: 0, row: 0))!;
      await tester.tapAt(offset + Offset(origin.x, origin.y), kind: kind);
      await tester.pumpAndSettle();
      final tile = game.debugScreenForHex(target)!;
      final point = offset + Offset(tile.x, tile.y + 8);
      await tester.tapAt(point, kind: kind);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final preview = controller.state as GameSessionReady;
      expect(preview.interaction.route?.target, target);
      expect(preview.recipient.stamp.revision, 0);
      expect(game.world.actionPaletteLayer.debugBounds, isNotNull);

      session.reachableResult = testReachableView(
        revision: 1,
        stateDigest: 'd' * 64,
      );
      await tester.tapAt(point, kind: kind);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final moved = controller.state as GameSessionReady;
      expect(moved.recipient.stamp.revision, 1);
      expect(moved.recipient.units.single.coordinate, target);
      expect(moved.interaction.route, isNull);
      await tester.pumpAndSettle();
      expect(game.world.effectHost.debugCompletedMovementCount, 1);
      expect(game.world.actionPaletteLayer.debugBounds, isNull);
    });
  }
}
