part of 'map_screen.dart';

extension _MapScreenTurnCommandIdentity on _MapScreenState {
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
            scene: scene,
            interaction: interaction,
            controller: controller,
          )
        : null;
    if (controller.readOnly ||
        (selection != null &&
            (interaction.city?.founderUnitId != null ||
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
