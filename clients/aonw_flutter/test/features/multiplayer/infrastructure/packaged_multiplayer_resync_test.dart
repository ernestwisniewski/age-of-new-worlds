import 'dart:convert';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/application/network_game_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_map_assets.dart';
import 'package:aonw_flutter/features/multiplayer/application/multiplayer_session_port.dart';
import 'package:aonw_flutter/features/multiplayer/infrastructure/multiplayer_match_document_source.dart';
import 'package:aonw_flutter/features/multiplayer/infrastructure/serverpod_game_transport.dart';
import 'package:aonw_flutter/features/multiplayer/read_model/multiplayer_view.dart';
import 'package:aonw_server_client/aonw_server_client.dart' as server;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'two clients keep private Dravonia views across a missed turn submission',
    () async {
      final documents =
          await AssetMultiplayerMatchDocumentSource(assets: rootBundle).load(
            const MultiplayerMatchSetupView(
              mapId: 'dravonia',
              creatorCountry: 'poland',
              fogEnabled: true,
            ),
          );
      final runtime = (await createAonwEngineSession())!;
      addTearDown(runtime.close);
      final initial = await _openSharedWorld(runtime, documents);
      final host = EngineGameSessionGateway(assets: rootBundle);
      final guest = EngineGameSessionGateway(assets: rootBundle);
      addTearDown(host.close);
      addTearDown(guest.close);
      final notices = <String>[];
      var eventOffset = 0;

      Future<PlayerMapView> connect(
        EngineGameSessionGateway client,
        String playerId, {
        bool interrupt = false,
      }) async {
        final setup = NetworkMatchSetupView(
          matchId: 'shared-match',
          playerId: playerId,
          mapId: documents.mapId,
          mapHash: initial.mapHash,
          rulesetId: documents.rulesetId,
          rulesetHash: initial.rulesetHash,
        );
        final transport = ServerpodGameTransport(
          setup: setup,
          resync: (matchId) async {
            expect(matchId, setup.matchId);
            if (interrupt) {
              interrupt = false;
              throw const MultiplayerSessionException(
                code: 'connection_interrupted',
                message: 'Lost connection before resync.',
                retryable: true,
              );
            }
            await _select(runtime, playerId);
            final json = await runtime.requestJson(
              AonwClientRequest.snapshot().toJson(),
            );
            final envelope = jsonDecode(json) as Map<String, dynamic>;
            return server.GameResync(
              matchId: matchId,
              playerId: playerId,
              eventOffset: eventOffset,
              snapshotJson: jsonEncode(
                envelope['outcome']['response']['snapshot'],
              ),
            );
          },
          query: (_) => throw UnimplementedError(),
          command: (_) => throw UnimplementedError(),
          reconnect: () async => notices.add('reconnect'),
          onReconnecting: () => notices.add('interrupted'),
          onRecovered: () => notices.add('ready'),
        );
        final scene = await client.startRemoteMatch(
          assets: multiplayerMapAssets(
            mapId: setup.mapId,
            rulesetId: setup.rulesetId,
            playerId: setup.playerId,
          )!,
          session: transport,
        );
        expect(scene.map.mapId, 'dravonia');
        final player = scene.player;
        expect(player.actorPlayerId, playerId);
        expect(player.fog.enabled, isTrue);
        expect(
          player.units.map((unit) => unit.id),
          unorderedEquals(['$playerId-warrior', '$playerId-settler']),
        );
        expect(
          player.controlledUnitById('$playerId-settler')?.canOfferCityFounding,
          !player.turnView.ownSubmitted,
        );
        return player;
      }

      final owner = await connect(host, 'player-1');
      final visitor = await connect(guest, 'player-2');
      expect(visitor.stamp.stateDigest, owner.stamp.stateDigest);
      expect(visitor.turnView.submittedCount, 0);
      expect(notices, isEmpty);

      await _select(runtime, 'player-1');
      final result = (await runtime.send(
        AonwClientRequest.endTurn(expectedRevision: owner.stamp.revision),
      )).require<AonwCommandResponse>().result;
      expect(result.accepted, isTrue);
      eventOffset += result.events.length;
      final restored = await connect(guest, 'player-2', interrupt: true);
      expect(notices, ['interrupted', 'reconnect', 'ready']);
      expect(restored.stamp.revision, greaterThan(visitor.stamp.revision));
      expect(restored.stamp.stateDigest, result.stamp.stateDigest);
      expect(restored.turnView.submittedCount, 1);
      expect(restored.turnView.ownSubmitted, isFalse);
      expect((await connect(host, 'player-1')).turnView.ownSubmitted, isTrue);
    },
  );
}

// The native hot-seat adapter exposes both recipient projections from one
// Rust world. The clients still use the Serverpod resync protocol and loader.
Future<AonwSessionStamp> _openSharedWorld(
  AonwEngineSession runtime,
  MultiplayerMatchDocuments documents,
) async {
  final identity =
      jsonDecode(documents.matchIdentityDocument) as Map<String, dynamic>;
  identity['gameMode'] = AonwGameMode.hotSeat.name;
  final result = await runtime.requestJson(
    jsonEncode({
      'apiVersion': aonwClientApiVersion,
      'request': {
        'type': 'startMatch',
        'mapDocument': documents.mapDocument,
        'scenarioDocument': documents.scenarioDocument,
        'actorPlayerId': documents.creatorPlayerId,
        'matchIdentity': identity,
        'fogMode': documents.fogEnabled ? 'enabled' : 'disabled',
      },
    }),
  );
  return AonwClientResponse.parse(
    result,
  ).require<AonwSessionOpenedResponse>().stamp;
}

Future<void> _select(AonwEngineSession runtime, String playerId) async {
  (await runtime.send(
    AonwClientRequest.handoffActor(actorPlayerId: playerId),
  )).require<AonwActorHandedOffResponse>();
}
