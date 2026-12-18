import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  testWidgets(
    'only visible badges need ambient frames and no command waits for them',
    (tester) async {
      final game = AonwFlameGame();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: GameWidget(game: game),
        ),
      );
      const hex = (col: 2, row: 2);
      final scene = testMapScene(
        cols: 40,
        rows: 30,
        objectives: const [
          MapObjectiveView(
            id: 'ruins',
            type: MapObjectiveType.ruins,
            coordinate: hex,
            requiredHoldTurns: 3,
            victoryPoints: 5,
            goldPerTurn: 1,
          ),
        ],
      );
      game.replaceScene(
        MapRenderSnapshot(
          map: scene.map,
          reference: scene.reference,
          player: scene.player,
          interaction: const MapInteractionState(),
        ),
      );
      await tester.runAsync(game.ready);
      game.setViewportActive(true);
      game.mapCamera.centerOnHex(hex);
      await tester.pump();
      final marker = game.world.objectiveLayer.debugComponentForObjective(
        'ruins',
      )!;
      await tester.pump(const Duration(milliseconds: 350));
      expect(marker.debugPulse, closeTo(1, .001));
      expect(game.paused, isTrue);
      await game.waitForCommandEffects();
      game.mapCamera.centerOnHex((col: 39, row: 29));
      await tester.pump(const Duration(milliseconds: 350));
      expect(marker.debugPulse, closeTo(1, .001));
      game.mapCamera.centerOnHex(hex);
      game.setViewportActive(false);
      await tester.pump(const Duration(milliseconds: 350));
      expect(marker.debugPulse, closeTo(1, .001));
      game.setViewportActive(true);
      game.setReducedMotion(true);
      await tester.pump(const Duration(milliseconds: 350));
      expect(marker.debugPulse, .5);
      game.setReducedMotion(false);
      await tester.pump(const Duration(milliseconds: 350));
      expect(marker.debugPulse, closeTo(1, .001));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
