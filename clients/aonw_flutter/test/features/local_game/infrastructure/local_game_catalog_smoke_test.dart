import 'dart:async';
import 'dart:io';

import 'package:aonw_flutter/features/cities/application/city_workflow.dart';
import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/game_session_state.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/production/application/production_session_port.dart';
import 'package:aonw_flutter/features/production/read_model/production_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the local catalog includes all five maps', () {
    final mapIds = LocalGameCatalog.entries.map((entry) => entry.mapId);
    expect(mapIds, hasLength(5));
    expect(mapIds.toSet(), hasLength(5));
    expect(
      LocalGameCatalog.hotseatEntries.map((entry) => entry.mapId),
      unorderedEquals(mapIds),
    );
  });

  for (final entry in LocalGameCatalog.entries) {
    test('${entry.mapId} reaches cities and worker production', () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssetBundle());
      addTearDown(gateway.close);

      expect(entry.participantIds, hasLength(entry.maximumPlayers));
      expect(entry.participantIds.toSet(), hasLength(entry.maximumPlayers));
      final scene = await gateway.startLocalMatch(_setup(entry));

      expect(scene.map.mapId, entry.mapId);
      expect(scene.map.cols, entry.columns);
      expect(scene.map.rows, entry.rows);
      expect(scene.player.actorPlayerId, entry.assets.actorPlayerId);
      expect(scene.player.fog.discoveredResources, isNotEmpty);
      expect(
        scene.player.participants.map((participant) => participant.id),
        entry.participantIds,
      );
      expect(scene.player.units, hasLength(2 * entry.maximumPlayers));
      for (final id in entry.participantIds) {
        final units = scene.player.units.where(
          (unit) => unit.ownerPlayerId == id,
        );
        expect(
          units.map((unit) => (unit.id, unit.kind)),
          unorderedEquals([
            ('$id-warrior', VisibleUnitKind.warrior),
            ('$id-settler', VisibleUnitKind.settler),
          ]),
        );
      }
      final founding = await _startFounding(gateway, scene);
      await _roundTripFounding(gateway, entry, founding);
      final next = await _playRound(gateway, founding);
      final queued = await _produceWorker(
        gateway.capabilities.production,
        next,
      );
      // Sequential founding completes when each owner becomes active again.
      final developed = await _playRound(gateway, queued);
      expect(
        developed.cities.map((city) => city.ownerPlayerId),
        unorderedEquals(entry.participantIds),
      );
    });
    test(
      '${entry.mapId} restores two humans after the first private handoff',
      () => _restoreHotseat(entry),
    );
  }
}

Future<void> _restoreHotseat(LocalGameCatalogEntryView entry) async {
  final gateway = EngineGameSessionGateway(assets: _FileAssetBundle());
  addTearDown(gateway.close);
  final setup = _setup(entry, hotseat: true);
  final players = entry.participantIds.take(2);
  final initial = await gateway.startLocalMatch(setup);
  expect(initial.player.units, hasLength(4));
  final ended = await gateway.capabilities.turns.endTurn(
    expectedRevision: initial.player.stamp.revision,
  );
  expect(ended.accepted, isTrue);
  expect(await gateway.nextLocalParticipant(players.first), players.last);
  final second = await gateway.handoffLocalActor(players.last);
  final document = await gateway.saveSession.exportSaveDocument();

  final reopened = EngineGameSessionGateway(assets: _FileAssetBundle());
  addTearDown(reopened.close);
  final restored = await reopened.saveSession.openSaveDocument(
    assets: entry.assets,
    document: document,
  );
  expect(restored.scene.map.mapId, entry.mapId);
  expect(restored.player.actorPlayerId, players.last);
  expect(
    restored.player.fog.discoveredResources,
    second.fog.discoveredResources,
  );
  expect(restored.player.stamp.stateDigest, second.stamp.stateDigest);
  expect(restored.player.participants.map((player) => player.id), players);
  expect(restored.controlPlan.requiresPrivateHandoff, isTrue);
  expect(
    restored.controlPlan.participants.map((p) => (p.id, p.name, p.control)),
    setup.participants.map((p) => (p.id, p.name, p.control)),
  );
  expect(
    restored.player.units.map((unit) => unit.id),
    unorderedEquals([
      for (final id in players) ...['$id-warrior', '$id-settler'],
    ]),
  );
  expect(await reopened.saveSession.exportSaveDocument(), document);
}

