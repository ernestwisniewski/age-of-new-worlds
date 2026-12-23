import 'dart:convert';
import 'dart:js_interop';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/app/composition/app_composition.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_session_port.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/movement_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'gameplay.dart';
import 'storage.dart';

// Run with the production worker and assets. Use explicit checks because
// assertions are disabled in release builds.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final report = Uri.base.queryParameters['report'] == '1';
  final profile = Uri.base.queryParameters['profile'] == '1';
  const target = bool.fromEnvironment('dart.tool.dart2wasm') ? 'wasm' : 'js';
  final output = web.document.createElement('pre')
    ..id = 'aonw-results'
    ..setAttribute('data-target', target)
    ..setAttribute('data-status', 'running')
    ..setAttribute(
      'style',
      'position:fixed;inset:0;z-index:10000;'
          'background:white;color:black;overflow:auto;white-space:pre-wrap',
    );
  web.document.body!.appendChild(output);

  final log = StringBuffer();
  final checks = <String, Future<void> Function()>{
    'Worker handshake and queued requests': _worker,
    'Empire and worker forecasts': _forecasts,
    'AI seed precision': _seeds,
    'Movement and stale revision': _movement,
    'AI turn, save and replay': _aiRoundTrip,
    'Map catalog': _catalog,
    for (final entry in LocalGameCatalog.entries)
      'Hotseat on ${entry.mapId}': () => _hotseat(entry),
    'Browser storage': checkBrowserStorage,
    'Production menu': _menu,
    'Dravonia gameplay': () async {
      if (profile) output.setAttribute('hidden', '');
      try {
        await checkWebGameplay(log, profile: profile);
      } finally {
        output.removeAttribute('hidden');
      }
    },
  };
  var passed = 0;
  for (final check in checks.entries) {
    output.textContent = '${log}Running ${check.key}';
    try {
      final elapsed = Stopwatch()..start();
      await check.value().timeout(const Duration(seconds: 60));
      log.writeln('PASS ${check.key} (${elapsed.elapsedMilliseconds} ms)');
      passed++;
    } on Object catch (error, stack) {
      log.writeln('FAIL ${check.key}\n$error\n$stack');
    }
  }
  final status = passed == checks.length ? 'passed' : 'failed';
  final summary = '${log}Passed $passed of ${checks.length}';
  output.textContent = summary;
  output.setAttribute('data-status', status);
  if (report) {
    final request = web.RequestInit(
      method: 'POST',
      body: '$status:$target\n$summary'.toJS,
    );
    await web.window.fetch('/__results'.toJS, request).toDart;
  }
}

Future<void> _worker() async {
  final session = await createAonwEngineSession();
  if (session == null) throw StateError('Engine worker did not start');
  try {
    if (!aonwEngineClientAvailable || !aonwEngineClientIdentity.isCompatible) {
      throw StateError('Loaded engine did not pass the handshake');
    }
    final map = await rootBundle.loadString(MapAssetPaths.starter.document);
    final replies = await Future.wait([
      session.send(AonwClientRequest.capabilities()),
      session.send(AonwClientRequest.inspectMap(mapDocument: map)),
    ]);
    replies.first.require<AonwCapabilitiesResponse>();
    replies.last.require<AonwMapInspectedResponse>();
  } finally {
    await session.close();
  }
}

Future<void> _forecasts() async {
  final session = await createAonwEngineSession();
  if (session == null) throw StateError('Engine worker did not start');
  try {
    final opened = (await session.send(
      AonwClientRequest.openSession(
        mapDocument: await rootBundle.loadString(
          MapAssetPaths.starter.document,
        ),
        scenarioDocument: jsonEncode(const {
          'schemaVersion': 1,
          'scenarioId': 'web-worker',
          'mapId': 'aonw2_starter',
          'rulesetId': 'aonw-standard',
          'initialUnits': [
            {
              'id': 'builder',
              'ownerPlayerId': 'preview-player',
              'kind': 'worker',
              'name': 'Worker',
              'col': 1,
              'row': 1,
            },
          ],
        }),
        actorPlayerId: 'preview-player',
      ),
    )).require<AonwSessionOpenedResponse>();
    final revision = opened.stamp.revision;
    final empire =
        (await session.send(
              AonwEmpireRequest.overview(expectedRevision: revision),
            )).require<AonwQueryResponse>().result
            as AonwEmpireOverviewResult;
    final worker =
        (await session.send(
              AonwWorkerRequest.options(
                expectedRevision: revision,
                unitId: 'builder',
              ),
            )).require<AonwQueryResponse>().result
            as AonwWorkerOptionsResult;
    if (empire.movementUnitsPerPoint <= 0 ||
        empire.units.single.unitId != worker.unitId ||
        worker.blockedImprovements.isEmpty ||
        !worker.canBuildRoad ||
        worker.roadBuildTurns == null ||
        worker.roadRejectionCode != null ||
        worker.stamp.stateDigest != opened.stamp.stateDigest) {
      throw StateError('Inconsistent empire or worker forecast');
    }
  } finally {
    await session.close();
  }
}

