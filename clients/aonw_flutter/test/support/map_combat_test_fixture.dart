part of 'map_test_fixture.dart';

CombatPreviewView testCombatPreviewView({
  String attackerUnitId = 'preview-commander',
  MapHexCoordinate defender = const (col: 1, row: 0),
  String defenderId = 'defender',
}) => CombatPreviewView(
  stamp: testSessionStamp(),
  attackerUnitId: attackerUnitId,
  defenderCoordinate: defender,
  target: CombatTargetView(kind: CombatTargetKindView.unit, id: defenderId),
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

CombatExecutionView testCombatExecutionView({int revision = 1}) =>
    CombatExecutionView(
      defenderRetaliated: true,
      revision: revision,
      preview: testCombatPreviewView(),
      outcome: const CombatOutcomeView(
        attackerHitPoints: 9,
        defenderHitPoints: 0,
        attackerKilled: false,
        defenderKilled: true,
        defenderRetreat: null,
        outgoingDamage: 4,
        retaliationDamage: 1,
      ),
      events: const [
        CombatEventKindView.unitAttacked,
        CombatEventKindView.combatResolved,
        CombatEventKindView.unitKilled,
      ],
    );

mixin FakeCombatSessionFixture implements CombatSessionPort {
  CombatPreviewView? get combatPreviewResult;
  CombatCommandResultView? get combatResult;
  CombatSessionException? get combatFailure;

  var combatPreviewCalls = 0;
  var combatAttackCalls = 0;
  MapHexCoordinate? lastCombatDefender;
  CombatAttackView? lastCombatAttack;

  @override
  Future<CombatPreviewView> combatPreview({
    required int expectedRevision,
    required String attackerUnitId,
    required MapHexCoordinate defender,
  }) async {
    combatPreviewCalls += 1;
    lastCombatDefender = defender;
    final error = combatFailure;
    if (error != null) throw error;
    return combatPreviewResult ??
        (throw StateError('No combat preview fixture.'));
  }

  @override
  Future<CombatCommandResultView> attack({
    required int expectedRevision,
    required CombatAttackView attack,
  }) async {
    combatAttackCalls += 1;
    lastCombatAttack = attack;
    final error = combatFailure;
    if (error != null) throw error;
    return combatResult ?? (throw StateError('No combat result fixture.'));
  }
}
