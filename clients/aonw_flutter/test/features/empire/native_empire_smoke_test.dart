import 'dart:io';

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/application/map_session_port.dart';
import 'package:aonw_flutter/features/map/infrastructure/engine_game_session_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'native empire inspection uses the application port and preserves state',
    () async {
      final gateway = EngineGameSessionGateway(assets: _FileAssetBundle());
      addTearDown(gateway.close);
      final scene = await gateway.load(MapAssetPaths.starter);
      final view = await gateway.capabilities.empire.empireOverview(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(view.movementUnitsPerPoint, isPositive);
      expect(
        view.units.map((unit) => unit.unitId).toSet(),
        scene.player.units
            .where((unit) => scene.player.controlledUnitById(unit.id) != null)
            .map((unit) => unit.id)
            .toSet(),
      );
      expect(
        view.cities.map((city) => city.cityId).toSet(),
        scene.player.cities
            .where((city) => scene.player.controlledCityById(city.id) != null)
            .map((city) => city.id)
            .toSet(),
      );
      expect(view.stamp.stateDigest, scene.player.stamp.stateDigest);
      final repeated = await gateway.capabilities.empire.empireOverview(
        expectedRevision: scene.player.stamp.revision,
      );
      expect(repeated.statistics.units, view.statistics.units);
      expect(repeated.stamp.stateDigest, view.stamp.stateDigest);
    },
  );
  test(
    'native census rejects stale revision and changes no snapshot',
    () async {
      final session = (await createAonwEngineSession())!;
      addTearDown(session.close);
      Future<AonwClientResponse> request(AonwClientRequest r) async =>
          AonwClientResponse.parse(await session.requestJson(r.toJson()));
      final features = (await request(
        AonwClientRequest.capabilities(),
      )).require<AonwCapabilitiesResponse>().features;
      expect(features, contains(AonwClientFeature.empireOverview));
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
                AonwEmpireRequest.overview(
                  expectedRevision: opened.stamp.revision,
                ),
              )).require<AonwQueryResponse>().result
              as AonwEmpireOverviewResult;
      expect(overview.statistics.units, overview.units.length);
      expect(
        (await request(
          AonwEmpireRequest.overview(expectedRevision: 99),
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
