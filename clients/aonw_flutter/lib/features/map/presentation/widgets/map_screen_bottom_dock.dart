part of 'map_screen.dart';

extension _MapScreenDock on _MapScreenState {
  // The route replaces the turn dock with a decision dock. Measure the new
  // panel before centering, and keep repeated activation on the counter.
  void _focusWithdrawal(MapHexCoordinate target, bool restoreFocus) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_turnPresentationAvailable ||
          _gamepadNavigation.hasOpenPanel) {
        return;
      }
      final ready = widget.controller.state;
      if (ready is! GameSessionReady ||
          ready.interaction.currentRouteFor(ready.recipient)?.target !=
              target) {
        return;
      }
      final hint = _withdrawalFocus.context;
      if (hint == null || !hint.mounted) return;
      _flameGame.focusRouteTarget(target, screenY: _withdrawalScreenY(hint));
      if (restoreFocus && _withdrawalFocus.canRequestFocus) {
        _withdrawalFocus.requestFocus();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  double? _withdrawalScreenY(BuildContext hint) {
    final selection = hint
        .findAncestorStateOfType<State<MapSelectionSection>>();
    final panel = selection?.context.findRenderObject();
    final center = _flameGame.mapCamera.viewportCenter;
    if (panel is! RenderBox || center == null) return null;
    final top = panel
        .localToGlobal(Offset.zero, ancestor: context.findRenderObject())
        .dy;
    // Keep a full tile above the dock, below the top resource strip.
    if (center.y + 48 <= top) return null;
    return (top + 64 + MediaQuery.paddingOf(context).top) / 2;
  }

  void _synchronizeTurnCommandIdentity() {
    final scope = (
      widget.controller,
      widget.controller.clientSessionIdentity?.instance,
    );
    if (scope == _turnCommandScope) return;
    _turnCommandScope = scope;
    _turnCommandActionKey = GlobalKey(debugLabel: 'AoNW turn command');
  }
}

extension _ReadyMapBottomDock on _ReadyMap {
  Widget _bottomDock({bool commandOnly = false}) {
    final selection =
        !commandOnly && interactionEnabled && interaction.selected != null
        ? MapSelectionOverlay(
            key: selectionDockKey,
            scene: scene,
            interaction: interaction,
            controller: controller,
            withdrawalFocus: withdrawalFocus,
            onFocusWithdrawal: onFocusWithdrawal,
          )
        : null;
    if (controller.readOnly ||
        (selection != null &&
            (interaction.city?.founderUnitId != null ||
                interaction.worker?.previewedRoad != null ||
                interaction.route != null))) {
      return MapBottomDock(selection: selection);
    }
    final ready = controller.state;
    final work = turnAction.pendingWork;
    return Builder(
      builder: (context) => TurnPresentationOverlays(
        turn: scene.player.turnView,
        turnMode: scene.player.turnMode,
        action: turnAction,
        localAiTurn: localAiTurn,
        onPrimaryAction: onPrimaryTurnAction,
        onNavigateTurn: onNavigateTurn,
        pendingWork: work.view,
        workLoading: work.loading,
        hasPrimaryManualDecision: controller.hasPrimaryManualDecision,
        primaryManualDecisionTooltip: _primaryManualDecisionTooltip(context),
        recipient: scene.player,
        currentActionIndex: ready is GameSessionReady
            ? pendingTurnActionIndex(work.view?.actions ?? const [], ready)
            : -1,
        onSelectTurnAction: onSelectTurnAction,
        commandActionKey: commandActionKey,
        selection: selection,
      ),
    );
  }

  String? _primaryManualDecisionTooltip(BuildContext context) {
    final mode = interaction.unitLogistics?.merchantSelection?.mode;
    if (mode == null) return null;
    return context.aonwL10n.merchantText(
      mode == MerchantSelectionMode.tradeRoute
          ? 'routeInstruction'
          : 'travelInstruction',
    );
  }
}
