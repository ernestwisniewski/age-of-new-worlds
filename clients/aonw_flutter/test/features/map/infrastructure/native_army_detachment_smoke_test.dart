import 'dart:convert';
import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/logistics/read_model/unit_logistics_view.dart';
import 'package:aonw_flutter/features/map/application/game_session_capabilities.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/application/map_coordinator.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'native army query and controller detach survive save and replay',
    () async {
      final harness = await _NativeArmyHarness.open();
      addTearDown(harness.controller.dispose);
      final initial = await _loadArmy(harness.controller);
      final archerOption = initial
          .interaction
          .unitLogistics!
          .options!
          .detachments
          .singleWhere(
            (option) => option.troopKind == LogisticsTroopKindView.archer,
          );
      final after = await _detachWithDuplicateClick(
        harness.controller,
        initial,
      );
      _expectRefreshedArmy(harness, initial, after);
      final result = _expectTypedExecution(harness, after, archerOption);
      await _expectDetachedMovement(harness.transport, after, result);
      await _expectSaveAndReplay(harness, result);
      expect(harness.transport.detachmentRequests, 1);
    },
  );
}

final class _NativeArmyHarness {
  const _NativeArmyHarness(this.transport, this.gateway, this.controller);
  final _CountingSession transport;
  final EngineGameSessionGateway gateway;
  final MapCoordinator controller;

  static Future<_NativeArmyHarness> open() async {
    final native = await createAonwEngineSession();
    expect(native, isNotNull);
    final transport = _CountingSession(native!);
    final gateway = EngineGameSessionGateway(
      assets: _FileAssets(),
      sessionFactory: () async => transport,
    );
    final controller = MapCoordinator(
      capabilities: _savedArmyCapabilities(gateway),
      assets: _assets,
    );
    return _NativeArmyHarness(transport, gateway, controller);
  }
}

Future<GameSessionReady> _loadArmy(MapCoordinator controller) async {
  await controller.load();
  expect(controller.state, isA<GameSessionReady>());
  controller.selectUnit('army-commander');
  await _waitFor(controller, _selectionSettled);
  final initial = _ready(controller);
  final source = initial.recipient.controlledUnitById('army-commander')!;
  expect(source.movementUnits, 0);
  expect(source.hitPoints, 3);
  expect(_armyCounts(initial.recipient, source.id), {
    'warrior': 2,
    'archer': 1,
    'settler': 1,
  });
  final options = initial.interaction.unitLogistics!.options!;
  expect(options.stamp.revision, initial.recipient.stamp.revision);
  expect(options.stamp.stateDigest, initial.recipient.stamp.stateDigest);
  expect(options.detachments, hasLength(3));
  return initial;
}

Future<GameSessionReady> _detachWithDuplicateClick(
  MapCoordinator controller,
  GameSessionReady initial,
) async {
  const action = DetachTroopActionView(
    unitId: 'army-commander',
    troopKind: LogisticsTroopKindView.archer,
  );
  controller.executeUnitLogistics(action);
  controller.executeUnitLogistics(action);
  await _waitFor(
    controller,
    (state) =>
        state.recipient.stamp.revision ==
            initial.recipient.stamp.revision + 1 &&
        _selectionSettled(state),
  );
  return _ready(controller);
}

void _expectRefreshedArmy(
  _NativeArmyHarness harness,
  GameSessionReady initial,
  GameSessionReady after,
) {
  expect(harness.transport.detachmentRequests, 1);
  expect(harness.transport.detachmentResults, hasLength(1));
  expect(harness.transport.logisticsQueries, greaterThanOrEqualTo(2));
  expect(after.interaction.unitLogistics!.failure, isNull);
  expect(after.interaction.selectedUnitId, 'army-commander');
  expect(_armyCounts(after.recipient, 'army-commander'), {
    'warrior': 2,
    'settler': 1,
  });
  final source = initial.recipient.controlledUnitById('army-commander')!;
  final retained = after.recipient.controlledUnitById(source.id)!;
  expect(retained.movementUnits, source.movementUnits);
  expect(retained.hitPoints, source.hitPoints);
  final refreshed = after.interaction.unitLogistics!.options!;
  expect(refreshed.stamp.stateDigest, after.recipient.stamp.stateDigest);
  expect(
    refreshed.detachments.map((option) => option.troopKind),
    isNot(contains(LogisticsTroopKindView.archer)),
  );
}

