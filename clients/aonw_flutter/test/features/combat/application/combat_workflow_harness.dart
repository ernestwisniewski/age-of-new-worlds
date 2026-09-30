part of 'combat_workflow_test.dart';

final class _Harness {
  _Harness() {
    session = _CombatSession(previewQueue: [previewReply]);
    workflow = CombatWorkflow(
      session: session,
      readScope: () => scope,
      diagnosticReporter: (code, _, _) => diagnostics.add(code),
    );
  }

  GameSessionState state = _ready();
  var scope = 1;
  var disposed = false;
  final previewReply = Completer<CombatPreviewView>();
  final publications = <GameSessionReady>[];
  final diagnostics = <String>[];
  late final _CombatSession session;
  late final CombatWorkflow workflow;
  void Function(GameSessionReady)? afterPublication;

  GameSessionReady get ready => state as GameSessionReady;

  void publish(GameSessionReady value) {
    state = value;
    publications.add(value);
    afterPublication?.call(value);
  }

  void startPreview({CombatTargetView? expectedTarget}) => workflow.preview(
    attackerUnitId: 'attacker',
    defender: (col: 1, row: 0),
    expectedTarget: expectedTarget,
    readState: () => state,
    publish: publish,
    isDisposed: () => disposed,
  );

  Future<void> acceptPreview() async {
    startPreview();
    previewReply.complete(_preview());
    await pumpEventQueue();
    expect(workflow.canAttack(state), isTrue);
  }

  void startAttack() {
    session.pendingAttack ??= Completer<CombatCommandResultView>();
    workflow.attack(
      readState: () => state,
      publish: publish,
      isDisposed: () => disposed,
    );
  }
}

PlayerMapView _replacePlayer(
  PlayerMapView seed, {
  String? actor,
  SessionStampView? stamp,
  bool loseControl = false,
  bool removeAttacker = false,
  bool removeTarget = false,
  String targetId = 'defender',
  MapHexCoordinate targetCoordinate = (col: 1, row: 0),
  MapHexCoordinate secondTargetCoordinate = (col: 2, row: 0),
  MapFogVisibilityView visibility = MapFogVisibilityView.visible,
  RecipientTurnView? turnView,
}) => PlayerMapView(
  actorPlayerId: actor ?? seed.actorPlayerId,
  stamp: stamp ?? seed.stamp,
  turnMode: seed.turnMode,
  participants: seed.participants,
  fog: MapFogView(
    enabled: true,
    discoveredHexes: visibility == MapFogVisibilityView.hidden
        ? const []
        : [targetCoordinate],
    visibleHexes: visibility == MapFogVisibilityView.visible
        ? [targetCoordinate]
        : const [],
  ),
  economy: seed.economy,
  research: seed.research,
  victory: seed.victory,
  turnView: turnView ?? seed.turnView,
  diplomacy: seed.diplomacy,
  units: [
    if (!removeAttacker)
      testVisibleUnit(
        id: 'attacker',
        ownerPlayerId: loseControl ? 'enemy' : 'preview-player',
      ),
    if (!removeTarget)
      testVisibleUnit(
        id: targetId,
        ownerPlayerId: 'enemy',
        coordinate: targetCoordinate,
      ),
    testVisibleUnit(
      id: 'defender-2',
      ownerPlayerId: 'enemy',
      coordinate: secondTargetCoordinate,
    ),
  ],
  cities: seed.cities,
);

SessionStampView _changedStamp(SessionStampView stamp, String field) =>
    SessionStampView(
      revision: field == 'revision' ? stamp.revision + 1 : stamp.revision,
      stateDigest: field == 'stateDigest' ? 'd' * 64 : stamp.stateDigest,
      mapHash: field == 'mapHash' ? 'd' * 64 : stamp.mapHash,
      rulesetHash: field == 'rulesetHash' ? 'd' * 64 : stamp.rulesetHash,
    );
