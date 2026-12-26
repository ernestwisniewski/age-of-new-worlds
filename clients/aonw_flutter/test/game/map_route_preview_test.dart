import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  testWithGame<AonwFlameGame>(
    'drops the path and ghost after failure and on a stale preview',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(units: [testVisibleUnit()]);
      final route = testRoutePlanView();
      final preview = MapInteractionState(
        selected: route.target,
        selectedUnitId: route.unitId,
        moveTargeting: true,
        route: route,
      );
      void show(MapInteractionState interaction) => game.replaceScene(
        MapRenderSnapshot(
          map: scene.map,
          interaction: interaction,
          reference: scene.reference,
          player: scene.player,
        ),
      );
      show(preview);
      await game.ready();
      final layer = game.world.routeLayer;
      expect(layer.isVisible, isTrue);
      for (final invalid in [
        preview.copyWith(
          movementError: const MapMovementFailure(
            MapMovementFailureViewCode.requestFailed,
          ),
        ),
        preview.copyWith(
          route: testRoutePlanView(stamp: testSessionStamp(revision: 1)),
        ),
      ]) {
        show(invalid);
        expect(layer.isVisible, isFalse);
        expect(layer.debugSegmentCount, 0);
        expect(layer.debugGhostFrameId, isNull);
        show(preview);
        expect(layer.debugSegmentCount, 1);
      }
    },
  );
}