Future<void> _seeds() async {
  AonwAiPlayer ai(int seed) => AonwAiPlayer(
    strategyId: AonwAiStrategyId.basic,
    difficulty: AonwAiDifficulty.normal,
    persona: AonwAiPersona.balanced,
    seed: seed,
  );
  for (final sign in [-1, 1]) {
    final seed = sign * 9007199254740991;
    if (ai(seed).seed != seed) throw StateError('Seed lost precision');
    try {
      ai(seed + sign);
      throw StateError('Accepted an unsafe web seed');
    } on ArgumentError {
      // The next integer is outside the portable range.
    }
  }
}

Future<void> _menu() async {
  final root = AppComposition.production().root;
  runApp(root);
  final keys = <Key>{};
  void collect(Element element) {
    final key = element.widget.key;
    if (key != null) keys.add(key);
    element.visitChildren(collect);
  }

  try {
    for (var i = 0; i < 60; i++) {
      await WidgetsBinding.instance.endOfFrame;
      keys.clear();
      WidgetsBinding.instance.rootElement?.visitChildren(collect);
      if (keys.contains(const ValueKey('main-menu-panel'))) break;
    }
    if (!keys.containsAll(const [
          ValueKey('single-player'),
          ValueKey('hotseat'),
          ValueKey('load-game'),
        ]) ||
        keys.contains(const ValueKey('multiplayer')) ||
        keys.contains(const ValueKey('exit-game')) ||
        root.multiplayerController != null ||
        root.multiplayerAccessController != null) {
      throw StateError('Expected the local-play menu');
    }
  } finally {
    runApp(const SizedBox.shrink());
    await WidgetsBinding.instance.endOfFrame;
  }
}

Future<void> _catalog() async {
  const requiredMaps = {
    'aonw2_starter',
    'dravonia',
    'myranth',
    'terenos',
    'verdantia',
  };
  final ids = LocalGameCatalog.entries.map((entry) => entry.mapId).toSet();
  if (!ids.containsAll(requiredMaps) ||
      ids.length != LocalGameCatalog.entries.length) {
    throw StateError('Missing or duplicated map in $ids');
  }
}

Future<void> _movement() async {
  final gateway = EngineGameSessionGateway(assets: rootBundle);
  try {
    final scene = await gateway.load(MapAssetPaths.starter);
    final unit = scene.player.units.single;
    final revision = scene.player.stamp.revision;
    const target = (col: 2, row: 2);
    final reachable = await gateway.reachable(
      expectedRevision: revision,
      unitId: unit.id,
    );
    final route = await gateway.routePlan(
      expectedRevision: revision,
      unitId: unit.id,
      target: target,
    );
    if (!reachable.canStartTargeting(scene.player) ||
        reachable.tileAt(target) == null ||
        route.steps.first.coordinate != unit.coordinate ||
        route.steps.last.coordinate != target) {
      throw StateError('Unexpected route for ${unit.id}');
    }
    final moved = await gateway.moveUnit(
      expectedRevision: revision,
      unitId: unit.id,
      target: target,
    );
    if (!moved.accepted ||
        moved.player?.stamp.revision != revision + 1 ||
        moved.player?.units.single.coordinate != target ||
        moved.execution?.evidence?.steps.last.coordinate != target) {
      throw StateError('Move did not reach $target');
    }
    final stale = await gateway.moveUnit(
      expectedRevision: revision,
      unitId: unit.id,
      target: unit.coordinate,
    );
    if (stale.rejectionCode != CommandRejectionCodeView.staleRevision) {
      throw StateError('Expected a stale revision rejection');
    }
  } finally {
    await gateway.close();
  }
}

