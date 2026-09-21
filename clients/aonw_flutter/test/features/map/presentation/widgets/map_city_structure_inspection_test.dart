import 'package:aonw_flutter/features/cities/presentation/city_structures_panel.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/presentation/input/map_input.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_gamepad_region.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';
import '../../../cities/presentation/city_structures_fixture.dart';
import '../../../production/presentation/production_details_effects_fixture.dart';

void main() {
  for (final viewer in [false, true]) {
    testWidgets(
      'city structures return to selection without commands (viewer $viewer)',
      (tester) async {
        final options = completedStructureOptions();
        final city = testCityView();
        final session = FakeGameSession.success(
          testMapScene(cities: [city]),
          cityInspection: testCityInspectionView(),
          productionOverviewResult: (
            options: options,
            resources: StrategicResourceProjectionView(
              stamp: options.stamp,
              playerId: 'preview-player',
              output: [],
              sources: [],
            ),
          ),
        );
        session.productionDetailsHandler = (_, _, target) async =>
            detailFixture(options, target);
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
        final open = find.byKey(const ValueKey('open-city-structures'));
        await tester.ensureVisible(open);
        await tester.pumpAndSettle();
        await tester.tap(open);
        await tester.pumpAndSettle();
        final housing = find.descendant(
          of: find.byType(CityStructuresPanel),
          matching: find.text('Housing'),
        );
        await tester.tap(housing);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('production-target-details')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('production-modal')), findsNothing);
        final navigation = tester
            .widget<MapGamepadFocusRing>(find.byType(MapGamepadFocusRing))
            .navigation;
        expect(navigation.hasModal, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(CityStructuresPanel), findsOneWidget);
        expect(
          find.byKey(const ValueKey('production-target-details')),
          findsNothing,
        );
        expect(navigation.hasModal, isFalse);
        navigation.handleCommand(MapInputCommand.cancel);
        await tester.pumpAndSettle();
        expect(find.byType(CityStructuresPanel), findsNothing);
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
