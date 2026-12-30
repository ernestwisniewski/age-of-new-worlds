part of 'aonw_flame_game.dart';

final class AonwWorld extends World implements FlameSceneSink {
  AonwWorld({
    MapCloudLayerComponent? cloudLayer,
    MapCityProductionLayerComponent? cityProductionLayer,
    MapUnitLayerComponent? unitLayer,
  }) : terrainLayer = MapTerrainLayerComponent(),
       referenceLayer = MapReferenceLayerComponent(),
       gridLayer = MapGridLayerComponent(),
       tileDetailsLayer = MapTileDetailsLayerComponent(),
       cityTerritoryLayer = MapCityTerritoryLayerComponent() {
    this.unitLayer = unitLayer ?? MapUnitLayerComponent();
    cityLayer = MapCityLayerComponent();
    artifactLayer = MapArtifactLayerComponent();
    objectiveLayer = MapObjectiveLayerComponent();
    workerInfrastructureLayer = MapWorkerInfrastructureLayerComponent();
    fogLayer = MapFogLayerComponent();
    routeLayer = MapRouteLayerComponent();
    threatOverlayLayer = MapThreatOverlayLayerComponent();
    selectionLayer = MapSelectionLayerComponent();
    cityFoundingPreviewLayer = MapCityFoundingPreviewLayerComponent();
    cityManagementOverlayLayer = MapCityManagementOverlayLayerComponent();
    actionPaletteLayer = MapActionPaletteLayerComponent();
    hexSelectionPaletteLayer = MapHexSelectionPaletteLayerComponent();
    effectHost = MapEffectHostComponent(units: this.unitLayer);
    this.cloudLayer = cloudLayer ?? MapCloudLayerComponent();
    this.cityProductionLayer =
        cityProductionLayer ?? MapCityProductionLayerComponent();
    eraTintLayer = MapEraTintLayerComponent();
    eventFeedbackLayer = MapEventFeedbackLayerComponent(
      unitPositionFor: (unitId) =>
          this.unitLayer.componentForUnit(unitId)?.visualCenter,
    );
    effectHost.onObservedEvent = eventFeedbackLayer.advanceCommand;
    addAll([
      terrainLayer,
      referenceLayer,
      gridLayer,
      cityTerritoryLayer,
      tileDetailsLayer,
      eraTintLayer,
      workerInfrastructureLayer,
      fogLayer,
      threatOverlayLayer,
      routeReviewLayer,
      supplyLayer,
      roadPlanLayer,
      routeLayer,
      routeReviewLayer.markers,
      supplyLayer.markers,
      TileMarkerStack([objectiveLayer, artifactLayer, cityLayer]),
      this.unitLayer,
      cityPlanningLayer,
      cityFoundingPreviewLayer,
      cityManagementOverlayLayer,
      selectionLayer,
      actionPaletteLayer,
      hexSelectionPaletteLayer,
      eventFeedbackLayer,
      effectHost,
      this.cloudLayer,
      this.cityProductionLayer,
    ]);
  }

  final routeReviewLayer = MapRouteReviewLayerComponent();
  final roadPlanLayer = MapRoadPlanLayer();
  final supplyLayer = MapSupplyLayer();
  final cityPlanningLayer = MapCityPlanningLayerComponent();
  CityPlanningView? _cityPlanning;
  MapDisplayOptions _displayOptions = const MapDisplayOptions();

  final MapTerrainLayerComponent terrainLayer;
  final MapReferenceLayerComponent referenceLayer;
  final MapGridLayerComponent gridLayer;
  final MapCityTerritoryLayerComponent cityTerritoryLayer;
  final MapTileDetailsLayerComponent tileDetailsLayer;
  late final MapWorkerInfrastructureLayerComponent workerInfrastructureLayer;
  late final MapFogLayerComponent fogLayer;
  late final MapRouteLayerComponent routeLayer;
  late final MapThreatOverlayLayerComponent threatOverlayLayer;
  late final MapUnitLayerComponent unitLayer;
  late final MapCityLayerComponent cityLayer;
  late final MapArtifactLayerComponent artifactLayer;
  late final MapObjectiveLayerComponent objectiveLayer;
  late final MapSelectionLayerComponent selectionLayer;
  late final MapCityFoundingPreviewLayerComponent cityFoundingPreviewLayer;
  late final MapCityManagementOverlayLayerComponent cityManagementOverlayLayer;
  late final MapActionPaletteLayerComponent actionPaletteLayer;
  late final MapHexSelectionPaletteLayerComponent hexSelectionPaletteLayer;
  late final MapEffectHostComponent effectHost;
  late final MapCloudLayerComponent cloudLayer;
  late final MapEraTintLayerComponent eraTintLayer;
  late final MapEventFeedbackLayerComponent eventFeedbackLayer;
  late final MapCityProductionLayerComponent cityProductionLayer;
  MapRenderSnapshot? _scene;
  MapStaticRenderCache? _staticCache;
  MapHexCoordinate? _cursor;
  var _sceneWriteCount = 0;