LocalMatchSetupView _duel(LocalGameCatalogEntryView map, {required bool ai}) =>
    LocalMatchSetupView(
      assets: map.assets,
      fogEnabled: !ai,
      participants: [
        LocalParticipantSetupView(
          id: map.participantIds.first,
          name: 'Player 1',
          colorValue: 0xff3d5a80,
          country: LocalPlayerCountryView.poland,
          control: LocalPlayerControlView.human,
        ),
        LocalParticipantSetupView(
          id: map.participantIds[1],
          name: 'Player 2',
          colorValue: 0xffee6c4d,
          country: LocalPlayerCountryView.japan,
          control: ai
              ? LocalPlayerControlView.ai
              : LocalPlayerControlView.human,
          ai: ai ? const LocalAiProfileView(seed: 42) : null,
        ),
      ],
    );

Future<void> _hotseat(LocalGameCatalogEntryView map) async {
  final gateway = EngineGameSessionGateway(assets: rootBundle);
  try {
    final scene = await gateway.startLocalMatch(_duel(map, ai: false));
    if (scene.map.mapId != map.mapId ||
        scene.map.cols != map.columns ||
        scene.map.rows != map.rows ||
        scene.player.stamp.mapHash != scene.map.contentHash ||
        scene.reference.pages.isEmpty ||
        !scene.player.fog.enabled) {
      throw StateError('Incorrect map, artwork or fog for ${map.mapId}');
    }
    final ended = await gateway.turnSession.endTurn(
      expectedRevision: scene.player.stamp.revision,
    );
    if (!ended.accepted) throw StateError('Human turn rejected');
    final next = await gateway.nextLocalParticipant(scene.player.actorPlayerId);
    if (next == null || next != map.participantIds[1]) {
      throw StateError('Incorrect next participant');
    }
    final second = await gateway.handoffLocalActor(next);
    if (second.actorPlayerId != next || !second.fog.enabled) {
      throw StateError('Incorrect recipient after private handoff');
    }
  } finally {
    await gateway.close();
  }
}

Future<void> _aiRoundTrip() async {
  final map = LocalGameCatalog.entries.singleWhere(
    (entry) => entry.id == LocalGameScenarioView.starterDuel,
  );
  final gateway = EngineGameSessionGateway(assets: rootBundle);
  final String digest;
  final String save;
  final String replay;
  try {
    final scene = await gateway.startLocalMatch(_duel(map, ai: true));
    final ended = await gateway.turnSession.endTurn(
      expectedRevision: scene.player.stamp.revision,
    );
    if (!ended.accepted) throw StateError('Human turn rejected');
    final turn = await gateway.advanceAiTurn(
      LocalAiTurnRequestView(
        aiPlayerId: map.participantIds[1],
        humanPlayerId: scene.player.actorPlayerId,
      ),
    );
    if (!turn.completedTurn ||
        turn.executedCommands == 0 ||
        turn.player.actorPlayerId != scene.player.actorPlayerId ||
        turn.player.turnView.number != scene.player.turnView.number + 1) {
      throw StateError('AI turn did not return control to the human');
    }
    digest = turn.player.stamp.stateDigest;
    save = await gateway.saveSession.exportSaveDocument();
    replay = await gateway.replaySession.exportReplayDocument();
  } finally {
    await gateway.close();
  }

  final stored = await roundTripStorage(save, replay);
  final fresh = EngineGameSessionGateway(assets: rootBundle);
  try {
    final restored = await fresh.saveSession.openSaveDocument(
      assets: map.assets,
      document: stored.save,
    );
    if (restored.player.stamp.stateDigest != digest ||
        await fresh.saveSession.exportSaveDocument() != save) {
      throw StateError('Save changed after closing and reopening the worker');
    }
    final opened = await fresh.replaySession.openReplayDocument(
      assets: map.assets,
      document: stored.replay,
    );
    final frame = await fresh.replaySession.seekReplay(opened.entryCount);
    if (opened.entryCount < 2 ||
        frame.scene.player.stamp.stateDigest != digest) {
      throw StateError('Replay diverged from the played match');
    }
  } finally {
    await fresh.close();
  }
}