AonwCommandResult _expectTypedExecution(
  _NativeArmyHarness harness,
  GameSessionReady after,
  DetachmentOptionView archerOption,
) {
  final result = harness.transport.detachmentResults.single;
  expect(result.accepted, isTrue);
  expect(result.stamp.stateDigest, after.recipient.stamp.stateDigest);
  expect(result.events.map((event) => event.kind), [
    AonwClientEventKind.troopDetached,
  ]);
  final evidence = result.evidence as AonwLogisticsEvidence;
  final execution = evidence.execution as AonwTroopDetachmentExecution;
  expect(execution.sourceUnitId, 'army-commander');
  expect(execution.troopKind, AonwTroopKind.archer);
  expect(execution.detachedUnitId, 'army-commander_archer_1');
  expect((
    col: execution.destination.col,
    row: execution.destination.row,
  ), archerOption.destination);
  final detached = after.recipient.controlledUnitById(
    execution.detachedUnitId,
  )!;
  expect(detached.coordinate, archerOption.destination);
  expect(detached.kind.name, 'archer');
  expect(detached.army, isEmpty);
  expect(detached.hitPoints, isNull);
  expect(detached.carriedArtifactId, isNull);
  final sourceWire = result.viewPatch.upsertedUnits.singleWhere(
    (unit) => unit.id == execution.sourceUnitId,
  );
  final detachedWire = result.viewPatch.upsertedUnits.singleWhere(
    (unit) => unit.id == detached.id,
  );
  expect(sourceWire.ownedDetails!.experiencePoints, 7);
  expect(detachedWire.ownedDetails!.experiencePoints, 0);
  return result;
}

Future<void> _expectDetachedMovement(
  _CountingSession transport,
  GameSessionReady after,
  AonwCommandResult result,
) async {
  final detached = after.recipient.controlledUnitById(
    'army-commander_archer_1',
  )!;
  final movement =
      (await transport.send(
            AonwClientRequest.unitActionOptions(
              expectedRevision: result.stamp.revision,
              unitId: detached.id,
            ),
          )).require<AonwQueryResponse>().result
          as AonwUnitActionOptionsResult;
  expect(movement.supply?.status, AonwArmySupplyStatus.outOfRange);
  expect(movement.supply?.source, isNull);
  expect(movement.supply?.recoveryPerTurn, 1);
  expect(detached.movementUnits, movement.maximumMovementUnits);
  expect(detached.movementUnits, greaterThan(0));
}

Future<void> _expectSaveAndReplay(
  _NativeArmyHarness harness,
  AonwCommandResult result,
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
  expect(opened.stateDigest, result.stamp.stateDigest);
  final snapshot = (await restored.send(
    AonwClientRequest.snapshot(),
  )).require<AonwSnapshotResponse>().snapshot;
  final restoredArmy = snapshot.units.singleWhere(
    (unit) => unit.id == 'army-commander',
  );
  expect(
    {
      for (final troop in restoredArmy.ownedDetails!.army)
        troop.kind.name: troop.count,
    },
    {'warrior': 2, 'settler': 1},
  );
  expect(restoredArmy.ownedDetails!.experiencePoints, 7);
  expect(
    snapshot.units.any((unit) => unit.id == 'army-commander_archer_1'),
    isTrue,
  );
  final verified = (await restored.send(
    AonwClientRequest.verifyReplay(
      mapDocument: mapDocument,
      replayDocument: replay,
    ),
  )).require<AonwReplayVerifiedResponse>().verification;
  expect(verified.entryCount, 1);
  expect(verified.finalStamp.stateDigest, result.stamp.stateDigest);
}

