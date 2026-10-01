part of 'map_selection_overlay.dart';

extension _MapSelectionAttackFocus on _MapSelectionOverlayState {
  void _startAttackFocusObservation() {
    _attackSelectionScope = _focusSelectionScope(widget);
    WidgetsBinding.instance.addObserver(this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_attackPointerHandler);
    HardwareKeyboard.instance.addHandler(_attackKeyHandler);
    FocusManager.instance.addListener(_attackFocusListener);
    controller.cursor.addListener(_attackCursorListener);
  }

  void _stopAttackFocusObservation() {
    WidgetsBinding.instance.removeObserver(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(
      _attackPointerHandler,
    );
    HardwareKeyboard.instance.removeHandler(_attackKeyHandler);
    FocusManager.instance.removeListener(_attackFocusListener);
    controller.cursor.removeListener(_attackCursorListener);
  }

  Object _focusSelectionScope(MapSelectionOverlay overlay) => (
    overlay.controller.clientSessionIdentity?.instance ?? overlay.controller,
    overlay.scene.map.mapId,
    overlay.scene.map.contentHash,
    overlay.scene.player.actorPlayerId,
    overlay.interaction.selectedUnitId,
    overlay.scene.player.stamp.revision,
    overlay.scene.player.stamp.stateDigest,
    overlay.scene.player.stamp.mapHash,
    overlay.scene.player.stamp.rulesetHash,
  );

  void _updateAttackFocusRestoration(
    MapSelectionOverlay oldWidget,
    Object identity,
  ) {
    final scope = _focusSelectionScope(widget);
    final restorationIdentity = (identity, scope);
    if (!identical(oldWidget.controller, controller)) {
      oldWidget.controller.cursor.removeListener(_attackCursorListener);
      controller.cursor.addListener(_attackCursorListener);
    }
    if (_attackFocusRequest?.selection != restorationIdentity ||
        interaction.attackTargeting != null) {
      _cancelAttackFocus();
    }
    if (oldWidget.interaction.attackTargeting != null &&
        interaction.attackTargeting == null &&
        interaction.selectedUnitId != null &&
        _attackSelectionScope == scope &&
        _attackFocusPresentationAvailable) {
      _attackFocusRequest = (
        selection: restorationIdentity,
        instance: Object(),
      );
    }
    _attackSelectionScope = scope;
    _scheduleAttackFocus();
  }

  void _scheduleAttackFocus() {
    final request = _attackFocusRequest;
    if (request == null || request == _attackFocusScheduled) {
      return;
    }
    _attackFocusScheduled = request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Let modal teardown and its normal map-focus fallback finish first.
      Future<void>.delayed(Duration.zero, () {
        if (_attackFocusScheduled != request) {
          return;
        }
        _attackFocusScheduled = null;
        if (!mounted || _attackFocusRequest != request) {
          return;
        }
        if (!_attackFocusWatching) {
          _attackFocusBaseline = FocusManager.instance.primaryFocus;
          _attackFocusWatching = true;
        }
        _restoreReadyAttackFocus();
      });
    });
  }

  void _restoreReadyAttackFocus() {
    if (!_attackFocusPresentationAvailable) {
      _cancelAttackFocus();
      return;
    }
    if (!controller.canStartAttackTargeting ||
        _attackActionFocus.context == null ||
        !_attackActionFocus.canRequestFocus) {
      return;
    }
    _cancelAttackFocus();
    _attackActionFocus.requestFocus();
  }

  bool get _attackFocusPresentationAvailable {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return ModalRoute.isCurrentOf(context) != false &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
  }

  void _cancelAttackFocus() {
    _attackFocusRequest = null;
    _attackFocusScheduled = null;
    _attackFocusWatching = false;
    _attackFocusBaseline = null;
  }

  void _attackFocusPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _cancelAttackFocus();
      _cancelMerchantFocus();
    }
  }

  bool _attackFocusKeyboard(KeyEvent event) {
    if (event is KeyDownEvent) {
      _cancelAttackFocus();
      _cancelMerchantFocus();
    }
    return false;
  }

  void _attackFocusChanged() {
    if (_attackFocusWatching &&
        FocusManager.instance.primaryFocus != _attackFocusBaseline) {
      _cancelAttackFocus();
    }
  }
}
