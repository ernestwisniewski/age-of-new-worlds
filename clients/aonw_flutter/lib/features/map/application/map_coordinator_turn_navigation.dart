part of 'map_coordinator.dart';

extension MapCoordinatorTurnNavigation on MapCoordinator {
  Future<void> navigateTurnActions({
    required int step,
    PendingTurnActionView? target,
    bool endWhenEmpty = false,
    void Function()? onEndTurn,
    AutomaticTurnPolicyBuilder? automatic,
    required bool Function() inputAvailable,
    bool Function()? focusAvailable,
    void Function(PendingTurnActionView)? onFocused,
  }) async {
    void focused(PendingTurnActionView action) {
      if (focusAvailable?.call() ?? inputAvailable()) onFocused?.call(action);
    }

    if (endWhenEmpty &&
        target == null &&
        automatic == null &&
        inputAvailable() &&
        await _focusPrimaryTurnDecision(focused)) {
      return;
    }
    await _turnNavigation.navigate(
      step: step,
      target: target,
      endWhenEmpty: endWhenEmpty,
      onEndTurn: onEndTurn,
      automatic: automatic,
      inputAvailable: inputAvailable,
      focusAvailable: focusAvailable,
      onFocused: onFocused,
    );
  }

  void reopenTurnResearch() {
    final current = _turnNavigationState();
    if (current == null ||
        current.recipient.pendingAction is! PendingResearchSelectionView ||
        current.interaction.researchFocused) {
      return;
    }
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(researchFocused: true),
      ),
    );
  }

  void closeTurnResearch() {
    final current = _state;
    if (current is! GameSessionReady || !current.interaction.researchFocused) {
      return;
    }
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(researchFocused: false),
      ),
    );
  }

  // Advice can be previewed while Empire owns the HUD. Turn navigation
  // itself must still wait for Empire to release its input scope.
  bool get canFollowEmpireAdvice {
    final current = _navigationState();
    return current != null && current.commandFrame == null;
  }

  GameSessionReady? _turnNavigationState() {
    final current = _navigationState();
    return current?.empireOverview == null ? current : null;
  }

  GameSessionReady? _navigationState() {
    final current = _availableSelectionState();
    if (_disposed ||
        readOnly ||
        current == null ||
        _turnNavigationBlocked(current)) {
      return null;
    }
    return current;
  }

  bool _turnNavigationBlocked(GameSessionReady current) =>
      current.turnAction.inFlight ||
      current.interaction.unitLogistics?.commandPending == true ||
      current.inspection != null ||
      current.activity != null ||
      current.recipient.turnView.ownSubmitted ||
      current.recipient.turnView.ownState != RecipientTurnStateView.active;

  Object? _turnNavigationScope() {
    final current = _state;
    if (_disposed || current is! GameSessionReady) return null;
    final stamp = current.recipient.stamp;
    return (
      _loadGeneration,
      _interactionGeneration,
      current.scene.map.mapId,
      current.scene.map.contentHash,
      current.recipient.actorPlayerId,
      stamp.revision,
      stamp.stateDigest,
      stamp.mapHash,
      stamp.rulesetHash,
    );
  }

  Future<bool> _focusTurnAction(PendingTurnActionView action) async {
    final initial = _turnNavigationState();
    if (initial == null) return false;
    final current = initial.withTurnAction(
      initial.turnAction.copyWith(clearFailure: true),
    );
    _setState(current);
    final load = _loadGeneration;
    final stamp = current.recipient.stamp;
    Future<void>? selection;
    switch (action) {
      case PendingUnitTurnActionView(:final unitId, :final coordinate):
        if (current.recipient.controlledUnitById(unitId)?.coordinate !=
            coordinate) {
          return false;
        }
        selection = _selectUnitById(unitId);
      case PendingCityProductionTurnActionView(
        :final cityId,
        :final coordinate,
      ):
        final city = current.recipient.cityById(cityId);
        if (city?.ownerPlayerId != current.recipient.actorPlayerId ||
            city?.center != coordinate) {
          return false;
        }
        _selectCityById(cityId);
      case PendingResearchTurnActionView():
        _focusTurnResearch(current);
    }
    final scope = _turnNavigationScope();
    final focused = await _waitForTurnFocus(
      load,
      stamp.revision,
      scope,
      selection,
    );
    if (focused && action is PendingCityProductionTurnActionView) {
      return _openTurnProduction(scope, action.cityId);
    }
    return focused;
  }

  Future<bool> _openTurnProduction(Object? scope, String cityId) async {
    // A synchronous state stream may complete the focus wait during publication.
    await Future<void>.delayed(Duration.zero);
    final current = _turnNavigationState();
    if (scope != _turnNavigationScope() ||
        current?.interaction.production?.cityId != cityId) {
      return false;
    }
    setProductionCatalogOpen(true);
    final ready = _state;
    return ready is GameSessionReady &&
        ready.interaction.production?.catalogOpen == true;
  }

  void _focusTurnResearch(GameSessionReady current) {
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          researchFocused: true,
          moveTargeting: false,
          clearRoute: true,
          clearCombat: true,
          clearCity: current.interaction.city?.founderUnitId != null,
          city: current.interaction.city?.copyWith(clearManagementMode: true),
          worker: current.interaction.worker?.copyWith(
            actionsOpen: false,
            clearPreview: true,
          ),
          production: current.interaction.production?.copyWith(
            catalogOpen: false,
            clearInspection: true,
          ),
        ),
      ),
    );
  }

  Future<bool> _waitForTurnFocus(
    int load,
    int revision,
    Object? scope,
    Future<void>? selection,
  ) async {
    if (selection != null) await selection;
    while (_isCurrent(load) && scope == _turnNavigationScope()) {
      final ready = _state;
      if (ready is! GameSessionReady ||
          ready.recipient.stamp.revision != revision) {
        return false;
      }
      if (!_interactionBusy(ready.interaction)) return true;
      await _changes.stream.first;
    }
    return false;
  }

  void _turnNavigationFailure(TurnSessionException error) {
    final current = _turnNavigationState();
    if (current == null) return;
    if (error.diagnosticCause case final cause?) {
      _diagnosticReporter(
        error.code,
        cause,
        error.diagnosticStackTrace ?? StackTrace.current,
      );
    }
    var ready = current;
    var code = error.code == 'invalid_session_protocol'
        ? TurnFailureViewCode.responseIncompatible
        : TurnFailureViewCode.requestFailed;
    if (error.resyncedPlayer case final player?) {
      if ((
            player.actorPlayerId,
            player.stamp.mapHash,
            player.stamp.rulesetHash,
          ) ==
          (
            current.recipient.actorPlayerId,
            current.recipient.stamp.mapHash,
            current.recipient.stamp.rulesetHash,
          )) {
        ready = current.withRecipient(player);
      } else {
        code = TurnFailureViewCode.responseIncompatible;
      }
    }
    _setState(
      ready.withTurnAction(
        ready.turnAction.copyWith(
          failure: TurnActionFailureView.transport(code),
        ),
      ),
    );
  }
}
