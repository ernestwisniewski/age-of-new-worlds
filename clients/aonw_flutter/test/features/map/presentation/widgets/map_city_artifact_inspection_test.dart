import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/presentation/city_artifacts_panel.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  for (final viewer in [false, true]) {
    testWidgets(
      'city artifacts return to selection without commands (viewer $viewer)',
      (tester) async {
        final city = testCityView();
        final session = FakeGameSession.success(
          testMapScene(
            cities: [city],
            artifacts: [
              WorldArtifactView(
                id: 'tablets',
                kind: WorldArtifactKindView.astronomersTablets,
                location: StoredArtifactLocationView(city.id),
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
        final open = find.byKey(const ValueKey('open-city-artifacts'));
        await tester.ensureVisible(open);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        final panel = tester.widget<CityArtifactsPanel>(
          find.byType(CityArtifactsPanel),
        );
        expect(panel.artifacts.single.id, 'tablets');
        expect(panel.economy.cityId, city.id);
        final navigation = tester
            .widget<MapGamepadFocusRing>(find.byType(MapGamepadFocusRing))
            .navigation;
        if (viewer) {
          navigation.handleCommand(MapInputCommand.cancel);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        }
        await tester.pumpAndSettle();
        expect(find.byType(CityArtifactsPanel), findsNothing);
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
