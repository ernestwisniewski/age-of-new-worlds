part of 'map_screen.dart';

extension _MapScreenKeyboard on _MapScreenState {
  void _invalidateKeyboardInput() => _keyboardInputGeneration += 1;

  void _handleKeyboardTurnShortcut(MapTurnShortcut shortcut) {
    final controller = widget.controller;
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
        onFocus: _flameGame.mapCamera.centerOnHex,
      ),
    );
  }

  Future<void> _handleHudPrimaryTurnAction() =>
      _navigateHudTurnActions(1, endWhenEmpty: true);

  void _handleHudTurnNavigation(int step) =>
      unawaited(_navigateHudTurnActions(step));

  Future<void> _navigateHudTurnActions(
    int step, {
    bool endWhenEmpty = false,
  }) async {
    final controller = widget.controller;
    final game = _flameGame;
    final generation = _automaticGeneration;
    bool available() =>
        mounted &&
        identical(controller, widget.controller) &&
        identical(game, _flameGame) &&
        generation == _automaticGeneration &&
        _hudTurnInputAvailable;
    if (!available()) return;
    await controller.navigateTurnActions(
      step: step,
      endWhenEmpty: endWhenEmpty,
      inputAvailable: available,
      onFocus: game.mapCamera.centerOnHex,
    );
  }

  bool get _hudTurnInputAvailable =>
      widget.interactionEnabled &&
      !widget.controller.readOnly &&
      _routeVisible &&
      _lifecycleState == AppLifecycleState.resumed &&
      !_sessionOverlayBlocksInput &&
      !_gamepadNavigation.hasOpenPanel &&
      !widget.controller.networkConnection.blocksGameplay &&
      !_flameGame.hasActiveUnitEffects;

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
