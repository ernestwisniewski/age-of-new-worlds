import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'native activity inspection uses the application port and preserves state',
    () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssetBundle());
      addTearDown(gateway.close);
      final scene = await gateway.load(MapAssetPaths.starter);
      final view = await gateway.capabilities.activity.activityHistory(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(view.entries, isEmpty);
      final timeline = await gateway.capabilities.activity.activityTimeline(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(timeline.points, isEmpty);
      expect(timeline.recipientPlayerId, view.recipientPlayerId);
      expect(timeline.stamp.stateDigest, view.stamp.stateDigest);
      expect(view.stamp.stateDigest, scene.player.stamp.stateDigest);
      final repeated = await gateway.capabilities.activity.activityHistory(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(repeated.entries, isEmpty);
      expect(repeated.stamp.stateDigest, view.stamp.stateDigest);
    },
  );
  test(
    'native activity rejects stale revision and changes no snapshot',
    () async {
      final session = (await createAonwEngineSession())!;
      addTearDown(session.close);
      Future<AonwClientResponse> request(AonwClientRequest r) async =>
          AonwClientResponse.parse(await session.requestJson(r.toJson()));
      final features = (await request(
        AonwClientRequest.capabilities(),
      )).require<AonwCapabilitiesResponse>().features;
      expect(features, contains(AonwClientFeature.activityHistory));
      final opened = (await request(
        AonwClientRequest.openSession(
          mapDocument: File(
            'assets/maps/aonw2_starter/map.json',
          ).readAsStringSync(),
          scenarioDocument: File(
            'assets/scenarios/aonw2_starter.json',
          ).readAsStringSync(),
          actorPlayerId: 'preview-player',
        ),
      )).require<AonwSessionOpenedResponse>();
      final before = await session.requestJson(
        AonwClientRequest.snapshot().toJson(),
      );
      final overview =
          (await request(
                AonwActivityRequest.history(
                  expectedRevision: opened.stamp.revision,
                ),
              )).require<AonwQueryResponse>().result
              as AonwActivityHistoryResult;
      expect(overview.entries, isEmpty);
      expect(
        (await request(
          AonwActivityRequest.history(expectedRevision: 99),
        )).error!.code,
        'stale_revision',
      );
      expect(
        await session.requestJson(AonwClientRequest.snapshot().toJson()),
        before,
      );
    },
  );
}

final class _FileAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
