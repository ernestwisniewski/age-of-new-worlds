import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../application/map_merchant_selection_fixture.dart';

void main() {
  for (final cinematic in [false, true]) {
    testWidgets(
      'a painted label selects the city above a garrison (cinematic: $cinematic)',
      (tester) async {
        const center = (col: 3, row: 3);
        final city = testCityView(name: 'Kraków', center: center);
        final session = FakeGameSession.success(
          testMapScene(
            cols: 7,
            rows: 7,
            cities: [city],
            units: [testVisibleUnit(coordinate: center)],
          ),
          cityInspection: testCityInspectionView(cityId: city.id),
        );
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(session),
        );
        final game = AonwFlameGame();
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(const Size(900, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LocalizedTestApp(
            home: MapScreen(
              controller: controller,
              flameGameFactory: () => game,
            ),
          ),
        );
        await tester.pumpAndSettle();
        game.setCinematicCamera(cinematic);
        await tester.runAsync(game.ready);
        game.stepEngine(stepTime: 0);
        await tester.pumpAndSettle();
        final layer = game.world.cityLayer;
        final marker = layer.debugComponentForCity(city.id)!;
        final label = Offset(
          marker.position.x,
          marker.position.y - (marker.size.y / 2 + 13) * marker.scale.y,
        );
        expect(layer.cityIdAtLabel(label), city.id);
        final camera = game.mapCamera;
        final point = camera.projectScreenPoint(
          camera.debugTransform!.worldToScreen((x: label.dx, y: label.dy)),
        );
        expect(camera.hexAtScreen(point), isNot(center));
        final viewport = find.byKey(const ValueKey('map-viewport'));
        await tester.tapAt(
          tester.getTopLeft(viewport) + Offset(point.x, point.y),
        );
        await tester.pumpAndSettle();
        final state = (controller.state as GameSessionReady).interaction;
        expect(state.selected, center);
        expect(state.selectedUnitId, isNull);
        expect(state.city?.cityId, city.id);
        expect(session.productionCommandCalls, 0);
        expect(session.unitActionCalls, 0);
        expect(session.endTurnCalls, 0);
      },
    );
  }

  test(
    'a merchant order uses the city behind the label and rejects stale markers',
    () async {
      final h = MerchantSelectionFixture();
      addTearDown(h.controller.dispose);
      await h.load();
      h.open();
      h.controller.select(merchantRouteTarget, preferredCityId: 'stale');
      expect(h.logistics.commands, isEmpty);
      h.controller.select(merchantRouteTarget, preferredCityId: 'route-city');
      await pumpEventQueue();
      final action =
          h.logistics.commands.single.action as AssignMerchantRouteActionView;
      expect(action.destinationCityId, 'route-city');
      expect(action.unitId, merchantUnitId);
      expect(h.ready.interaction.selectedUnitId, merchantUnitId);
      expect(h.movement.moveCalls, 0);
    },
  );
}
