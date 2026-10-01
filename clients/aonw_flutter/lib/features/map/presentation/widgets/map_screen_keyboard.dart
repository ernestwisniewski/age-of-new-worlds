part of 'map_screen.dart';

extension _MapScreenKeyboard on _MapScreenState {
  void _invalidateKeyboardInput() => _keyboardInputGeneration += 1;

  void _handleKeyboardTurnShortcut(MapTurnShortcut shortcut) {
    final controller = widget.controller;
    final game = _flameGame;
    final focusGeneration = _turnFocusGeneration;
    final generation = _flameGeneration;
    final inputGeneration = _keyboardInputGeneration;
    final ownerGeneration = _gamepadOwnerGeneration;
    bool available() =>
        mounted &&
        identical(controller, widget.controller) &&
        generation == _flameGeneration &&
        inputGeneration == _keyboardInputGeneration &&
        ownerGeneration == _gamepadOwnerGeneration &&
        _keyboardTurnInputAvailable;
    if (!available()) return;
    unawaited(
      controller.navigateTurnActions(
        step: shortcut == MapTurnShortcut.previous ? -1 : 1,
        endWhenEmpty: shortcut == MapTurnShortcut.primary,
        inputAvailable: available,
        focusAvailable: () =>
            _turnFocusAvailable(controller, game, focusGeneration),
        onFocus: game.mapCamera.centerOnHex,
      ),
    );
  }

  Future<void> _handleHudPrimaryTurnAction() =>
      _navigateHudTurnActions(1, endWhenEmpty: true);

  void _handleHudTurnNavigation(int step) =>
      unawaited(_navigateHudTurnActions(step));

  void _handleHudSelectTurnAction(PendingTurnActionView target) =>
      unawaited(_navigateHudTurnActions(1, target: target));

  Future<void> _navigateHudTurnActions(
    int step, {
    bool endWhenEmpty = false,
    PendingTurnActionView? target,
  }) async {
    final controller = widget.controller;
    final game = _flameGame;
    final generation = _automaticGeneration;
    final focusGeneration = _turnFocusGeneration;
    bool available() =>
        mounted &&
        identical(controller, widget.controller) &&
        identical(game, _flameGame) &&
        generation == _automaticGeneration &&
        _hudTurnInputAvailable &&
        (endWhenEmpty || !_merchantTurnChoiceOpen);
    if (!available()) return;
    await controller.navigateTurnActions(
      step: step,
      target: target,
      endWhenEmpty: endWhenEmpty,
      inputAvailable: available,
      focusAvailable: () =>
          _turnFocusAvailable(controller, game, focusGeneration),
      onFocus: game.mapCamera.centerOnHex,
    );
  }

  bool _turnFocusAvailable(
    MapPresentationController controller,
    AonwFlameGame game,
    int generation,
  ) =>
      mounted &&
      identical(controller, widget.controller) &&
      identical(game, _flameGame) &&
      generation == _turnFocusGeneration &&
      _turnPresentationAvailable &&
      (!_gamepadNavigation.hasOpenPanel || _compatibleTurnCatalog);

  bool get _hudTurnInputAvailable =>
      _turnPresentationAvailable &&
      (!_gamepadNavigation.hasOpenPanel || _turnCatalogAvailable);

  bool get _turnPresentationAvailable =>
      widget.interactionEnabled &&
      !widget.controller.readOnly &&
      _routeVisible &&
      _lifecycleState == AppLifecycleState.resumed &&
      !_sessionOverlayBlocksInput &&
      !widget.controller.networkConnection.blocksGameplay &&
      !_flameGame.hasActiveUnitEffects;

  bool get _turnCatalogAvailable {
    final state = widget.controller.state;
    return _compatibleTurnCatalog &&
        state is GameSessionReady &&
        (state.interaction.production?.catalogOpen == true ||
            state.interaction.researchFocused ||
            _merchantTurnChoiceOpen ||
            state.recipient.pendingAction is PendingResearchSelectionView);
  }

  bool get _merchantTurnChoiceOpen => switch (widget.controller.state) {
    GameSessionReady(:final interaction) =>
      interaction.unitLogistics?.merchantSelection != null,
    _ => false,
  };

  bool get _compatibleTurnCatalog {
    final state = widget.controller.state;
    if (!_gamepadNavigation.allowsTurnNavigation) return false;
    return state is GameSessionReady &&
        state.interaction.production?.inspection == null &&
        state.inspection == null &&
        state.empireOverview == null &&
        state.activity == null;
  }

  bool get _keyboardTurnInputAvailable =>
      !widget.controller.readOnly &&
      _keyboardMapInputAvailable &&
      !_flameGame.hasActiveUnitEffects;

  bool get _keyboardMapInputAvailable {
    final state = widget.controller.state;
    return widget.interactionEnabled &&
        _routeVisible &&
        _lifecycleState == AppLifecycleState.resumed &&
        _flameFocusNode.hasFocus &&
        state is GameSessionReady &&
        !_sessionOverlayBlocksInput &&
        !widget.controller.networkConnection.blocksGameplay &&
        !_gamepadNavigation.capturesInput &&
        !_gamepadNavigation.hasOpenPanel;
  }
}
