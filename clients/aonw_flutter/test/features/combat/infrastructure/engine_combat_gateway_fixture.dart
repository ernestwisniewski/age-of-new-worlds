part of 'engine_combat_gateway_test.dart';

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

AonwClientResponse _response() => AonwClientResponse.parse(
  jsonEncode({
    'apiVersion': aonwClientApiVersion,
    'outcome': {
      'status': 'success',
      'response': {
        'type': 'query',
        'result': {
          'type': 'combatPreview',
          'stamp': {
            'revision': 0,
            'stateDigest': 'b' * 64,
            'mapHash': 'a' * 64,
            'rulesetHash': 'c' * 64,
          },
          'preview': {
            'attackerUnitId': 'preview-commander',
            'target': {'type': 'unit', 'unitId': 'enemy'},
            'distance': 1,
            'attacker': _stats,
            'defender': _stats,
            'outgoingDamageMin': 1,
            'outgoingDamageMax': 2,
            'retaliationDamageMin': 1,
            'retaliationDamageMax': 2,
          },
        },
      },
    },
  }),
);

const _stats = {
  'attack': 3,
  'defense': 3,
  'hitPoints': 10,
  'range': 1,
  'mobility': 4,
  'modifiers': <Object?>[],
};
