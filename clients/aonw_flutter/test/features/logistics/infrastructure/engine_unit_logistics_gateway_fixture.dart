part of 'engine_unit_logistics_gateway_test.dart';

final class _NoopEngineSession implements AonwEngineSession {
  @override
  Future<void> close() async {}

  @override
  Future<String> requestJson(String request) => throw UnimplementedError();
}

EngineGameSessionContext _context() {
  final scene = testMapScene(
    units: [
      testVisibleUnit(),
      testVisibleUnit(
        id: 'enemy',
        ownerPlayerId: 'another-player',
        coordinate: (col: 1, row: 0),
      ),
    ],
  );
  return (
    session: _NoopEngineSession(),
    map: scene.map,
    player: scene.player,
    cache: RecipientProjectionCache.open(snapshot: _snapshot(), map: scene.map),
    actorPlayerId: scene.player.actorPlayerId,
    generation: 1,
  );
}

AonwPlayerViewSnapshot _snapshot() => AonwPlayerViewSnapshot(
  stamp: AonwSessionStamp(
    revision: 0,
    stateDigest: 'b' * 64,
    mapHash: 'a' * 64,
    rulesetHash: 'c' * 64,
  ),
  turn: 1,
  turnMode: AonwTurnMode.sequential,
  participants: const [
    AonwPlayerParticipantView(
      id: 'preview-player',
      name: 'Player',
      colorValue: 0xff000000,
      country: AonwPlayerCountry.poland,
      kind: AonwPlayerKind.human,
    ),
  ],
  fog: const AonwPlayerFogView(
    enabled: false,
    discoveredHexes: [],
    visibleHexes: [],
  ),
  economy: AonwPlayerEconomyView.empty(),
  research: AonwPlayerResearchView.empty(),
  victory: AonwPlayerVictoryView.empty(),
  outcome: AonwGameOutcome(
    condition: AonwGameOutcomeCondition.ongoing,
    winnerPlayerId: null,
    scoreByPlayerId: const {'preview-player': 0},
  ),
  turnLifecycle: const AonwPlayerTurnLifecycle(
    canEndTurn: true,
    ownState: AonwPlayerTurnState.active,
    ownSubmitted: false,
    requiredSubmissionCount: 1,
    submittedCount: 0,
  ),
  pendingAction: null,
  cityFoundingDraft: null,
  diplomacy: const AonwPlayerDiplomacyView(
    relations: [],
    proposals: [],
    messages: [],
    resourceTradeAgreements: [],
  ),
  units: const [],
  cities: const [],
  artifacts: const [],
  fieldImprovements: const [],
  roads: const [],
);

EngineGameSessionContext _changeContext(
  EngineGameSessionContext original,
  String field,
) {
  final stamp = original.player.stamp;
  final actor = field == 'actor' || field == 'actor-return'
      ? 'another-player'
      : original.player.actorPlayerId;
  final player = PlayerMapView.preview(
    actorPlayerId: actor,
    stamp: SessionStampView(
      revision: field == 'revision' ? stamp.revision + 1 : stamp.revision,
      stateDigest: field == 'stateDigest' ? 'd' * 64 : stamp.stateDigest,
      mapHash: field == 'mapHash' ? 'd' * 64 : stamp.mapHash,
      rulesetHash: field == 'rulesetHash' ? 'd' * 64 : stamp.rulesetHash,
    ),
    turn: 1,
    pendingAction: null,
    units: field == 'unit' ? [] : original.player.units,
  );
  return (
    session: field == 'session' ? _NoopEngineSession() : original.session,
    generation: field == 'generation' || field == 'actor-return'
        ? 2
        : original.generation,
    actorPlayerId: actor,
    player: player,
    map: original.map,
    cache: original.cache,
  );
}

PlayerMapView _acceptedPlayer({String field = ''}) => PlayerMapView.preview(
  actorPlayerId: field == 'actor' ? 'another-player' : 'preview-player',
  stamp: SessionStampView(
    revision: field == 'revision' ? 2 : 1,
    stateDigest: field == 'stateDigest' ? 'e' * 64 : 'd' * 64,
    mapHash: field == 'mapHash' ? 'e' * 64 : 'a' * 64,
    rulesetHash: field == 'rulesetHash' ? 'e' * 64 : 'c' * 64,
  ),
  turn: 1,
  pendingAction: null,
  units: [testVisibleUnit()],
);

AonwClientResponse _optionsResponse() => _response({
  'type': 'query',
  'result': {
    'type': 'unitLogisticsOptions',
    'stamp': _stampJson(),
    'unitId': 'preview-commander',
    'autoExplore': null,
    'movementUnitsPerPoint': 2,
    'merchantRouteAvailability': 'notMerchant',
    'merchantTravelAvailability': 'notMerchant',
    'merchantRouteDestinations': <Object?>[],
    'merchantTravelDestinations': <Object?>[],
    'detachments': [
      {
        'troopKind': 'warrior',
        'destination': {'col': 0, 'row': 1},
      },
    ],
  },
});

AonwClientResponse _commandResponse() => _response({
  'type': 'command',
  'result': {
    'stamp': _stampJson(revision: 1, stateDigest: 'd' * 64),
    'outcome': {'status': 'accepted'},
    'events': <Object?>[],
    'evidence': {
      'type': 'logistics',
      'execution': {
        'type': 'troopDetached',
        'sourceUnitId': 'preview-commander',
        'detachedUnitId': 'detached-warrior',
        'troopKind': 'warrior',
        'destination': {'col': 0, 'row': 1},
      },
    },
    'viewPatch': _patchJson,
  },
});

Map<String, Object?> _stampJson({int revision = 0, String? stateDigest}) => {
  'revision': revision,
  'stateDigest': stateDigest ?? 'b' * 64,
  'mapHash': 'a' * 64,
  'rulesetHash': 'c' * 64,
};

AonwClientResponse _response(Map<String, Object?> body) =>
    AonwClientResponse.parse(
      jsonEncode({
        'apiVersion': aonwClientApiVersion,
        'outcome': {'status': 'success', 'response': body},
      }),
    );

const _patchJson = {
  'fromRevision': 0,
  'toRevision': 1,
  'turn': 1,
  'turnMode': 'sequential',
  'fog': null,
  'economy': null,
  'research': null,
  'victory': null,
  'turnLifecycle': null,
  'outcome': null,
  'upsertedUnits': <Object?>[],
  'removedUnitIds': <Object?>[],
  'upsertedCities': <Object?>[],
  'removedCityIds': <Object?>[],
  'upsertedArtifacts': <Object?>[],
  'removedArtifactIds': <Object?>[],
  'upsertedFieldImprovements': <Object?>[],
  'removedFieldImprovementCoordinates': <Object?>[],
  'upsertedRoads': <Object?>[],
  'removedRoadCoordinates': <Object?>[],
  'pendingAction': null,
  'cityFoundingDraft': null,
  'diplomacy': null,
};