  @visibleForTesting
  MapRenderSnapshot? get debugScene => _scene;

  @visibleForTesting
  int get debugSceneWriteCount => _sceneWriteCount;

  @visibleForTesting
  MapStaticRenderCache? get debugStaticRenderCache => _staticCache;

  MapStaticRenderCache? get _staticRenderCacheForGame => _staticCache;

  bool applyMapDisplayOptions(MapDisplayOptions options) {
    _displayOptions = options;
    final planningChanged = _synchronizePlanning();
    final gridChanged = gridLayer.setGridVisible(options.showGrid);
    final wallsChanged = terrainLayer.setWalls(options.showElevationWalls);
    final graphicWallsChanged = _syncGraphicWalls();
    final detailsChanged = tileDetailsLayer.setOptions(options);
    return planningChanged ||
        gridChanged ||
        wallsChanged ||
        graphicWallsChanged ||
        detailsChanged;
  }

  bool _syncGraphicWalls() => gridLayer.setGraphicWalls(
    _displayOptions.showElevationWalls &&
        (_scene?.effectiveViewMode.showsReference ?? false),
  );

  bool applyCityPlanning(CityPlanningView? planning) {
    _cityPlanning = planning;
    return _synchronizePlanning();
  }

  bool _synchronizePlanning() {
    final cache = _staticCache;
    final scene = _scene;
    if (cache == null || scene == null) return false;
    return cityPlanningLayer.applyPlanning(
      cache,
      _cityPlanning,
      scene.player,
      showCitySites: _displayOptions.showCitySites,
      showCityGrowth: _displayOptions.showCityGrowth,
    );
  }

  MapStaticRenderCache _cacheFor(MapRenderSnapshot snapshot) {
    final identity = (
      mapId: snapshot.map.mapId,
      contentHash: snapshot.map.contentHash,
      cols: snapshot.map.cols,
      rows: snapshot.map.rows,
    );
    final cache = _staticCache?.identity == identity
        ? _staticCache!
        : MapStaticRenderCache.build(snapshot.map);
    _staticCache = cache;
    return cache;
  }

  @override
  void replaceScene(MapRenderSnapshot snapshot) {
    if (identical(_scene, snapshot)) return;
    _resetEffectsFor(snapshot);
    final patch = FlameScenePatch.between(_scene, snapshot);
    effectHost.preparePatch(patch);
    _scene = snapshot;
    _sceneWriteCount += 1;
    final cache = _cacheFor(snapshot);
    _synchronizePlanning();
    terrainLayer.applyCache(cache);
    terrainLayer.setViewMode(snapshot.effectiveViewMode);
    referenceLayer.applyReference(
      cache: cache,
      reference: snapshot.reference,
      visible: snapshot.effectiveViewMode.showsReference,
    );
    gridLayer.useTileSurface = snapshot.effectiveViewMode.showsTerrain;
    gridLayer.applyCache(cache);
    _syncGraphicWalls();
    cityTerritoryLayer.applySnapshot(snapshot, cache);
    tileDetailsLayer.applyMap(
      snapshot.map,
      cache,
      discoveredResources: snapshot.player.fog.discoveredResources,
      hiddenMapResources: snapshot.hiddenMapResources,
    );
    eraTintLayer.applySnapshot(snapshot, cache);
    workerInfrastructureLayer.applyPatch(patch, cache);
    fogLayer.applyFog(cache, snapshot.player.fog);
    cloudLayer.applyFog(
      cache,
      snapshot.player.fog,
      actorPlayerId: snapshot.player.actorPlayerId,
    );
    _syncRoute(cache, snapshot);
    objectiveLayer.applyMap(snapshot.map, cache, snapshot.player);
    cityLayer.applyPatch(patch, cache);
    artifactLayer.applyPatch(patch, cache);
    unitLayer.applyPatch(patch, cache);
    cityFoundingPreviewLayer.applyFounding(
      cache,
      snapshot.interaction.city,
      snapshot.player,
    );
    cityManagementOverlayLayer.applyManagement(
      cache,
      snapshot.interaction,
      snapshot.player,
    );
    if (snapshot.routeReview == null) {
      selectionLayer.applySelection(
        cache,
        snapshot.interaction,
        snapshot.player,
        map: snapshot.map,
      );
      selectionLayer.applyCursor(cache, _cursor);
      actionPaletteLayer.applyPalette(cache, snapshot.actionPalette);
    } else {
      selectionLayer.clearLayer();
      actionPaletteLayer.clearLayer();
    }
    hexSelectionPaletteLayer.clearLayer();
    eventFeedbackLayer.applySnapshot(
      snapshot,
      cache,
      deferCommandFeedback: patch.hasOrderedEffects,
    );
    cityProductionLayer.applySnapshot(snapshot, cache);
    effectHost.applyPatch(patch, cache);
  }

