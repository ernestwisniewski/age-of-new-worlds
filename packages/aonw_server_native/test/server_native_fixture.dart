part of 'identity_test.dart';

final class _ServerNativeFixture {
  _ServerNativeFixture() {
    world = host.prepareWorld(
      mapDocument: jsonEncode(_mapDocument()),
      rulesetId: 'aonw-standard',
    );
    final created = host.createMatchJson(
      world,
      jsonEncode({
        'apiVersion': aonwServerHostApiVersion,
        'mapHash': world.mapHash,
        'rulesetHash': world.rulesetHash,
        'scenarioDocument': jsonEncode(_scenarioDocument),
        'matchIdentity': _matchIdentity,
        'fogEnabled': true,
      }),
    );
    final initial = _object(created.requireSuccess('matchCreated')['result']);
    state = _object(initial['state']);
    behaviorFingerprint = initial['behaviorFingerprint'] as String;
    expect(behaviorFingerprint, isNotEmpty);
  }

  final host = AonwServerNativeHost();
  late final AonwPreparedServerWorld world;
  late final Map<String, Object?> state;
  late final String behaviorFingerprint;

  Map<String, Object?> persistedRequest() => {
    'apiVersion': aonwServerHostApiVersion,
    'behaviorFingerprint': behaviorFingerprint,
    'mapHash': world.mapHash,
    'rulesetHash': world.rulesetHash,
    'state': state,
  };
}

String _oldBehaviorFingerprint(String current) {
  final suffix = current.lastIndexOf('/behavior-');
  expect(suffix, greaterThan(0));
  final old = '${current.substring(0, suffix)}/behavior-11';
  expect(old, isNot(current));
  return old;
}

Map<String, Object?> _mapDocument() => {
  'schemaVersion': 1,
  'gridLayout': 'oddQFlatTop',
  'cols': 5,
  'rows': 5,
  'mapName': 'native-package-test',
  'defaultZoom': 1.0,
  'objectives': <Object?>[],
  'tiles': [
    for (var col = 0; col < 5; col++)
      for (var row = 0; row < 5; row++)
        {
          'col': col,
          'row': row,
          'terrainTags': ['plains'],
          'resources': <Object?>[],
          'height': 0,
        },
  ],
};

const _scenarioDocument = <String, Object?>{
  'schemaVersion': 1,
  'scenarioId': 'native-package-scenario',
  'mapId': 'native-package-test',
  'rulesetId': 'aonw-standard',
  'initialUnits': [
    {
      'id': 'unit-1',
      'ownerPlayerId': 'player-1',
      'kind': 'commander',
      'name': 'One',
      'col': 0,
      'row': 0,
    },
    {
      'id': 'unit-2',
      'ownerPlayerId': 'player-2',
      'kind': 'commander',
      'name': 'Two',
      'col': 4,
      'row': 4,
    },
  ],
};

const _matchIdentity = <String, Object?>{
  'matchRules': {
    'gameLength': {
      'kind': 'unlimited',
      'targetMinutes': null,
      'turnLimit': null,
      'paceProfile': 'unlimited',
      'scoreFallbackEnabled': false,
    },
    'victory': {
      'conquestEnabled': true,
      'dominationEnabled': true,
      'dominationControlPercent': 60,
      'dominationHoldTurns': 5,
      'scoreFallbackEnabled': false,
      'turnLimit': null,
      'hardTimeLimitMinutes': null,
      'culturalEnabled': true,
      'culturalRequiredArtifacts': 6,
      'culturalHoldTurns': 5,
    },
    'balance': <String, Object?>{},
  },
  'participants': [
    {
      'id': 'player-1',
      'name': 'One',
      'colorValue': 0xff0000ff,
      'country': 'poland',
      'kind': 'human',
      'ai': null,
    },
    {
      'id': 'player-2',
      'name': 'Two',
      'colorValue': 0x00ff00ff,
      'country': 'germany',
      'kind': 'human',
      'ai': null,
    },
  ],
  'gameMode': 'multiplayer',
};

Map<String, Object?> _object(Object? value) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('Expected a JSON object, got ${value.runtimeType}.');
}
