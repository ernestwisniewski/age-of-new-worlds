part of 'engine_game_combat_queue_test.dart';

final _queueAssets = MapAssetPaths(
  document: MapAssetPaths.starter.document,
  bundleManifest: MapAssetPaths.starter.bundleManifest,
  scenarioDocument: MapAssetPaths.starter.scenarioDocument,
  actorPlayerId: 'human',
);

final class _QueueAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

final class _QueuedEngineSession implements AonwEngineSession {
  Completer<String>? previewReply;
  var previewCalls = 0;
  var attackCalls = 0;

  @override
  Future<String> requestJson(String request) async {
    final root = jsonDecode(request) as Map<String, dynamic>;
    final body = root['request'] as Map<String, dynamic>;
    switch (body['type']) {
      case 'capabilities':
        return _successResponse({
          'type': 'capabilities',
          'features': AonwClientFeature.values
              .map((feature) => feature.name)
              .toList(),
        });
      case 'inspectMap':
        return _mapResponse();
      case 'openSession':
        return _successResponse({
          'type': 'sessionOpened',
          'stamp': _snapshotJson()['stamp'],
        });
      case 'snapshot':
        return _successResponse({
          'type': 'snapshot',
          'snapshot': _snapshotJson(),
        });
      case 'query':
        previewCalls += 1;
        return previewReply?.future ?? Future.value(_combatPreviewResponse());
      case 'command':
        attackCalls += 1;
        throw StateError('A superseded attack must never be sent.');
      default:
        throw StateError('Unexpected request: $body');
    }
  }

  @override
  Future<void> close() async {}
}

Map<String, dynamic> _manifestJson() =>
    jsonDecode(File(MapAssetPaths.starter.bundleManifest).readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _snapshotJson() {
  final envelope =
      jsonDecode(
            File(
              '../../tests/fixtures/client_protocol/observed_replay_frame_response.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final snapshot =
      envelope['outcome']['response']['snapshot'] as Map<String, dynamic>;
  snapshot['stamp']['revision'] = 0;
  snapshot['stamp']['mapHash'] = _manifestJson()['mapContentHash'];
  return snapshot;
}

String _mapResponse() {
  final envelope =
      jsonDecode(
            File(
              '../../tests/fixtures/client_protocol/map_inspected_response.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final map = envelope['outcome']['response']['map'] as Map<String, dynamic>;
  final manifest = _manifestJson();
  final cols = manifest['cols'] as int;
  final rows = manifest['rows'] as int;
  final seed = Map<String, dynamic>.from(
    map['tiles'].first as Map<String, dynamic>,
  );
  map['mapId'] = manifest['mapId'];
  map['contentHash'] = manifest['mapContentHash'];
  map['cols'] = manifest['cols'];
  map['rows'] = manifest['rows'];
  map['tiles'] = [
    for (var row = 0; row < rows; row++)
      for (var col = 0; col < cols; col++)
        {
          ...seed,
          'coordinate': {'col': col, 'row': row},
        },
  ];
  map['objectives'] = <Object?>[];
  return jsonEncode(envelope);
}

String _successResponse(Map<String, Object?> response) => jsonEncode({
  'apiVersion': aonwClientApiVersion,
  'outcome': {'status': 'success', 'response': response},
});

String _combatPreviewResponse() => _successResponse({
  'type': 'query',
  'result': {
    'type': 'combatPreview',
    'stamp': _snapshotJson()['stamp'],
    'preview': {
      'attackerUnitId': 'human-unit',
      'target': {'type': 'unit', 'unitId': 'visible-ai'},
      'distance': 1,
      'attacker': _queueStatsJson,
      'defender': _queueStatsJson,
      'outgoingDamageMin': 1,
      'outgoingDamageMax': 2,
      'retaliationDamageMin': 1,
      'retaliationDamageMax': 2,
    },
  },
});

const _queueStatsJson = {
  'attack': 3,
  'defense': 3,
  'hitPoints': 10,
  'range': 1,
  'mobility': 4,
  'modifiers': <Object?>[],
};

CombatAttackView _queueAttack(SessionStampView stamp) {
  final stats = CombatStatsView(
    attack: 3,
    defense: 3,
    hitPoints: 10,
    range: 1,
    mobility: 4,
    modifiers: const [],
  );
  return CombatAttackView(
    cityConquestAction: CityConquestActionView.capture,
    preview: CombatPreviewView(
      stamp: stamp,
      attackerUnitId: 'human-unit',
      defenderCoordinate: (col: 1, row: 0),
      target: const CombatTargetView(
        kind: CombatTargetKindView.unit,
        id: 'visible-ai',
      ),
      distance: 1,
      attacker: stats,
      defender: stats,
      outgoingDamageMin: 1,
      outgoingDamageMax: 2,
      retaliationDamageMin: 1,
      retaliationDamageMax: 2,
    ),
  );
}
