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
        _flameGame.sceneSink.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            interaction: interaction,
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
            actionPalette: widget.controller.readOnly
                ? null
                : switch (_localizations) {
                    final l10n? => buildMapActionPaletteView(
                      interaction: interaction,
                      player: scene.player,
                      l10n: l10n,
                    ),
                    null => null,
                  },
          ),
        );
      case GameSessionLoading() || GameSessionFailure():
        _flameGame.sceneSink.clearScene();
    }
    _focusAttackPreview();
    _synchronizeCityPlanning();
    _observeAutomaticTurn();
  }

  void _synchronizeFlameCursor() {
    _flameGame.sceneSink.replaceCursor(widget.controller.cursor.value);
  }
}
