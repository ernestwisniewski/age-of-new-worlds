part of 'map_hud_panels.dart';

extension _MapHudContent on _MapHudPanelsState {
  Widget _researchPanel(
    BuildContext context,
    _MapHudPanel? effectivePanel,
    bool locked,
  ) => ResearchOverlay(
    returnButton: _panelReturn(_MapHudPanel.research),
    key: ObjectKey(widget.controller),
    readOnly: widget.controller.readOnly,
    state: widget.research,
    initialTechnology: _initialTechnology,
    trailingReserve:
        playerRailWidth(
          MediaQuery.sizeOf(context),
          online:
              widget.controller.networkConnection.phase !=
              NetworkGameConnectionPhase.inactive,
        ) +
        12,
    selectionRequired: _researchSelectionRequired,
    open: effectivePanel == _MapHudPanel.research,
    onOpenChanged: locked
        ? null
        : (open) => _setOpen(_MapHudPanel.research, open),
    onSelect: widget.controller.selectTechnology,
    onRetry: widget.controller.refreshResearch,
    turnCommand: widget.turnCommand,
  );

  Widget _objectives(_MapHudPanel? effectivePanel, bool locked) =>
      ObjectiveOverlay.forPlayer(
        player: widget.scene.player,
        objectives: widget.scene.map.objectives,
        mapTileCount: widget.scene.map.tiles.length,
        research: widget.research.options,
        open: effectivePanel == _MapHudPanel.objectives,
        onOpenChanged: locked
            ? null
            : (open) => _setOpen(_MapHudPanel.objectives, open),
      );

  Widget? _players(_MapHudPanel? panel, bool locked) {
    if (panel == _MapHudPanel.diplomacy ||
        ResourcePopup.values.any((kind) => kind.name == panel?.name)) {
      return null;
    }
    return PlayerOverlay(
      key: const ValueKey('map-players'),
      online:
          widget.controller.networkConnection.phase !=
          NetworkGameConnectionPhase.inactive,
      player: widget.scene.player,
      selectedId: panel == _MapHudPanel.players ? _selectedPlayerId : null,
      onSelect: locked ? null : _setPlayer,
      onClose: () => _setPlayer(null),
      onDiplomacy: locked ? null : _openPlayerDiplomacy,
    );
  }

  bool get _standaloneDiplomacy => widget.optionsBuilder == null;

  Widget _diplomacy(_MapHudPanel? effectivePanel, bool locked) =>
      DiplomacyOverlay(
        returnButton: _panelReturn(_MapHudPanel.diplomacy),
        showTrigger:
            _standaloneDiplomacy && !AonwHudFrame.hidesSideActions(context),
        inspectionScope: (
          widget.scene.player.actorPlayerId,
          widget.scene.player.stamp.revision,
          widget.scene.player.stamp.stateDigest,
          widget.scene.player.stamp.mapHash,
          widget.scene.player.stamp.rulesetHash,
        ),
        onInspectHistory: widget.controller.inspectDiplomacyHistory,
        onInspectTradeOffers: widget.controller.inspectResourceTradeOffers,
        playerNames: {
          for (final participant in widget.scene.player.participants)
            participant.id: participant.name,
        },
        readOnly:
            widget.controller.readOnly ||
            ((_diplomacyTruce || _initialPurchase != null) &&
                !widget.controller.canFollowEmpireAdvice),
        actorPlayerId: widget.scene.player.actorPlayerId,
        currentTurn: widget.scene.player.turn,
        view: widget.scene.player.diplomacy,
        state: widget.diplomacy,
        open: effectivePanel == _MapHudPanel.diplomacy,
        onOpenChanged: locked ? null : _setGeneralDiplomacy,
        onAction: widget.controller.executeDiplomacyAction,
        initialTargetPlayerId: _diplomacyTargetId,
        initialTrade: _diplomacyTrade,
        initialPurchase: _initialPurchase,
        initialTruce: _diplomacyTruce,
      );

  Widget _discoveries(_MapHudPanel? panel, bool locked) =>
      ResearchDiscoveryOverlay(
        guide: FirstTurnGuideOverlay(
          controller: widget.controller,
          // Quick options already contain diplomacy, leaving its slot free.
          hintSlot: _standaloneDiplomacy ? null : AonwHudSideAction.diplomacy,
          blocked:
              locked || panel != null || _workerActionsOpen || _productionOpen,
        ),
        player: widget.scene.player,
        session: widget.controller,
        options: widget.research.options,
        blocked:
            locked ||
            AonwHudHints.hasOpenModal(context) ||
            widget.controller.networkConnection.blocksGameplay,
      );
}
