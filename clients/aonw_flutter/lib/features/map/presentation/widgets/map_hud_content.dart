part of 'map_hud_panels.dart';

extension _MapHudContent on _MapHudPanelsState {
  Widget _objectives(_MapHudPanel? effectivePanel, bool locked) =>
      ObjectiveOverlay(
        showOutcome: false,
        objectives: widget.scene.map.objectives,
        progress: widget.scene.player.victory.mapObjectives,
        guidance: widget.scene.player.victory.guidance,
        playerNames: {
          for (final player in widget.scene.player.participants)
            player.id: player.name,
        },
        outcome: widget.scene.player.turnView.outcome,
        open: effectivePanel == _MapHudPanel.objectives,
        onOpenChanged: locked
            ? null
            : (open) => _setOpen(_MapHudPanel.objectives, open),
      );

  Widget _diplomacy(_MapHudPanel? effectivePanel, bool locked) =>
      DiplomacyOverlay(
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

  Widget _discoveries() => ResearchDiscoveryOverlay(
    player: widget.scene.player,
    session: widget.controller,
    options: widget.research.options,
    blocked:
        _panelsLocked || widget.controller.networkConnection.blocksGameplay,
  );
}
