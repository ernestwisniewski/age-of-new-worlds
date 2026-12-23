import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/hex_inspection_test_fixture.dart';
import '../../../../support/localized_test_app.dart';
import '../../../../support/map_object_inspection_test_fixture.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  testWidgets('long press opens the legacy fan and selects its exact unit', (
    tester,
  ) async {
    const coordinate = (col: 3, row: 3);
    final session = FakeGameSession.success(
      testMapScene(
        cols: 7,
        rows: 7,
        units: [testVisibleUnit(id: 'fan-unit', coordinate: coordinate)],
      ),
      reachableResult: testReachableView(unitId: 'fan-unit'),
    );
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
    );
    final flameGame = AonwFlameGame();
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(900, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapScreen(
            controller: controller,
            flameGameFactory: () => flameGame,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final viewport = find.byKey(const ValueKey('map-viewport'));
    final hexScreen = flameGame.debugScreenForHex(coordinate)!;
    await tester.longPressAt(
      tester.getTopLeft(viewport) + Offset(hexScreen.x, hexScreen.y),
    );
    await tester.pump();

    final palette = flameGame.world.hexSelectionPaletteLayer;
    expect(palette.isVisible, isTrue);
    expect(palette.debugTargetRects, hasLength(2));
    final unitTarget = palette.debugTargetRects[1].center;
    final targetScreen = flameGame.mapCamera.debugTransform!.worldToScreen((
      x: unitTarget.dx,
      y: unitTarget.dy,
    ));
    final target = Vector2(targetScreen.x, targetScreen.y);
    flameGame
      ..handleViewportPointerDown(99, target)
      ..handleViewportPointerUp(99)
      ..handleViewportTap(target);
    await tester.pumpAndSettle();

    final ready = controller.state as GameSessionReady;
    expect(ready.interaction.selectedUnitId, 'fan-unit');
    expect(ready.interaction.selected, coordinate);
    expect(palette.isVisible, isFalse);
  });

  for (final target in [
    (index: 0, matcher: isA<HexInspectionReady>()),
    (index: 3, matcher: isA<FieldImprovementInspectionReady>()),
    (index: 4, matcher: isA<ArtifactInspectionReady>()),
    (index: 5, matcher: isA<ObjectiveInspectionReady>()),
  ]) {
    testWidgets(
      'stack palette target ${target.index} inspects without reselecting',
      (tester) async {
        final scene = testInspectionStackScene();
        final inspection = FakeHexInspectionSession(scene: scene);
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(
            FakeGameSession.success(
              scene,
              reachableResult: testReachableView(),
            ),
            hexInspection: inspection,
          ),
        );
        final game = AonwFlameGame();
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(const Size(900, 800));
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
        controller.selectUnit('preview-commander');
        await tester.pumpAndSettle();
        final before = (controller.state as GameSessionReady).interaction;
        expect(before.moveTargeting, isTrue);

        await _choosePaletteTarget(tester, game, target.index);
        final ready = controller.state as GameSessionReady;
        expect(ready.inspection, target.matcher);
        expect(ready.inspection?.coordinate, inspectionStackHex);
        expect(ready.interaction, same(before));
        expect(inspection.requests, hasLength(target.index == 0 ? 1 : 0));
        expect(
          find.byKey(const ValueKey('hex-inspection-popover')),
          findsOneWidget,
        );
        if (ready.inspection case ArtifactInspectionReady(:final artifact)) {
          expect(artifact.id, 'stack-artifact');
          expect(
            find.byKey(ValueKey(('artifact-details', artifact.id))),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byKey(const ValueKey('hex-inspection-popover')),
              matching: find.byKey(const ValueKey('start-artifact-excavation')),
            ),
            findsNothing,
          );
        }
        if (ready.inspection case ObjectiveInspectionReady(:final objective)) {
          expect(objective.id, 'stack-objective');
        }
        await tester.tap(find.byKey(const ValueKey('close-hex-inspection')));
        await tester.pumpAndSettle();
        expect((controller.state as GameSessionReady).inspection, isNull);
        expect(
          (controller.state as GameSessionReady).interaction,
          same(before),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _choosePaletteTarget(
  WidgetTester tester,
  AonwFlameGame game,
  int index,
) async {
  final screen = game.debugScreenForHex(inspectionStackHex)!;
  final hex = Vector2(screen.x, screen.y);
  game
    ..handleViewportPointerDown(98, hex)
    ..handleViewportLongPressStart(hex)
    ..handleViewportLongPressEnd()
    ..handleViewportPointerUp(98);
  await tester.pump();
  final palette = game.world.hexSelectionPaletteLayer;
  expect(palette.isVisible, isTrue);
  expect(palette.debugTargetRects, hasLength(6));
  final worldTarget = palette.debugTargetRects[index].center;
  final screenTarget = game.mapCamera.debugTransform!.worldToScreen((
    x: worldTarget.dx,
    y: worldTarget.dy,
  ));
  final point = Vector2(screenTarget.x, screenTarget.y);
  game
    ..handleViewportPointerDown(99, point)
    ..handleViewportPointerUp(99)
    ..handleViewportTap(point);
  await tester.pumpAndSettle();
  expect(palette.isVisible, isFalse);
}