  void _syncRoute(MapStaticRenderCache cache, MapRenderSnapshot snapshot) {
    roadPlanLayer.applySnapshot(cache, snapshot);
    supplyLayer.applySnapshot(cache, snapshot);
    final review = snapshot.routeReview;
    if (review != null) {
      routeLayer.clearLayer();
      threatOverlayLayer.clearLayer();
      routeReviewLayer.applyReview(cache, review, snapshot.player);
      return;
    }
    routeReviewLayer.clearLayer();
    threatOverlayLayer.applyThreats(
      cache,
      snapshot.interaction,
      snapshot.player,
    );
    final route = snapshot.interaction.currentRouteFor(snapshot.player);
    if (snapshot.interaction.attackTargeting != null ||
        (snapshot.interaction.route != null && route == null)) {
      routeLayer.clearLayer();
    } else {
      routeLayer.applyRoute(
        cache,
        route,
        snapshot.player,
        selectedUnitId: snapshot.interaction.selectedUnitId,
      );
    }
  }

  void _resetEffectsFor(MapRenderSnapshot snapshot) {
    if (_scene?.player.actorPlayerId != snapshot.player.actorPlayerId ||
        _scene?.map.mapId != snapshot.map.mapId ||
        _scene?.map.contentHash != snapshot.map.contentHash ||
        _scene?.effectEpoch != snapshot.effectEpoch) {
      effectHost.clearEffects();
    }
    if (_scene?.effectEpoch != snapshot.effectEpoch) {
      eventFeedbackLayer.clearLayer();
      eraTintLayer.clearLayer();
      cityProductionLayer.clearLayer();
    }
  }

  @override
  void replaceCursor(MapHexCoordinate? coordinate) {
    if (_cursor == coordinate) return;
    _cursor = coordinate;
    final cache = _staticCache;
    if (cache != null && _scene?.routeReview == null) {
      selectionLayer.applyCursor(cache, coordinate);
    }
  }

  @override
  void clearScene() {
    if (_scene == null) return;
    _scene = null;
    _staticCache = null;
    _cityPlanning = null;
    cityPlanningLayer.clearLayer();
    _cursor = null;
    _sceneWriteCount += 1;
    terrainLayer.clearCache();
    referenceLayer.clearCache();
    gridLayer.clearCache();
    cityTerritoryLayer.clearLayer();
    tileDetailsLayer.clearLayer();
    eraTintLayer.clearLayer();
    eventFeedbackLayer.clearLayer();
    cityProductionLayer.clearLayer();
    workerInfrastructureLayer.clearLayer();
    fogLayer.clearLayer();
    cloudLayer.clearLayer();
    roadPlanLayer.clearLayer();
    supplyLayer.clearLayer();
    routeLayer.clearLayer();
    routeReviewLayer.clearLayer();
    threatOverlayLayer.clearLayer();
    objectiveLayer.clearLayer();
    cityLayer.clearLayer();
    artifactLayer.clearLayer();
    unitLayer.clearLayer();
    cityFoundingPreviewLayer.clearLayer();
    cityManagementOverlayLayer.clearLayer();
    selectionLayer.clearLayer();
    actionPaletteLayer.clearLayer();
    hexSelectionPaletteLayer.clearLayer();
    effectHost.clearEffects();
  }

  @override
  void onRemove() {
    clearScene();
    super.onRemove();
  }
}