Map<String, int> _armyCounts(PlayerMapView player, String id) => {
  for (final troop in player.controlledUnitById(id)!.army)
    troop.kind: troop.count,
};

GameSessionReady _ready(MapCoordinator controller) =>
    controller.state as GameSessionReady;

bool _selectionSettled(GameSessionReady state) =>
    !state.interaction.movementPending &&
    state.interaction.actionDeck?.loading == false &&
    state.interaction.unitLogistics?.loading == false &&
    state.interaction.unitLogistics?.commandPending == false &&
    state.interaction.unitLogistics?.options != null;

Future<void> _waitFor(
  MapCoordinator controller,
  bool Function(GameSessionReady) condition,
) async {
  if (controller.state case final GameSessionReady ready
      when condition(ready)) {
    return;
  }
  await controller.changes
      .where((state) => state is GameSessionReady)
      .cast<GameSessionReady>()
      .firstWhere(condition)
      .timeout(const Duration(seconds: 10));
  await Future<void>.delayed(Duration.zero);
}

final class _CountingSession implements AonwEngineSession {
  _CountingSession(this.native);
  final AonwEngineSession native;
  var detachmentRequests = 0;
  var logisticsQueries = 0;
  final detachmentResults = <AonwCommandResult>[];

  @override
  Future<String> requestJson(String document) async {
    final request =
        (jsonDecode(document) as Map<String, dynamic>)['request']
            as Map<String, dynamic>;
    final operation = request[request['type'] == 'query' ? 'query' : 'command'];
    final type = operation is Map<String, dynamic> ? operation['type'] : null;
    if (type == 'detachTroop') detachmentRequests++;
    if (type == 'unitLogisticsOptions') logisticsQueries++;
    final response = await native.requestJson(document);
    if (type == 'detachTroop') {
      detachmentResults.add(
        AonwClientResponse.parse(
          response,
        ).require<AonwCommandResponse>().result,
      );
    }
    return response;
  }

  @override
  Future<void> close() => native.close();
}

// The scenario schema intentionally has no army. Load the canonical save that
// army_native_fixture.rs authors and validates instead of synthesizing units in Dart.
final class _SavedArmyMapSession implements MapSessionPort {
  const _SavedArmyMapSession(this.gateway);
  final EngineGameSessionGateway gateway;

  @override
  Future<MapScene> load(MapAssetPaths assets) async =>
      (await gateway.saveSession.openSaveDocument(
        assets: assets,
        document: File(
          '../../engine/fixtures/army/native_detachment_save.json',
        ).readAsStringSync(),
      )).scene;

  @override
  Future<void> close() => gateway.close();
}

GameSessionCapabilities _savedArmyCapabilities(
  EngineGameSessionGateway gateway,
) {
  final ports = gateway.capabilities;
  return GameSessionCapabilities(
    map: _SavedArmyMapSession(gateway),
    hexInspection: ports.hexInspection,
    empire: ports.empire,
    activity: ports.activity,
    cityPlanning: ports.cityPlanning,
    movement: ports.movement,
    combat: ports.combat,
    cities: ports.cities,
    logistics: ports.logistics,
    workers: ports.workers,
    production: ports.production,
    artifacts: ports.artifacts,
    research: ports.research,
    diplomacy: ports.diplomacy,
    unitActions: ports.unitActions,
    turns: ports.turns,
    localGame: ports.localGame,
    save: ports.save,
  );
}

final class _FileAssets extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(await File(key).readAsBytes()));
}

const _assets = MapAssetPaths(
  document: 'assets/maps/aonw2_starter/map.json',
  bundleManifest: 'assets/maps/aonw2_starter/map_texture_manifest.json',
  scenarioDocument: 'assets/scenarios/aonw2_starter.json',
  actorPlayerId: 'player-1',
);
