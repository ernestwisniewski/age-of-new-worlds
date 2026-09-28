import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/hex_inspection_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../../support/test_map_input_source.dart';

void main() {
  testWidgets('long press offers and selects the last unit of a large stack', (
    tester,
  ) async {
    final harness = _StackHarness(count: 16);
    addTearDown(harness.dispose);
    await harness.pump(tester);
    final screen = harness.game.debugScreenForHex(_StackHarness.coordinate)!;
    final viewport = find.byKey(const ValueKey('map-viewport'));
    await tester.longPressAt(
      tester.getTopLeft(viewport) + Offset(screen.x, screen.y),
    );
    await tester.pumpAndSettle();
    expect(harness.ready.inspection, isA<HexStackInspectionReady>());
    expect(harness.game.world.hexSelectionPaletteLayer.isVisible, isFalse);
    final last = find.byKey(const ValueKey('hex-stack-target-unit:stack-15'));
    await tester.ensureVisible(last);
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(harness.ready.interaction.selectedUnitId, 'stack-15');
    expect(harness.ready.interaction.selected, _StackHarness.coordinate);
    expect(harness.ready.inspection, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'inspect input opens the stack and cancel preserves its executor',
    (tester) async {
      final harness = _StackHarness(count: 2);
      addTearDown(harness.dispose);
      await harness.pump(tester);
      harness.controller.selectUnit('stack-1');
      await tester.pumpAndSettle();
      final before = harness.ready.interaction;
      harness.input.add(MapInputCommand.inspectHex);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('hex-stack-selection')), findsOneWidget);
      expect(harness.ready.interaction, same(before));
      harness.input.add(MapInputCommand.cancel);
      await tester.pumpAndSettle();
      expect(harness.ready.inspection, isNull);
      expect(harness.ready.interaction, same(before));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a saved callback from a prior recipient state cannot select a unit',
    (tester) async {
      final harness = _StackHarness(count: 2);
      addTearDown(harness.dispose);
      await harness.pump(tester);
      harness.controller.inspectUnitStack(_StackHarness.coordinate);
      await tester.pumpAndSettle();
      final button = tester.widget<TextButton>(
        find.byKey(const ValueKey('hex-stack-target-unit:stack-1')),
      );
      final oldSelection = button.onPressed!;
      await harness.controller.load();
      await tester.pumpAndSettle();
      expect(harness.ready.inspection, isNull);
      oldSelection();
      await tester.pumpAndSettle();
      expect(harness.ready.interaction.selectedUnitId, isNull);
      expect(harness.ready.inspection, isNull);
    },
  );

  for (final gamepad in [false, true]) {
    testWidgets(
      '${gamepad ? 'gamepad' : 'keyboard'} can choose the second stack unit',
      (tester) async {
        final harness = _StackHarness(count: 2);
        addTearDown(harness.dispose);
        await harness.pump(tester);
        harness.controller.inspectUnitStack(_StackHarness.coordinate);
        await tester.pumpAndSettle();
        Focus.of(tester.element(find.text('Commander · 1'))).requestFocus();
        await tester.pump();
        if (gamepad) {
          harness.input.add(MapInputCommand.cursorDown);
          await tester.pumpAndSettle();
          harness.input.add(MapInputCommand.activate);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        }
        await tester.pumpAndSettle();
        expect(harness.ready.interaction.selectedUnitId, 'stack-1');
        expect(harness.ready.inspection, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

final class _StackHarness {
  _StackHarness({required int count}) {
    controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(
        FakeGameSession.success(
          testMapScene(
            cols: 7,
            rows: 7,
            units: [
              for (var index = 0; index < count; index += 1)
                testVisibleUnit(id: 'stack-$index', coordinate: coordinate),
            ],
          ),
          reachableResult: testReachableView(unitId: 'stack-${count - 1}'),
        ),
      ),
    );
  }

  static const coordinate = (col: 3, row: 3);
  final game = AonwFlameGame();
  final input = TestMapInputSource();
  late final MapPresentationController controller;
  GameSessionReady get ready => controller.state as GameSessionReady;

  Future<void> pump(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapScreen(
            controller: controller,
            inputSource: input,
            flameGameFactory: () => game,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    controller.dispose();
    await input.close();
  }
}