Future<PlayerMapView> _startFounding(
  EngineGameSessionGateway gateway,
  MapScene scene,
) async {
  final id = '${scene.player.actorPlayerId}-settler';
  final settler = scene.player.controlledUnitById(id)!;
  expect(settler.canOfferCityFounding, isTrue);
  final workflow = CityWorkflow(
    session: gateway.capabilities.cities,
    diagnosticReporter: (code, error, stack) => fail('$code $error\n$stack'),
  );
  final ready = GameSessionReady.initial(scene);
  var state = ready.withInteraction(
    ready.interaction.copyWith(
      selected: settler.coordinate,
      selectedUnitId: id,
    ),
  );

  Future<void> run(void Function(CityStatePublisher publish) dispatch) async {
    final done = Completer<void>();
    dispatch((next) {
      state = next;
      final city = next.interaction.city;
      if (city == null || (!city.loading && !city.commandPending)) {
        done.complete();
      }
    });
    await done.future.timeout(const Duration(seconds: 5));
    expect(state.interaction.city?.failure, isNull);
  }

  Future<CityFoundingOptionsView> preview([MapHexCoordinate? toggle]) async {
    await run((publish) {
      if (toggle == null) {
        workflow.openFounding(
          founderUnitId: id,
          readState: () => state,
          publish: publish,
          isDisposed: () => false,
        );
      } else {
        workflow.toggleFoundingHex(
          coordinate: toggle,
          readState: () => state,
          publish: publish,
          isDisposed: () => false,
        );
      }
    });
    final options = state.interaction.city!.foundingOptions!;
    expect(options.stamp.stateDigest, scene.player.stamp.stateDigest);
    expect(options.stamp.revision, scene.player.stamp.revision);
    return options;
  }

  final before = await gateway.saveSession.exportSaveDocument();
  final initial = await preview();
  expect(initial.center, settler.coordinate);
  expect(initial.selectedControlledHexes, isEmpty);
  expect(initial.canConfirm, isFalse);
  final bridge = initial.availableControlledHexes.first;
  final first = await preview(bridge);
  expect(first.selectedControlledHexes, [bridge]);
  expect(first.canConfirm, isFalse);
  final outer = first.availableControlledHexes.firstWhere(
    (hex) => !initial.availableControlledHexes.contains(hex),
  );
  final complete = await preview(outer);
  expect(complete.selectedControlledHexes, unorderedEquals([bridge, outer]));
  expect(complete.canConfirm, isTrue);
  final pruned = await preview(bridge);
  expect(pruned.selectedControlledHexes, isEmpty);
  expect(pruned.canConfirm, isFalse);

  await preview(bridge);
  workflow.cancelFounding(
    readState: () => state,
    publish: (next) => state = next,
  );
  expect(state.interaction.city, isNull);
  expect(state.interaction.selectedUnitId, id);
  expect((await preview()).selectedControlledHexes, isEmpty);
  expect(await gateway.saveSession.exportSaveDocument(), before);

  await preview(bridge);
  expect((await preview(outer)).canConfirm, isTrue);
  await run(
    (publish) => workflow.confirmFounding(
      readState: () => state,
      publish: publish,
      isDisposed: () => false,
    ),
  );
  expect(state.interaction.city, isNull);
  expect(state.recipient.controlledUnitById(id)?.cityFoundingRemainingTurns, 1);
  return state.recipient;
}

