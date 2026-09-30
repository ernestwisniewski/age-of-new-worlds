part of 'combat_workflow_test.dart';

final class _CombatSession implements CombatSessionPort {
  _CombatSession({
    this.preview,
    List<Completer<CombatPreviewView>> previewQueue = const [],
  }) : previewQueue = [...previewQueue];

  final CombatPreviewView? preview;
  final List<Completer<CombatPreviewView>> previewQueue;
  Completer<CombatCommandResultView>? pendingAttack;
  var attackCalls = 0;
  var previewCalls = 0;
  final attackRequests = <({int revision, CombatAttackView attack})>[];

  @override
  Future<CombatPreviewView> combatPreview({
    required int expectedRevision,
    required String attackerUnitId,
    required ({int col, int row}) defender,
  }) {
    previewCalls += 1;
    return previewQueue.isEmpty
        ? Future.value(preview!)
        : previewQueue.removeAt(0).future;
  }

  @override
  Future<CombatCommandResultView> attack({
    required int expectedRevision,
    required CombatAttackView attack,
  }) {
    attackCalls += 1;
    attackRequests.add((revision: expectedRevision, attack: attack));
    return pendingAttack!.future;
  }
}

GameSessionReady _ready() {
  final scene = testMapScene(
    units: [
      testVisibleUnit(id: 'attacker', coordinate: (col: 0, row: 0)),
      testVisibleUnit(
        id: 'defender',
        ownerPlayerId: 'enemy',
        coordinate: (col: 1, row: 0),
      ),
      testVisibleUnit(
        id: 'defender-2',
        ownerPlayerId: 'enemy',
        coordinate: (col: 2, row: 0),
      ),
    ],
  );
  return GameSessionReady.initial(scene).withInteraction(
    const MapInteractionState(
      selected: (col: 0, row: 0),
      selectedUnitId: 'attacker',
      actionDeck: ActionDeckViewState(unitId: 'attacker'),
    ),
  );
}

PlayerMapView _player({required int revision}) => PlayerMapView.preview(
  actorPlayerId: 'preview-player',
  stamp: testSessionStamp(revision: revision),
  turn: 1,
  pendingAction: null,
  units: [testVisibleUnit(id: 'attacker')],
);

CombatPreviewView _preview({
  ({int col, int row}) defender = const (col: 1, row: 0),
  String targetId = 'defender',
  SessionStampView? stamp,
}) => CombatPreviewView(
  stamp: stamp ?? testSessionStamp(),
  attackerUnitId: 'attacker',
  defenderCoordinate: defender,
  target: CombatTargetView(kind: CombatTargetKindView.unit, id: targetId),
  distance: 1,
  attacker: CombatStatsView(
    attack: 7,
    defense: 4,
    hitPoints: 10,
    range: 1,
    mobility: 4,
    modifiers: const [],
  ),
  defender: CombatStatsView(
    attack: 3,
    defense: 5,
    hitPoints: 4,
    range: 1,
    mobility: 4,
    modifiers: const [],
  ),
  outgoingDamageMin: 2,
  outgoingDamageMax: 5,
  retaliationDamageMin: 1,
  retaliationDamageMax: 3,
);

CombatExecutionView _execution(CombatPreviewView preview) =>
    CombatExecutionView(
      defenderRetaliated: true,
      revision: 1,
      preview: preview,
      outcome: const CombatOutcomeView(
        attackerHitPoints: 9,
        defenderHitPoints: 0,
        attackerKilled: false,
        defenderKilled: true,
        defenderRetreat: null,
        outgoingDamage: 4,
        retaliationDamage: 1,
      ),
      events: const [CombatEventKindView.combatResolved],
    );
