part of 'map_screen.dart';

extension _MapScreenScene on _MapScreenState {
  void _synchronizeFlameScene() {
    _validateTurnReview(widget.controller.state);
    _gamepadCursor.observe(widget.controller.state);
    _synchronizeGamepadAvailability();
    switch (widget.controller.state) {
      case GameSessionReady(
        :final scene,
        :final interaction,
        :final commandFrame,
        :final research,
      ):
        final preview = switch (_turnReview) {
          _RouteReview(:final preview) => preview,
          _ => null,
        };
        _flameGame.sceneSink.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            routeReview: preview,
            interaction: preview == null
                ? interaction
                : MapInteractionState(
                    viewMode: interaction.viewMode,
                    lastMovementExecution: interaction.lastMovementExecution,
                  ),
            reference: scene.reference,
            player: scene.player,
            hiddenMapResources: hiddenMapResourcesFor(
              scene.player,
              research.options,
            ),
            commandFrame: commandFrame,
            effectEpoch: _sceneEpoch,
            feedbackLabels: switch (_localizations) {
              final l10n? => buildMapFeedbackLabels(
                scene.player.recentFeedback,
                l10n,
              ),
              null => const MapFeedbackLabels.empty(),
            },
            actionPalette: preview == null
                ? _actionPalette(interaction, scene)
                : null,
          ),
        );
      case GameSessionLoading() || GameSessionFailure():
        _flameGame.sceneSink.clearScene();
    }
    _focusAttackPreview();
    _synchronizeCityPlanning();
    _observeAutomaticTurn();
  }

  MapActionPaletteView? _actionPalette(
    MapInteractionState interaction,
    MapScene scene,
  ) {
    final l10n = _localizations;
    if (l10n == null || widget.controller.readOnly) return null;
    return buildMapActionPaletteView(
      interaction: interaction,
      player: scene.player,
      l10n: l10n,
    );
  }

  void _synchronizeFlameCursor() {
    _flameGame.sceneSink.replaceCursor(widget.controller.cursor.value);
  }
}
