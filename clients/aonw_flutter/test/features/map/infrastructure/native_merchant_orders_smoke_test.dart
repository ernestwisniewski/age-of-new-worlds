import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/logistics/application/unit_logistics_state.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/stored_unit_route_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

part 'native_merchant_orders_fixture.dart';

void main() {
  for (final mode in MerchantSelectionMode.values) {
    test('native ${mode.name} city tap survives save and replay', () async {
      final harness = await _MerchantHarness.open();
      addTearDown(harness.controller.dispose);
      final initial = await _loadMerchant(harness.controller);
      final options = initial.interaction.unitLogistics!.options!;
      final candidates = mode == MerchantSelectionMode.tradeRoute
          ? options.merchantRouteDestinations
          : options.merchantTravelDestinations;
      final candidate = candidates.single;
      expect(candidate.cityId, 'merchant-destination');
      expect(candidate.estimatedTurns, greaterThanOrEqualTo(2));
      _openAndCancelWithoutCommands(harness, mode, options);
      final after = await _tapStackedCity(harness, mode, options);
      _expectNativeOrder(harness, mode, initial, after, candidate);
      await _expectSaveAndReplay(harness, mode, after);
      await _cancelSavedOrder(harness, mode, after);
    });
  }
}

Future<GameSessionReady> _loadMerchant(MapCoordinator controller) async {
  await controller.load();
  expect(controller.state, isA<GameSessionReady>());
  controller.selectUnit('merchant-native');
  await _waitFor(
    controller,
    (state) =>
        _settled(state) &&
        controller.canStartMerchantSelection(MerchantSelectionMode.tradeRoute),
  );
  final state = _ready(controller);
  expect(
    state.recipient.controlledUnitById('merchant-native')!.movementUnits,
    0,
  );
  final options = state.interaction.unitLogistics!.options!;
  expect(options.movementUnitsPerPoint, 2);
  expect(
    options.merchantRouteAvailability,
    MerchantActionAvailabilityView.available,
  );
  expect(
    options.merchantTravelAvailability,
    MerchantActionAvailabilityView.available,
  );
  expect(options.stamp.stateDigest, state.recipient.stamp.stateDigest);
  expect(state.recipient.cityById('merchant-destination')!.name, 'Gdańsk');
  expect(
    state.recipient.controlledUnitAt((col: 4, row: 4))!.id,
    'merchant-city-guard',
  );
  return state;
}

void _openAndCancelWithoutCommands(
  _MerchantHarness harness,
  MerchantSelectionMode mode,
  UnitLogisticsOptionsView options,
) {
  harness.controller.startMerchantSelection(mode, expectedOptions: options);
  final intent = _ready(
    harness.controller,
  ).interaction.unitLogistics!.merchantSelection!;
  expect(intent.mode, mode);
  harness.controller.cancelMerchantSelection(expectedIntent: intent);
  expect(
    _ready(harness.controller).interaction.selectedUnitId,
    'merchant-native',
  );
  expect(
    _ready(harness.controller).interaction.unitLogistics!.merchantSelection,
    isNull,
  );
  expect(harness.transport.orders, 0);
  harness.controller.selectMerchantDestination(
    'merchant-destination',
    intent: intent,
  );
  expect(harness.transport.orders, 0);
}

Future<GameSessionReady> _tapStackedCity(
  _MerchantHarness harness,
  MerchantSelectionMode mode,
  UnitLogisticsOptionsView options,
) async {
  final controller = harness.controller;
  final revision = _ready(controller).recipient.stamp.revision;
  controller.startMerchantSelection(mode, expectedOptions: options);
  final intent = _ready(
    controller,
  ).interaction.unitLogistics!.merchantSelection!;
  controller.select((col: 3, row: 1));
  expect(harness.transport.orders, 0);
  expect(
    identical(
      _ready(controller).interaction.unitLogistics!.merchantSelection,
      intent,
    ),
    isTrue,
  );
  controller.select((col: 4, row: 4));
  controller.select((col: 4, row: 4));
  controller.selectMerchantDestination('merchant-destination', intent: intent);
  await _waitFor(
    controller,
    (state) =>
        state.recipient.stamp.revision == revision + 1 && _settled(state),
  );
  return _ready(controller);
}

void _expectNativeOrder(
  _MerchantHarness harness,
  MerchantSelectionMode mode,
  GameSessionReady initial,
  GameSessionReady after,
  MerchantDestinationOptionView candidate,
) {
  expect(harness.transport.orders, 1);
  expect(harness.transport.results, hasLength(1));
  final result = harness.transport.results.single;
  expect(result.accepted, isTrue);
  expect(result.stamp.revision, initial.recipient.stamp.revision + 1);
  expect(result.stamp.stateDigest, after.recipient.stamp.stateDigest);
  expect(after.interaction.selectedUnitId, 'merchant-native');
  expect(after.interaction.unitLogistics!.merchantSelection, isNull);
  expect(after.interaction.unitLogistics!.failure, isNull);
  expect(
    after.interaction.unitLogistics!.options!.stamp.stateDigest,
    after.recipient.stamp.stateDigest,
  );
  final merchant = after.recipient.controlledUnitById('merchant-native')!;
  final execution = (result.evidence as AonwLogisticsEvidence).execution;
  final StoredUnitRouteView route;
  if (mode == MerchantSelectionMode.tradeRoute) {
    final assigned = execution as AonwMerchantRouteExecution;
    expect(assigned.originCityId, 'merchant-origin');
    expect(assigned.destinationCityId, candidate.cityId);
    expect(assigned.steps.last.cumulativeCostUnits, candidate.totalCostUnits);
    expect(merchant.queuedRoute, isNull);
    route = merchant.merchantRoute!;
  } else {
    final queued = execution as AonwMerchantTravelExecution;
    expect(queued.destinationCityId, candidate.cityId);
    expect(queued.steps.last.cumulativeCostUnits, candidate.totalCostUnits);
    expect(merchant.merchantRoute, isNull);
    route = merchant.queuedRoute!;
  }
  expect(route.target, (col: 4, row: 4));
  expect(route.stepTurns.last, candidate.estimatedTurns);
  expect(merchant.movementUnits, 0);
  expect(after.interaction.actionDeck!.options!.hasCancelableOrder, isTrue);
  expect(
    after.recipient.controlledUnitById('merchant-city-guard')!.coordinate,
    (col: 4, row: 4),
  );
}

