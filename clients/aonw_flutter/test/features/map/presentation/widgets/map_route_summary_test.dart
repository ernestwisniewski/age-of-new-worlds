import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

void main() {
  testWidgets('route summary shows fractional movement points in Polish', (
    tester,
  ) async {
    const origin = (col: 0, row: 0);
    const target = (col: 1, row: 0);
    final unit = testVisibleUnit(coordinate: origin);
    final session = FakeGameSession.success(
      testMapScene(units: [unit]),
      unitActionOptionsResult: testUnitActionOptions(unitId: unit.id),
      reachableResult: testReachableView(
        unitId: unit.id,
        tiles: const [
          ReachableTileView(
            coordinate: target,
            costUnits: 1,
            exhaustsMovement: false,
          ),
        ],
      ),
      routeResult: RoutePlanView(
        stamp: testSessionStamp(),
        unitId: unit.id,
        target: target,
        destination: target,
        totalCostUnits: 1,
        availableMovementUnits: 12,
        remainingMovementUnits: 11,
        estimatedTurns: 1,
        stepTurns: const [1, 1],
        roadStepIndices: const [1],
        steps: const [
          MovementStepView(
            coordinate: origin,
            enterCostUnits: 0,
            cumulativeCostUnits: 0,
          ),
          MovementStepView(
            coordinate: target,
            enterCostUnits: 1,
            cumulativeCostUnits: 1,
          ),
        ],
      ),
    );
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
    );
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(900, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      LocalizedTestApp(
        locale: const Locale('pl'),
        home: Scaffold(body: MapScreen(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();
    controller.select(origin);
    await tester.pumpAndSettle();
    controller.select(target);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Koszt trasy 0,5 · pozostało 5,5'), findsOneWidget);
  });
}
