part of 'native_merchant_orders_smoke_test.dart';

final class _MerchantHarness {
  const _MerchantHarness(this.transport, this.gateway, this.controller);
  final _CountingMerchantSession transport;
  final EngineGameSessionGateway gateway;
  final MapCoordinator controller;

  static Future<_MerchantHarness> open() async {
    final native = await createAonwEngineSession();
    expect(native, isNotNull);
    final transport = _CountingMerchantSession(native!);
    final gateway = EngineGameSessionGateway(
      assets: _FileAssets(),
      sessionFactory: () async => transport,
    );
    final ports = gateway.capabilities;
    final controller = MapCoordinator(
      capabilities: GameSessionCapabilities(
        map: _SavedMerchantSession(gateway),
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
      ),
      assets: _assets,
    );
    return _MerchantHarness(transport, gateway, controller);
  }
}

final class _CountingMerchantSession implements AonwEngineSession {
  _CountingMerchantSession(this.native);
  final AonwEngineSession native;
  var orders = 0;
  var cancellations = 0;
  final results = <AonwCommandResult>[];
  final cancelResults = <AonwCommandResult>[];

  @override
  Future<String> requestJson(String document) async {
    final request =
        (jsonDecode(document) as Map<String, dynamic>)['request']
            as Map<String, dynamic>;
    final operation = request['command'];
    final type = operation is Map<String, dynamic> ? operation['type'] : null;
    final merchantOrder =
        type == 'assignMerchantTradeRoute' || type == 'moveMerchantToCity';
    if (merchantOrder) orders++;
    if (type == 'cancelUnitAction') cancellations++;
    final response = await native.requestJson(document);
    if (merchantOrder) {
      results.add(
        AonwClientResponse.parse(
          response,
        ).require<AonwCommandResponse>().result,
      );
    }
    if (type == 'cancelUnitAction') {
      cancelResults.add(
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

// Rust authors and validates this save; Dart only reads canonical state.
final class _SavedMerchantSession implements MapSessionPort {
  const _SavedMerchantSession(this.gateway);
  final EngineGameSessionGateway gateway;

  @override
  Future<MapScene> load(MapAssetPaths assets) async =>
      (await gateway.saveSession.openSaveDocument(
        assets: assets,
        document: File(
          '../../engine/fixtures/merchant/native_merchant_save.json',
        ).readAsStringSync(),
      )).scene;

  @override
  Future<void> close() => gateway.close();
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
