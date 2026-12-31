import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/application/movement_session_port.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/turns/read_model/turn_command_view.dart';
import 'package:aonw_flutter/features/unit_actions/read_model/unit_action_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/map_test_fixture.dart';
import '../../logistics/application/unit_logistics_workflow_fixture.dart';

const merchantUnitId = 'preview-commander';
const merchantOrigin = (col: 0, row: 0);
const merchantRouteTarget = (col: 1, row: 0);
const merchantTravelTarget = (col: 2, row: 1);

final class MerchantSelectionFixture {
  MerchantSelectionFixture({
    bool readOnly = false,
    this.availability = MerchantActionAvailabilityView.available,
    this.optionsStamp,
    MerchantSelectionMode? savedOrder,
    bool canCancelOrder = true,
    SessionStampView? cancelOptionsStamp,
  }) {
    scene = testMapScene(
      units: [
        _selectedMerchant(savedOrder),
        testVisibleUnit(id: 'friendly-stack', coordinate: merchantRouteTarget),
        testVisibleUnit(
          id: 'merchant-b',
          kind: VisibleUnitKind.merchant,
          coordinate: (col: 2, row: 0),
        ),
      ],
      cities: [
        testCityView(id: 'origin', center: merchantOrigin),
        testCityView(id: 'route-city', center: merchantRouteTarget),
        testCityView(id: 'travel-city', center: merchantTravelTarget),
      ],
    );
    session = FakeGameSession.success(
      scene,
      unitActionOptionsResult: savedOrder == null
          ? null
          : testUnitActionOptions(
              stamp: cancelOptionsStamp,
              enabled: canCancelOrder,
              hasCancelableOrder: true,
            ),
      unitActionResult: const UnitActionResultView.rejected(
        action: UnitActionKindView.cancel,
        unitId: merchantUnitId,
        code: UnitActionRejectionCodeView.unitBusy,
      ),
      turnResult: const TurnCommandResultView.rejected(
        code: TurnRejectionCodeView.staleRevision,
      ),
    );
    mapSession = MerchantReloadableMap(scene);
    movement = MerchantMovementSpy();
    final capabilities = testGameSessionCapabilities(
      session,
      map: mapSession,
      movement: movement,
      logistics: logistics,
    );
    controller = MapCoordinator(
      capabilities: readOnly
          ? capabilities.forViewer(map: mapSession)
          : capabilities,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }

  late final MapScene scene;
  late final FakeGameSession session;
  late final MerchantReloadableMap mapSession;
  late final MerchantMovementSpy movement;
  late final MapCoordinator controller;
  final logistics = DeferredLogisticsSession();
  final diagnostics = <String>[];
  final MerchantActionAvailabilityView availability;
  final SessionStampView? optionsStamp;

  GameSessionReady get ready => controller.state as GameSessionReady;
  MerchantSelectionIntent get intent =>
      ready.interaction.unitLogistics!.merchantSelection!;
  UnitLogisticsOptionsView get options =>
      ready.interaction.unitLogistics!.options!;

  Future<void> select([
    String unitId = merchantUnitId,
    UnitLogisticsOptionsView? repeatedOptions,
  ]) async {
    controller.selectUnit(unitId);
    await pumpEventQueue();
    final query = logistics.queries.last;
    query.result.complete(
      repeatedOptions ??
          merchantSelectionOptions(
            unitId: unitId,
            stamp: optionsStamp ?? ready.recipient.stamp,
            availability: availability,
          ),
    );
    await pumpEventQueue();
  }

  Future<void> load() async {
    await controller.load();
    await select();
  }

  void open([MerchantSelectionMode mode = MerchantSelectionMode.tradeRoute]) =>
      controller.startMerchantSelection(mode, expectedOptions: options);
}

VisibleUnitView _selectedMerchant(MerchantSelectionMode? savedOrder) =>
    VisibleUnitView(
      id: merchantUnitId,
      ownerPlayerId: 'preview-player',
      kind: VisibleUnitKind.merchant,
      name: 'Merchant',
      coordinate: merchantOrigin,
      movementUnits: 0,
      posture: VisibleUnitPosture.active,
      queuedTarget: savedOrder == MerchantSelectionMode.travelToCity
          ? merchantTravelTarget
          : null,
      merchantRouteDestinationCityId:
          savedOrder == MerchantSelectionMode.tradeRoute ? 'route-city' : null,
    );

UnitLogisticsOptionsView merchantSelectionOptions({
  String unitId = merchantUnitId,
  SessionStampView? stamp,
  MerchantActionAvailabilityView availability =
      MerchantActionAvailabilityView.available,
}) => UnitLogisticsOptionsView(
  stamp: stamp ?? testSessionStamp(),
  unitId: unitId,
  autoExplore: null,
  movementUnitsPerPoint: 5,
  merchantRouteAvailability: availability,
  merchantTravelAvailability: availability,
  merchantRouteDestinations: const [
    MerchantDestinationOptionView(
      cityId: 'route-city',
      totalCostUnits: 13,
      estimatedTurns: 4,
    ),
  ],
  merchantTravelDestinations: const [
    MerchantDestinationOptionView(
      cityId: 'travel-city',
      totalCostUnits: 17,
      estimatedTurns: 7,
    ),
  ],
  detachments: const [],
);

final class MerchantReloadableMap implements MapSessionPort {
  MerchantReloadableMap(this.scene);
  MapScene scene;

  @override
  Future<MapScene> load(MapAssetPaths assets) async => scene;

  @override
  Future<void> close() async {}
}

final class MerchantMovementSpy implements MovementSessionPort {
  var routeCalls = 0;
  var moveCalls = 0;

  @override
  Future<ReachableView> reachable({
    required int expectedRevision,
    required String unitId,
  }) async => testReachableView(unitId: unitId, revision: expectedRevision);

  @override
  Future<RoutePlanView> routePlan({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
  }) async {
    routeCalls += 1;
    return testRoutePlanView(unitId: unitId, target: target);
  }

  @override
  Future<MoveUnitResultView> moveUnit({
    required int expectedRevision,
    required String unitId,
    required MapHexCoordinate target,
    bool returnToSupply = false,
  }) async {
    moveCalls += 1;
    throw StateError('Merchant targeting must use its native logistics order.');
  }
}
