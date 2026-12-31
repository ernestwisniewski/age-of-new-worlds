import 'dart:async';

import 'package:aonw_flutter/features/diplomacy/read_model/diplomacy_view.dart';
import 'package:aonw_flutter/features/map/presentation/map_presentation_controller.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_screen.dart';
import 'package:aonw_flutter/features/map/presentation/widgets/map_supply_disruptions.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_options_view.dart';
import 'package:aonw_flutter/features/workers/application/worker_session_port.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/localized_test_app.dart';
import '../../../../support/map_test_fixture.dart';

part 'map_screen_supply_bypass_cases.dart';
part 'map_screen_supply_disruption_cases.dart';

const _unitId = 'warrior';

void main() {
  _bypassTests();
  _disruptionTests();
  _recoveryPreviewTests();
  testWidgets('the supply toggle affects only the current map selection', (
    tester,
  ) async {
    final session = _session();
    final controller = MapPresentationController(
      capabilities: testGameSessionCapabilities(session),
    );
    final game = AonwFlameGame();
    addTearDown(controller.dispose);
    _setViewport(tester, const Size(1280, 800));
    await tester.pumpWidget(
      LocalizedTestApp(
        home: Scaffold(
          body: MapScreen(
            controller: controller,
            flameGameFactory: () => game,
            onReturnToMenu: () {},
            onOpenSettings: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.selectUnit(_unitId);
    await tester.pumpAndSettle();
    final toggle = find.byKey(const ValueKey('toggle-supply-map'));
    final layer = game.world.supplyLayer;
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Show supply on map'), findsOneWidget);
    expect(game.world.debugScene?.showSupply, isFalse);
    expect(layer.isVisible, isFalse);

    final camera = game.mapCamera.debugTransform!;
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Hide supply on map'), findsOneWidget);
    expect(game.world.debugScene?.showSupply, isTrue);
    expect(layer.isVisible, isTrue);
    expect(find.byKey(const ValueKey('map-supply-legend')), findsOneWidget);
    expect(find.text('City supply'), findsOneWidget);
    expect(layer.debugSymbols, containsAll(['city', 'heal']));
    expect(game.mapCamera.debugTransform!.worldCenter, camera.worldCenter);
    expect(game.mapCamera.debugTransform!.zoom, camera.zoom);

    controller.select(null);
    await tester.pumpAndSettle();
    expect(toggle, findsNothing);
    expect(game.world.debugScene?.showSupply, isFalse);
    expect(layer.isVisible, isFalse);
    expect(layer.debugSymbols, isEmpty);

    controller.selectUnit(_unitId);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Show supply on map'), findsOneWidget);
    expect(game.world.debugScene?.showSupply, isFalse);
    expect(layer.isVisible, isFalse);
    expect(session.unitActionCalls, 0);
    expect(tester.takeException(), isNull);
  });

  for (final (supplied, size, forecast) in [
    (true, const Size(320, 640), 'Utrata zaopatrzenia'),
    (false, const Size(740, 360), 'Wznowienie dostaw'),
  ]) {
    testWidgets(
      'mobile previews $forecast without requiring the layer or issuing an order',
      (tester) async {
        final session = _session(supplied: supplied);
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(session),
        );
        final game = AonwFlameGame();
        addTearDown(controller.dispose);
        _setViewport(tester, size);
        await tester.pumpWidget(
          LocalizedTestApp(
            locale: const Locale('pl'),
            home: Scaffold(
              body: MapScreen(
                controller: controller,
                flameGameFactory: () => game,
                onReturnToMenu: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        controller.selectUnit(_unitId);
        await tester.pumpAndSettle();
        final legend = find.byKey(const ValueKey('map-supply-legend'));
        expect(legend, findsNothing);
        controller.select((col: 0, row: 1));
        // The preview animates until cancelled or confirmed.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Cel · $forecast'), findsOneWidget);
        expect(find.byKey(const ValueKey('confirm-move')), findsOneWidget);
        expect(game.world.supplyLayer.isVisible, isFalse);
        controller.toggleMoveTargeting();
        await tester.pumpAndSettle();
        expect(legend, findsNothing);
        controller.inspectSelectedUnit(_unitId);
        await tester.pumpAndSettle();
        final details = find.byKey(const ValueKey('unit-details-supply-map'));
        await tester.ensureVisible(details);
        await tester.pumpAndSettle();
        await tester.tap(details);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('map-unit-details')), findsNothing);
        expect(legend, findsOneWidget);
        final bounds = tester.getRect(legend);
        expect(bounds.left, greaterThanOrEqualTo(60));
        expect(bounds.right, lessThanOrEqualTo(size.width - 60));
        expect(bounds.bottom, lessThan(size.height / 2 - 16));
        expect(game.world.supplyLayer.isVisible, isTrue);
        final toggle = find.byKey(const ValueKey('toggle-supply-map'));
        await tester.ensureVisible(toggle);
        await tester.pumpAndSettle();
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(legend, findsNothing);
        expect(game.world.supplyLayer.isVisible, isFalse);
        expect(session.unitActionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

FakeGameSession _session({bool supplied = true, bool returnRoute = false}) {
  const city = (col: 2, row: 0);
  const road = (col: 1, row: 0);
  const unit = (col: 0, row: 0);
  final scene = testMapScene(
    cols: 5,
    rows: 4,
    units: [
      testVisibleUnit(
        id: _unitId,
        name: 'Warrior',
        kind: VisibleUnitKind.warrior,
        coordinate: unit,
      ),
    ],
    cities: [testCityView(center: city)],
    roads: const [
      RoadView(
        coordinate: road,
        condition: TransportConditionView.operational,
        network: RoadNetworkStatusView.isolated,
      ),
    ],
  );
  return FakeGameSession.success(
    scene,
    reachableResult: testReachableView(
      unitId: _unitId,
      tiles: const [
        ReachableTileView(
          coordinate: (col: 0, row: 1),
          costUnits: 4,
          exhaustsMovement: false,
        ),
      ],
    ),
    routeResult: testRoutePlanView(unitId: _unitId, target: (col: 0, row: 1)),
    unitActionOptionsResult: UnitActionOptionsView(
      stamp: scene.player.stamp,
      unitId: _unitId,
      canFortify: true,
      canSkip: true,
      canCancel: false,
      canHeal: false,
      movementUnits: 12,
      movementUnitsPerPoint: 2,
      supply: ArmySupplyView(
        status: supplied
            ? ArmySupplyStatusView.city
            : ArmySupplyStatusView.outOfRange,
        source: supplied ? city : null,
        distance: supplied ? 2 : null,
        range: supplied ? 2 : null,
        recoveryPerTurn: supplied ? 2 : 1,
      ),
      supplyMap: ArmySupplyMapView(
        city: {city, road, if (supplied) unit else (col: 0, row: 1)},
        road: const {},
        path: supplied ? const [city, road, unit] : const [],
        blockades: const {},
        threatened: const {},
        recovery: returnRoute
            ? ArmySupplyRecoveryView(
                path: const [unit, (col: 0, row: 1)],
                totalCostUnits: 4,
                estimatedTurns: 1,
                recoveryPerTurn: 2,
              )
            : null,
      ),
    ),
  );
}

void _recoveryPreviewTests() {
  for (final (size, details) in const [
    (Size(320, 640), true),
    (Size(1100, 700), false),
    (Size(740, 360), false),
  ]) {
    testWidgets(
      'resupply from details=$details opens only a validated move preview at $size',
      (tester) async {
        final session = _session(supplied: false, returnRoute: true);
        final controller = MapPresentationController(
          capabilities: testGameSessionCapabilities(session),
        );
        addTearDown(controller.dispose);
        final game = AonwFlameGame();
        _setViewport(tester, size);
        await tester.pumpWidget(
          LocalizedTestApp(
            home: Scaffold(
              body: MapScreen(
                controller: controller,
                flameGameFactory: () => game,
                onReturnToMenu: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        controller.selectUnit(_unitId);
        await tester.pumpAndSettle();
        expect(controller.canConfirmMove, isFalse);
        final toggle = find.byKey(const ValueKey('toggle-supply-map'));
        await tester.ensureVisible(toggle);
        await tester.pumpAndSettle();
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(game.world.supplyLayer.debugSymbols, contains('heal'));
        if (details) {
          controller.inspectSelectedUnit(_unitId);
          await tester.pumpAndSettle();
          expect(find.text('Turns · 1   Movement · 2'), findsOneWidget);
          expect(
            find.text('Fortified healing · +1 → +2 HP/turn'),
            findsOneWidget,
          );
        }
        final button = find.byKey(
          ValueKey(
            details
                ? 'unit-details-supply-recovery'
                : 'preview-supply-recovery',
          ),
        );
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        const target = (col: 0, row: 1);
        game.mapCamera.centerOnHex((col: 0, row: 0));
        final before = game.mapCamera.screenForHex(target);
        await tester.tap(button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 220));
        expect(controller.canConfirmMove, isTrue);
        expect(find.byKey(const ValueKey('map-unit-details')), findsNothing);
        expect(find.byKey(const ValueKey('confirm-move')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('supply-recovery-healing')),
          findsOneWidget,
        );
        expect(game.world.supplyLayer.debugSymbols, isNot(contains('heal')));
        expect(session.unitActionCalls, 0);
        final legend = find.byKey(const ValueKey('map-supply-legend'));
        final dock = find.byKey(const ValueKey('map-selection-panel'));
        final point = game.mapCamera.screenForHex(target)!;
        expect(
          point.y,
          inExclusiveRange(
            tester.getBottomLeft(legend).dy,
            tester.getTopLeft(dock).dy,
          ),
        );
        controller.cancelInteraction();
        await tester.pumpAndSettle();
        expect(controller.canConfirmMove, isFalse);
        expect(game.mapCamera.screenForHex(target), before);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
