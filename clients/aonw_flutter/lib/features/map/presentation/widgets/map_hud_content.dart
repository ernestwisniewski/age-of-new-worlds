part of 'map_hud_panels.dart';

extension _MapHudContent on _MapHudPanelsState {
  Widget _objectives(_MapHudPanel? effectivePanel, bool locked) =>
      ObjectiveOverlay.forPlayer(
        player: widget.scene.player,
        objectives: widget.scene.map.objectives,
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

  Widget _diplomacy(_MapHudPanel? effectivePanel, bool locked) =>
      DiplomacyOverlay(
        showTrigger: widget.optionsBuilder == null,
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
        readOnly: widget.controller.readOnly,
        actorPlayerId: widget.scene.player.actorPlayerId,
        view: widget.scene.player.diplomacy,
        state: widget.diplomacy,
        open: effectivePanel == _MapHudPanel.diplomacy,
        onOpenChanged: locked ? null : _setGeneralDiplomacy,
        onAction: widget.controller.executeDiplomacyAction,
        initialTargetPlayerId: _diplomacyTargetId,
        initialTrade: _diplomacyTrade,
      );

  Widget _discoveries(Widget guide) => ResearchDiscoveryOverlay(
    guide: guide,
    player: widget.scene.player,
    session: widget.controller,
    options: widget.research.options,
    blocked:
        _panelsLocked || widget.controller.networkConnection.blocksGameplay,
  );
}