Future<void> _roundTripFounding(
  EngineGameSessionGateway gateway,
  LocalGameCatalogEntryView entry,
  PlayerMapView founding,
) async {
  final reopened = EngineGameSessionGateway(assets: _FileAssetBundle());
  try {
    final save = await gateway.saveSession.exportSaveDocument();
    final restored = await reopened.saveSession.openSaveDocument(
      assets: entry.assets,
      document: save,
    );
    expect(restored.player.stamp.stateDigest, founding.stamp.stateDigest);
    expect(await reopened.saveSession.exportSaveDocument(), save);

    final replay = await reopened.replaySession.openReplayDocument(
      assets: entry.assets,
      document: await gateway.replaySession.exportReplayDocument(),
    );
    expect(replay.entryCount, 1);
    final finalFrame = await reopened.replaySession.seekReplay(
      replay.entryCount,
    );
    expect(
      finalFrame.scene.player.stamp.stateDigest,
      founding.stamp.stateDigest,
    );
  } finally {
    await reopened.close();
  }
}

Future<PlayerMapView> _playRound(
  EngineGameSessionGateway gateway,
  PlayerMapView player,
) async {
  final ended = await gateway.capabilities.turns.endTurn(
    expectedRevision: player.stamp.revision,
  );
  expect(ended.accepted, isTrue);
  var current = ended.player!;
  var previous = player.actorPlayerId;
  for (final participant in player.participants.skip(1)) {
    final next = await gateway.nextLocalParticipant(previous);
    expect(next, participant.id);
    final execution = await gateway.advanceAiTurn(
      LocalAiTurnRequestView(
        aiPlayerId: participant.id,
        humanPlayerId: player.actorPlayerId,
      ),
    );
    expect(execution.completedTurn, isTrue);
    current = execution.player;
    previous = participant.id;
  }
  expect(current.actorPlayerId, player.actorPlayerId);
  expect(current.turnView.number, player.turnView.number + 1);
  return current;
}

Future<PlayerMapView> _produceWorker(
  ProductionSessionPort production,
  PlayerMapView player,
) async {
  final city = player.cities.singleWhere(
    (city) => city.ownerPlayerId == player.actorPlayerId,
  );
  final overview = await production.productionOverview(
    expectedRevision: player.stamp.revision,
    cityId: city.id,
  );
  const target = UnitProductionTargetView(VisibleUnitKind.worker);
  final worker = overview.options.units.singleWhere(
    (unit) => sameProductionTarget(unit.option.target, target),
  );
  expect(worker.option.blocker, isNull);
  final result = await production.executeProductionAction(
    expectedRevision: player.stamp.revision,
    action: StartUnitProductionActionView(
      cityId: city.id,
      unit: target.unit,
      resourceOptionIndex: worker.resourceOptions.isEmpty
          ? null
          : worker.affordableResourceOptionIndices.first,
    ),
  );
  expect(result.accepted, isTrue, reason: result.rejectionCode?.name);
  final queue = result.player!.cityById(city.id)?.ownedDetails?.productionQueue;
  expect(queue?.target, target.unit.name);
  return result.player!;
}

LocalMatchSetupView _setup(
  LocalGameCatalogEntryView entry, {
  bool hotseat = false,
}) {
  final count = hotseat ? 2 : entry.maximumPlayers;
  return LocalMatchSetupView(
    assets: entry.assets,
    participants: [
      for (var index = 0; index < count; index++)
        LocalParticipantSetupView(
          id: entry.participantIds[index],
          name: 'Player ${index + 1}',
          colorValue: 0xff000000 + index,
          country: LocalPlayerCountryView.values[index],
          control: hotseat || index == 0
              ? LocalPlayerControlView.human
              : LocalPlayerControlView.ai,
          ai: hotseat || index == 0
              ? null
              : LocalAiProfileView(seed: index + 1),
        ),
    ],
    fogEnabled: false,
    paceProfile: hotseat
        ? LocalPaceProfileView.unlimited
        : LocalPaceProfileView.normal90,
  );
}

final class _FileAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
