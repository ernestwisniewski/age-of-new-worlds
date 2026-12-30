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

  void _toggleSupply(Object scope) {
    if (!mounted || _supplyScope != scope || !_canShowSupply) return;
    _updateSupply(
      () => _supplySelection = _supplySelection == scope ? null : scope,
    );
    _synchronizeFlameScene();
  }

  bool _canRequestReturn(GameSessionReady ready) =>
      ready.interaction.route == null &&
      _supplyRequest == null &&
      ready.interaction.reachable?.canStartTargeting(ready.recipient) == true;

  Widget _withSupplyControls(Widget child) {
    final scope = _supplyScope;
    final ready = widget.controller.state;
    if (scope == null || ready is! GameSessionReady || !_canShowSupply) {
      return MapSupplyControls(showing: false, onToggle: null, child: child);
    }
    final recovery = ready.interaction.supplyRecoveryFor(ready.recipient);
    return MapSupplyControls(
      recovery: recovery,
      onRecover: recovery != null && _canRequestReturn(ready)
          ? () => _previewReturn(ready)
          : null,
      showing: _supplySelection == scope,
      onToggle: () => _toggleSupply(scope),
      child: child,
    );
  }

  GameSessionReady? _readyForReturn(GameSessionReady expected) {
    if (!mounted || !_canShowSupply || _supplyRequest != null) return null;
    final ready = widget.controller.state;
    // Closing details only changes inspection state. A new selection must
    // never inherit the old sheet's action.
    if (ready is! GameSessionReady ||
        !identical(expected.recipient, ready.recipient) ||
        !identical(expected.interaction, ready.interaction)) {
      return null;
    }
    return ready;
  }

  Future<void> _previewReturn(GameSessionReady expected) async {
    final ready = _readyForReturn(expected);
    if (ready == null) return;
    final controller = widget.controller;
    final scope = _supplyScope;
    final request = Object();
    bool active() =>
        mounted &&
        scope == _supplyScope &&
        _turnReview == null &&
        _supplyRequest == request;
    _updateSupply(() => _supplyRequest = request);
    try {
      final result = await controller.previewSupplyRecovery(
        ready,
        active: active,
      );
      if (!active()) return;
      if (result == SupplyRecoveryResult.previewed) {
        _focusPlanPreview(returnRequested: true);
      } else if (result == SupplyRecoveryResult.failed && mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(context.aonwL10n.supplyRecoveryChanged)),
        );
      }
    } finally {
      if (mounted && _supplyRequest == request) {
        _updateSupply(() => _supplyRequest = null);
      }
    }
  }
}