Future<void> _expectSaveAndReplay(
  _MerchantHarness harness,
  MerchantSelectionMode mode,
  GameSessionReady after,
) async {
  final save = await harness.gateway.saveSession.exportSaveDocument();
  final replay = (await harness.transport.send(
    AonwClientRequest.exportReplay(),
  )).require<AonwReplayExportedResponse>().document;
  final restored = await createAonwEngineSession();
  expect(restored, isNotNull);
  addTearDown(restored!.close);
  final mapDocument = File(_assets.document).readAsStringSync();
  final opened = (await restored.send(
    AonwClientRequest.openSave(mapDocument: mapDocument, saveDocument: save),
  )).require<AonwSaveOpenedResponse>().stamp;
  expect(opened.stateDigest, after.recipient.stamp.stateDigest);
  final snapshot = (await restored.send(
    AonwClientRequest.snapshot(),
  )).require<AonwSnapshotResponse>().snapshot;
  final details = snapshot.units
      .singleWhere((unit) => unit.id == 'merchant-native')
      .ownedDetails!;
  expect(
    details.merchantTradeRoute != null,
    mode == MerchantSelectionMode.tradeRoute,
  );
  expect(
    details.queuedPath != null,
    mode == MerchantSelectionMode.travelToCity,
  );
  final verification = (await restored.send(
    AonwClientRequest.verifyReplay(
      mapDocument: mapDocument,
      replayDocument: replay,
    ),
  )).require<AonwReplayVerifiedResponse>().verification;
  expect(verification.entryCount, 1);
  expect(
    verification.finalStamp.stateDigest,
    after.recipient.stamp.stateDigest,
  );
}

Future<void> _cancelSavedOrder(
  _MerchantHarness harness,
  MerchantSelectionMode mode,
  GameSessionReady ordered,
) async {
  final controller = harness.controller;
  final token = controller.captureMerchantOrderCancellation(
    mode,
    expectedOptions: ordered.interaction.unitLogistics!.options!,
  );
  expect(token, isNotNull);
  controller.cancelMerchantOrder(intent: token!);
  controller.cancelMerchantOrder(intent: token);
  await _waitFor(
    controller,
    (state) =>
        state.recipient.stamp.revision ==
            ordered.recipient.stamp.revision + 1 &&
        _settled(state),
  );
  final after = _ready(controller);
  final merchant = after.recipient.controlledUnitById('merchant-native')!;
  expect(merchant.merchantRoute, isNull);
  expect(merchant.queuedRoute, isNull);
  expect(merchant.movementUnits, 0);
  expect(harness.transport.cancellations, 1);
  expect(harness.transport.cancelResults.single.accepted, isTrue);
  expect(after.interaction.actionDeck!.options!.hasCancelableOrder, isFalse);
  controller.cancelMerchantOrder(intent: token);
  expect(harness.transport.cancellations, 1);
  final replay = (await harness.transport.send(
    AonwClientRequest.exportReplay(),
  )).require<AonwReplayExportedResponse>().document;
  final verification = (await harness.transport.send(
    AonwClientRequest.verifyReplay(
      mapDocument: File(_assets.document).readAsStringSync(),
      replayDocument: replay,
    ),
  )).require<AonwReplayVerifiedResponse>().verification;
  expect(verification.entryCount, 2);
  expect(
    verification.finalStamp.stateDigest,
    after.recipient.stamp.stateDigest,
  );
}

GameSessionReady _ready(MapCoordinator controller) =>
    controller.state as GameSessionReady;

bool _settled(GameSessionReady state) =>
    !state.interaction.movementPending &&
    state.interaction.actionDeck?.loading == false &&
    state.interaction.unitLogistics?.loading == false &&
    state.interaction.unitLogistics?.commandPending == false &&
    state.interaction.unitLogistics?.options != null;

Future<void> _waitFor(
  MapCoordinator controller,
  bool Function(GameSessionReady) condition,
) async {
  if (controller.state case final GameSessionReady state
      when condition(state)) {
    return;
  }
  await controller.changes
      .where((state) => state is GameSessionReady)
      .cast<GameSessionReady>()
      .firstWhere(condition)
      .timeout(const Duration(seconds: 10));
  await Future<void>.delayed(Duration.zero);
}
