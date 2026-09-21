import 'package:aonw_flutter/features/cities/presentation/city_objectives_panel.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  for (final viewer in [false, true]) {
    testWidgets(
      'city objectives return to selection without commands (viewer $viewer)',
      (tester) async {
        final city = testCityView();
        final session = FakeGameSession.success(
          testMapScene(
            cities: [city],
            objectives: [
              MapObjectiveView(
                id: 'ruins',
                type: MapObjectiveType.ruins,
                coordinate: city.center,
                requiredHoldTurns: 3,
                victoryPoints: 5,
                goldPerTurn: 2,
              ),
            ],
          ),
          cityInspection: testCityInspectionView(),
        );
        final capabilities = testGameSessionCapabilities(session);
        final controller = MapPresentationController(
          capabilities: viewer
              ? capabilities.forViewer(map: session)
              : capabilities,
        );
        addTearDown(controller.dispose);
        await tester.binding.setSurfaceSize(const Size(1000, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LocalizedTestApp(home: MapScreen(controller: controller)),
        );
        await tester.pumpAndSettle();
        controller.selectCity(city.id);
        await tester.pumpAndSettle();
        final open = find.byKey(const ValueKey('open-city-objectives'));
        await tester.ensureVisible(open);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        final panel = tester.widget<CityObjectivesPanel>(
          find.byType(CityObjectivesPanel),
        );
        expect(panel.objectives.single.id, 'ruins');
        final navigation = tester
            .widget<MapGamepadFocusRing>(find.byType(MapGamepadFocusRing))
            .navigation;
        if (viewer) {
          navigation.handleCommand(MapInputCommand.cancel);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        expect(find.byType(CityObjectivesPanel), findsNothing);
        expect(
          (controller.state as GameSessionReady).interaction.city?.cityId,
          city.id,
        );
        expect(session.productionCommandCalls, 0);
        expect(session.endTurnCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
