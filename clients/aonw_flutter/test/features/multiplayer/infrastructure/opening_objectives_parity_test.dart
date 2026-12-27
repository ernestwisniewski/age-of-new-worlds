import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/application/network_game_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/multiplayer/infrastructure/serverpod_game_transport.dart';
import 'package:aonw_flutter/features/objectives/read_model/active_objectives.dart';
import 'package:aonw_server_client/aonw_server_client.dart' as server;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../integration_test/support/native_replay_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Serverpod resync preserves the local opening goals and private fog',
    () async {
      final runtime = (await createAonwEngineSession())!;
      final local = EngineGameSessionGateway(
        assets: rootBundle,
        sessionFactory: () async => runtime,
      );
      final remote = EngineGameSessionGateway(assets: rootBundle);
      addTearDown(local.close);
      addTearDown(remote.close);
      final setup = nativeReplaySetup();
      final initial = await local.startLocalMatch(setup);
      final actor = initial.player.actorPlayerId;
      final map = LocalGameCatalog.entries.singleWhere(
        (entry) => entry.mapId == initial.map.mapId,
      );

      // Send only the actor's snapshot through the multiplayer decoder.
      final restored = await remote.startRemoteMatch(
        assets: setup.assets,
        session: ServerpodGameTransport(
          setup: NetworkMatchSetupView(
            matchId: 'opening',
            playerId: actor,
            mapId: map.mapId,
            mapHash: initial.map.contentHash,
            rulesetId: map.rulesetId,
            rulesetHash: initial.player.stamp.rulesetHash,
          ),
          resync: (id) async {
            final response = await runtime.requestJson(
              AonwClientRequest.snapshot().toJson(),
            );
            final envelope = jsonDecode(response) as Map<String, dynamic>;
            return server.GameResync(
              matchId: id,
              playerId: actor,
              eventOffset: 0,
              snapshotJson: jsonEncode(
                envelope['outcome']['response']['snapshot'],
              ),
            );
          },
          query: (_) => fail('Objectives must use the recipient snapshot.'),
          command: (_) => fail('Opening guidance must not issue orders.'),
          reconnect: () async => fail('Unexpected reconnect.'),
        ),
      );

      expect(restored.player.actorPlayerId, actor);
      expect(restored.player.stamp.matches(initial.player.stamp), isTrue);
      expect(restored.player.participants, hasLength(2));
      expect(restored.player.units.map((unit) => unit.ownerPlayerId), [
        actor,
        actor,
      ]);
      final fog = restored.player.fog;
      expect(fog.enabled, isTrue);
      expect(fog.discoveredHexes, initial.player.fog.discoveredHexes);
      expect(fog.discoveredHexes.length, lessThan(restored.map.tiles.length));
      final goals = _goals(restored);
      expect(goals, _goals(initial));
      expect(goals.map((goal) => goal.$1), [
        ObjectiveTask.chooseResearch,
        ObjectiveTask.foundCapital,
        ObjectiveTask.exploreNearby,
      ]);
      expect(goals.last.$2, fog.discoveredHexes.length);
    },
  );
}

List<(ObjectiveTask, int, int, String?)> _goals(MapScene scene) => [
  for (final goal in activeObjectives(
    player: scene.player,
    sites: scene.map.objectives,
    mapTileCount: scene.map.tiles.length,
  ))
    (goal.task, goal.current, goal.target, goal.site?.id),
];
