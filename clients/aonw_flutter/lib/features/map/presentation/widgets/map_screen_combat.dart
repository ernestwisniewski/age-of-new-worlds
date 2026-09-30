part of 'map_screen.dart';

extension _MapScreenCombat on _MapScreenState {
  void _focusAttackPreview() {
    final ready = widget.controller.state;
    if (ready is! GameSessionReady) {
      _attackPreviewFocusKey = null;
      return;
    }
    final combat = ready.interaction.combat;
    final preview = combat?.preview;
    if (ready.interaction.attackTargeting == null || preview == null) {
      _attackPreviewFocusKey = null;
      return;
    }
    if (!combatPreviewIsCurrent(preview, ready.recipient)) return;
    final stamp = preview.stamp;
    final key = (
      widget.controller,
      widget.controller.clientSessionIdentity?.instance,
      _flameGeneration,
      ready.recipient.actorPlayerId,
      stamp.revision,
      stamp.stateDigest,
      stamp.mapHash,
      stamp.rulesetHash,
      preview.attackerUnitId,
      preview.defenderCoordinate,
      preview.target.kind,
      preview.target.id,
      combat!.correlationId,
    );
    if (_attackPreviewFocusKey == key) return;
    _attackPreviewFocusKey = key;
    if (!_turnPresentationAvailable || !widget.controller.canConfirmCombat) {
      return;
    }
    _flameGame.mapCamera.centerOnHex(
      ready.recipient.controlledUnitById(preview.attackerUnitId)!.coordinate,
    );
  }
}
