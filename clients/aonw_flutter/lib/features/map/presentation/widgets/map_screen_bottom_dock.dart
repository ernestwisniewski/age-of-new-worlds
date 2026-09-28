part of 'map_screen.dart';

extension _ReadyMapBottomDock on _ReadyMap {
  Widget _bottomDock() {
    final selection = interactionEnabled && interaction.selected != null
        ? MapSelectionOverlay(
            scene: scene,
            interaction: interaction,
            controller: controller,
          )
        : null;
    if (controller.readOnly) return MapBottomDock(selection: selection);
    return TurnPresentationOverlays(
      turn: scene.player.turnView,
      turnMode: scene.player.turnMode,
      action: turnAction,
      presentations: turnPresentations,
      localAiTurn: localAiTurn,
      onPrimaryAction: onPrimaryTurnAction,
      onNavigateTurn: onNavigateTurn,
      selection: selection,
    );
  }
}
