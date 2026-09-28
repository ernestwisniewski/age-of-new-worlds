part of 'map_screen.dart';

extension _MapScreenHexSelectionPalette on _MapScreenState {
  void _openHexSelectionPalette(
    MapHexCoordinate? coordinate,
    AonwPoint screenPosition,
  ) {
    final state = widget.controller.state;
    final l10n = _localizations;
    if (coordinate == null || state is! GameSessionReady || l10n == null) {
      _flameGame.clearHexSelectionPalette();
      return;
    }
    final view = buildMapHexSelectionPaletteView(
      coordinate: coordinate,
      map: state.scene.map,
      player: state.scene.player,
      l10n: l10n,
    );
    if (view == null) {
      _flameGame.clearHexSelectionPalette();
      return;
    }
    _flameGame.openHexSelectionPalette(
      view,
      anchorScreenPosition: screenPosition,
    );
  }

  void _handleHexSelectionPaletteIntent(MapHexSelectionPaletteIntent intent) {
    if (!_hexSelectionPaletteInputAvailable) return;
    switch (intent) {
      case SelectUnitHexPaletteIntent(:final unitId):
        widget.controller.selectUnit(unitId);
      case SelectCityHexPaletteIntent(:final cityId):
        widget.controller.selectCity(cityId);
      case SelectTerrainHexPaletteIntent(:final coordinate):
        widget.controller.inspectHex(coordinate);
      case InspectFieldImprovementHexPaletteIntent(:final coordinate):
        widget.controller.inspectFieldImprovement(coordinate);
      case InspectArtifactHexPaletteIntent(
        :final coordinate,
        :final artifactId,
      ):
        widget.controller.inspectArtifact(coordinate, artifactId);
      case InspectObjectiveHexPaletteIntent(
        :final coordinate,
        :final objectiveId,
      ):
        widget.controller.inspectObjective(coordinate, objectiveId);
    }
  }

  bool get _hexSelectionPaletteInputAvailable {
    final state = widget.controller.state;
    return widget.interactionEnabled &&
        _routeVisible &&
        _lifecycleState == AppLifecycleState.resumed &&
        !widget.controller.networkConnection.blocksGameplay &&
        state is GameSessionReady &&
        !state.localHandoff.blocksGameplay;
  }
}
