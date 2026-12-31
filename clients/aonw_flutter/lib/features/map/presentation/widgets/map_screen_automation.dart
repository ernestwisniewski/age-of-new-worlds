part of 'map_screen.dart';

extension _MapScreenAutomation on _MapScreenState {
  void _observeAutomaticTurn() {
    final state = widget.controller.state;
    final session = (
      widget.controller,
      _turnSession,
      widget.controller.networkResync,
    );
    _automaticFlow.observe(state, session: session);
    if (state is GameSessionReady && !widget.controller.readOnly) {
      _bypassMonitor.observe(state.recipient, session: _turnSession);
      _checkStoppedReturn(state);
    }
    final signature = (
      session,
      widget.controller.networkConnection,
      _automaticStateKey(state),
    );
    if (_automaticObserved == signature) return;
    _automaticObserved = signature;
    _requestAutomaticTurn();
  }

  // A focus change invalidates in-flight navigation. Resume interrupted or
  // deferred work, but leave an unchanged, idle map alone.
  void _interruptAutomaticTurn() {
    _automaticGeneration += 1;
    if (_automaticDirty || _automaticOperation != null) {
      _requestAutomaticTurn();
    }
  }

  void _requestAutomaticTurn() {
    if (_automaticDisposed || !mounted || widget.controller.readOnly) return;
    _automaticDirty = true;
    if (_automaticQueued || _automaticOperation != null) return;
    _automaticQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _automaticQueued = false;
      if (_automaticDisposed || !mounted) return;
      unawaited(_runAutomaticTurn());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _runAutomaticTurn() async {
    if (!_automaticMapAvailable) return;
    _automaticDirty = false;
    final operation = Object();
    _automaticOperation = operation;
    final controller = widget.controller;
    final game = _flameGame;
    final generation = _automaticGeneration;
    bool available() =>
        generation == _automaticGeneration &&
        identical(controller, widget.controller) &&
        identical(game, _flameGame) &&
        _automaticMapAvailable;
    try {
      if (game.hasActiveUnitEffects) await game.waitForCommandEffects();
      if (!available() || await _reviewPlannedRoutes(available)) return;
      if (!available() || !_automationEnabled) return;
      await controller.navigateTurnActions(
        onEndTurn: _requestAutomaticEnd,
        step: 1,
        automatic: _automaticFlow.policyFor,
        inputAvailable: () =>
            available() && _automationEnabled && !game.hasActiveUnitEffects,
        onFocus: game.mapCamera.centerOnHex,
      );
    } finally {
      if (identical(_automaticOperation, operation)) {
        _automaticOperation = null;
        if (_automaticDirty) _requestAutomaticTurn();
      }
    }
  }

  bool get _automaticInteractionAvailable =>
      _turnReview == null &&
      !widget.controller.readOnly &&
      widget.interactionEnabled;

  // Route safety is independent of the two navigation preferences.
  bool get _automationEnabled =>
      _automaticSettingsReady &&
      _automaticFlow.enabled &&
      _automaticFlow.settings ==
          ClientSettingsScope.currentSettingsOf(context).automation;

  bool get _automaticUiAvailable =>
      !_automaticDisposed &&
      _automaticInteractionAvailable &&
      mounted &&
      _routeVisible &&
      _lifecycleState == AppLifecycleState.resumed &&
      !_gamepadNavigation.hasOpenPanel &&
      !_gamepadNavigation.capturesInput;

  bool get _automaticMapAvailable {
    if (!_automaticUiAvailable ||
        widget.controller.networkConnection.blocksGameplay) {
      return false;
    }
    final state = widget.controller.state;
    return state is GameSessionReady &&
        state.commandFrame == null &&
        state.inspection == null &&
        !state.turnAction.inFlight &&
        state.turnAction.failure == null &&
        !state.localAiTurn.blocksGameplay &&
        !state.localHandoff.blocksGameplay &&
        !state.localSave.inFlight;
  }
}

Object _automaticStateKey(GameSessionState state) => switch (state) {
  GameSessionReady() => (
    state.recipient,
    state.interaction,
    (
      state.turnAction.correlationId,
      state.turnAction.inFlight,
      state.turnAction.failure,
    ),
    state.inspection,
    state.commandFrame,
    state.research.commandPending,
    state.diplomacy.commandPending,
    state.localAiTurn,
    state.localHandoff,
    state.localSave.inFlight,
  ),
  _ => state,
};
