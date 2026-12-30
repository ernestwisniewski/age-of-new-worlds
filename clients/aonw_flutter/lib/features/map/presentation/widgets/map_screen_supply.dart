part of 'map_screen.dart';

extension _MapScreenSupply on _MapScreenState {
  // Keep the layer through a move preview, but never transfer the preference
  // to a different unit, recipient, or loaded game.
  Object? get _supplyScope {
    final controller = widget.controller;
    final ready = controller.state;
    if (ready is! GameSessionReady ||
        ready.interaction.selectedUnitId == null ||
        ready.localHandoff.blocksGameplay ||
        ready.localAiTurn.blocksGameplay ||
        ready.recipient.turnView.outcome.isTerminal ||
        controller.networkConnection.blocksGameplay ||
        controller.readOnly ||
        !widget.interactionEnabled) {
      return null;
    }
    return (
      controller,
      controller.clientSessionIdentity?.instance,
      ready.recipient.stamp.mapHash,
      ready.recipient.actorPlayerId,
      ready.interaction.selectedUnitId,
    );
  }

  bool _syncSupplySelection() {
    if (_supplySelection != _supplyScope) _supplySelection = null;
    return _supplySelection != null && _canShowSupply;
  }

  bool get _canShowSupply {
    final ready = widget.controller.state;
    return ready is GameSessionReady &&
        _turnReview == null &&
        ready.interaction.production?.overlayOpen != true &&
        _supplyScope != null &&
        selectedSupplyMap(ready.interaction, ready.recipient) != null;
  }

  Widget _withSupplyControls(Widget child) {
    final scope = _supplyScope;
    final enabled = scope != null && _canShowSupply;
    return MapSupplyControls(
      showing: enabled && _supplySelection == scope,
      onToggle: enabled ? () => _toggleSupply(scope) : null,
      child: child,
    );
  }
}
