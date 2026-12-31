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
      bypass:
          ready.interaction.route == null &&
              ready.inspection == null &&
              _supplyRequest == null
          ? (
              find: (active, previous) =>
                  widget.controller.findSupplyBypasses(ready, active, previous),
              preview: (choice) => unawaited(_previewBypass(ready, choice)),
            )
          : null,
      onLocate: (hex, unitId) => _locateSupply(ready, hex, unitId),
      onRecover: recovery != null && _canRequestReturn(ready)
          ? () => _previewReturn(ready)
          : null,
      showing: _supplySelection == scope,
      onToggle: () => _toggleSupply(scope),
      child: child,
    );
  }

  // Moving the camera is not a map tap. Only an explicit unit row changes
  // selection, and only that action carries the layer to a different unit.
  void _locateSupply(
    GameSessionReady expected,
    MapHexCoordinate hex,
    String? unitId,
  ) {
    final ready = _readyForReturn(expected);
    if (ready == null ||
        ready.interaction.route != null ||
        _supplySelection != _supplyScope ||
        ready.inspection != null) {
      return;
    }
    final player = ready.recipient;
    final map = selectedSupplyMap(ready.interaction, player);
    if (map == null ||
        player.fog.visibilityAt(hex) == MapFogVisibilityView.hidden) {
      return;
    }
    if (unitId != null &&
        (!map.cutUnitIds.contains(unitId) ||
            !_selectCutUnit(ready, unitId, hex))) {
      return;
    }
    _flameGame.mapCamera.centerOnHex(hex);
  }

  bool _selectCutUnit(
    GameSessionReady ready,
    String unitId,
    MapHexCoordinate hex,
  ) {
    final player = ready.recipient;
    if (player.controlledUnitById(unitId)?.coordinate != hex ||
        player.fog.visibilityAt(hex) != MapFogVisibilityView.visible) {
      return false;
    }
    if (ready.interaction.selectedUnitId == unitId) return true;
    widget.controller.selectUnit(unitId, expectedCoordinate: hex);
    final next = widget.controller.state;
    if (next is! GameSessionReady ||
        !identical(next.recipient, player) ||
        next.interaction.selectedUnitId != unitId) {
      return false;
    }
    _updateSupply(() => _supplySelection = _supplyScope);
    _synchronizeFlameScene();
    return true;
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

  Future<void> _previewBypass(
    GameSessionReady expected,
    SupplyBypassChoice choice,
  ) async {
    final ready = _readyForReturn(expected);
    if (ready == null || _supplySelection != _supplyScope) return;
    final controller = widget.controller;
    final previewed = await controller.previewSupplyBypass(ready, choice);
    if (!mounted || previewed || widget.controller != controller) return;
    final current = controller.state;
    if (current is GameSessionReady &&
        identical(current.recipient, ready.recipient) &&
        _supplyScope != null &&
        current.interaction.selectedUnitId == choice.worker.id) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.aonwL10n.supplyBypassChanged)),
      );
    }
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
      if (result == SupplyRecoveryResult.failed && active() && mounted) {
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

typedef _StoppedReturn = ({
  Object session,
  PlayerMapView player,
  String unitId,
});

extension _MapScreenStoppedReturn on _MapScreenState {
  void _findNewReturn(GameSessionReady state, String unitId) {
    final unit = state.recipient.controlledUnitById(unitId);
    if (unit == null || unit.queuedTarget != null) return;
    _stoppedReturn = (
      session: _turnSession,
      player: state.recipient,
      unitId: unitId,
    );
    _flameGame.mapCamera.centerOnHex(unit.coordinate);
    widget.controller.selectUnit(unitId, expectedCoordinate: unit.coordinate);
    final ready = widget.controller.state;
    if (ready is! GameSessionReady ||
        ready.interaction.selectedUnitId != unitId) {
      _stoppedReturn = null;
    }
  }

  bool _currentReturnSelection(
    GameSessionReady state,
    _StoppedReturn request,
  ) =>
      identical(request.session, _turnSession) &&
      identical(request.player, state.recipient) &&
      state.interaction.selectedUnitId == request.unitId &&
      state.interaction.route == null &&
      state.inspection == null &&
      _canReview(state);

  // Selection loads reachability and owner-only action options separately.
  // Never reuse an earlier proposal or replace a new manual selection.
  void _checkStoppedReturn(GameSessionReady ready) {
    final pending = _stoppedReturn;
    if (pending == null) return;
    if (!_currentReturnSelection(ready, pending)) {
      _stoppedReturn = null;
      return;
    }
    final interaction = ready.interaction;
    final deck = interaction.actionDeck;
    if (interaction.movementPending || deck?.loading == true) return;
    if (deck?.options == null &&
        deck?.queryFailure == null &&
        interaction.movementError == null) {
      return;
    }
    _stoppedReturn = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_turnPresentationAvailable || _turnReview != null) {
        return;
      }
      final current = widget.controller.state;
      if (current is GameSessionReady &&
          _currentReturnSelection(current, pending) &&
          identical(current.interaction.actionDeck?.options, deck?.options)) {
        _offerNewReturn(current);
      }
    });
  }

  void _offerNewReturn(GameSessionReady ready) {
    if (ready.interaction.supplyRecoveryFor(ready.recipient) != null &&
        _canRequestReturn(ready)) {
      unawaited(_previewReturn(ready));
      return;
    }
    final l10n = context.aonwL10n;
    final text = ready.interaction.actionDeck?.options == null
        ? l10n.supplyRecoveryChanged
        : l10n.supplyRecoveryNone;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }
}
