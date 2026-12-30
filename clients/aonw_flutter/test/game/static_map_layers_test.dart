import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/camera/map_viewport_projection.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/map_view_mode.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/fog_map_layer.dart';
import 'package:aonw_flutter/game/map/map_display_options.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:aonw_flutter/game/map/tile_marker_stack.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/map/presentation/widgets/starter_map_golden_support.dart';
import '../support/map_test_fixture.dart';

void main() {
  test('cache batches a 40 by 30 map without a component per hex', () {
    final map = testMapScene(cols: 40, rows: 30).map;
    final cache = MapStaticRenderCache.build(map);

    expect(cache.identity.cols, 40);
    expect(cache.identity.rows, 30);
    expect(cache.gridPath.computeMetrics(), hasLength(1200));
    expect(cache.tilePaths, hasLength(1200));
    // Boundary padding can add one region at each negative axis.
    final columns = (cache.size.width / 512).ceil() + 1;
    final rows = (cache.size.height / 512).ceil() + 1;
    expect(cache.terrainRegions.length, inInclusiveRange(1, columns * rows));
    expect(
      cache.size.height,
      closeTo(
        cache.geometry.bounds.height * MapViewportProjection.perspectiveY,
        1e-9,
      ),
    );
    expect(cache.clipPath.getBounds(), cache.gridPath.getBounds());
  });

  test('cache matches neighbor-aware elevation walls', () {
    final source = testMapScene(cols: 2, rows: 2).map;
    final cache = MapStaticRenderCache.build(
      _withHeight(source, coordinate: (col: 0, row: 0), height: 2),
    );

    expect(cache.elevationWallPaths.right.computeMetrics(), hasLength(1));
    expect(cache.elevationWallPaths.bottom.computeMetrics(), hasLength(1));
    expect(cache.elevationWallPaths.left.computeMetrics(), hasLength(1));
    expect(
      cache.elevationWallPaths.bottom.getBounds().height,
      closeTo(7 * MapViewportProjection.perspectiveY, 1e-5),
    );
  });

  test(
    'graphic height walls render over the image without enabling the grid',
    () async {
      final map = _withHeight(
        testMapScene(cols: 2, rows: 2).map,
        coordinate: (col: 0, row: 0),
        height: 2,
      );
      final layer = MapGridLayerComponent()
        ..applyCache(MapStaticRenderCache.build(map))
        ..setGraphicWalls(true);
      expect(layer.isVisible, isTrue);
      expect(layer.debugGridVisible, isFalse);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      layer.render(canvas);
      final picture = recorder.endRecording();
      addTearDown(picture.dispose);
      final image = await picture.toImage(160, 100);
      addTearDown(image.dispose);
      final rgba = (await image.toByteData())!;
      // The bottom cliff spans y=64.43 to 68.77 on the projected board.
      expect(rgba.getUint32(4 * (66 * 160 + 60)), 0x111820ff);
      expect(rgba.getUint32(4 * (70 * 160 + 60)), 0);
      expect(rgba.getUint32(4 * 60), 0);
      layer.setGridVisible(true);
      layer.setGraphicWalls(false);
      expect(layer.isVisible, isTrue);
      layer.setGridVisible(false);
      expect(layer.isVisible, isFalse);
      expect(layer.debugCacheUpdateCount, 1);
    },
  );

  testWidgets(
    'height walls and picking follow mode switches on the same board',
    (tester) async {
      final starter = await loadStarterMapGoldenFixture(tester);
      final scene = MapScene(
        map: starter.map,
        reference: starter.reference,
        player: testMapScene(
          cols: 7,
          rows: 7,
          contentHash: starter.map.contentHash,
        ).player,
      );
      final world = AonwWorld();
      world.applyMapDisplayOptions(
        const MapDisplayOptions(showElevationWalls: true),
      );
      for (final mode in [
        MapViewMode.graphic,
        MapViewMode.tile,
        MapViewMode.graphic,
      ]) {
        world.replaceScene(
          _snapshot(scene, interaction: MapInteractionState(viewMode: mode)),
        );
        expect(world.gridLayer.debugGridVisible, isFalse);
        expect(world.gridLayer.isVisible, mode.showsReference);
        expect(world.terrainLayer.isVisible, mode.showsTerrain);
      }
      world.applyMapDisplayOptions(const MapDisplayOptions());
      expect(world.gridLayer.isVisible, isFalse);
      expect(world.gridLayer.debugCacheUpdateCount, 1);
      _checkSurfacePicking(scene);
    },
  );

  test('terrain surface follows explicit graphic and tile modes', () {
    final layer = MapTerrainLayerComponent();
    final cache = MapStaticRenderCache.build(testMapScene().map);

    layer.applyCache(cache);
    expect(layer.debugViewMode, MapViewMode.graphic);
    expect(layer.isVisible, isFalse);

    expect(layer.setViewMode(MapViewMode.tile), isTrue);
    expect(layer.isVisible, isTrue);
    expect(layer.setViewMode(MapViewMode.tile), isFalse);

    layer.setViewMode(MapViewMode.graphic);
    expect(layer.isVisible, isFalse);
  });

  test('grid follows the explicit hex border option', () {
    final layer = MapGridLayerComponent();
    layer.applyCache(MapStaticRenderCache.build(testMapScene().map));

    expect(layer.debugGridVisible, isFalse);
    expect(layer.isVisible, isFalse);
    expect(layer.setGridVisible(true), isTrue);
    expect(layer.isVisible, isTrue);
    expect(layer.setGridVisible(true), isFalse);
    expect(layer.debugCacheUpdateCount, 1);
  });

  testWithGame<AonwFlameGame>(
    'keeps four batched static layers before ordered gameplay layers',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(cols: 7, rows: 7);
      game.sceneSink.replaceScene(_snapshot(scene));
      await game.ready();

      final layers = game.world.children.toList();
      expect(layers, [
        same(game.world.terrainLayer),
        same(game.world.referenceLayer),
        same(game.world.gridLayer),
        same(game.world.tileDetailsLayer),
        same(game.world.cityTerritoryLayer),
        same(game.world.eraTintLayer),
        same(game.world.workerInfrastructureLayer),
        same(game.world.fogLayer),
        same(game.world.threatOverlayLayer),
        same(game.world.routeReviewLayer),
        same(game.world.supplyLayer),
        same(game.world.roadPlanLayer),
        same(game.world.routeLayer),
        isA<TileMarkerStack>(),
        same(game.world.unitLayer),
        same(game.world.cityPlanningLayer),
        same(game.world.cityFoundingPreviewLayer),
        same(game.world.cityManagementOverlayLayer),
        same(game.world.cloudLayer),
        same(game.world.selectionLayer),
        same(game.world.eventFeedbackLayer),
        same(game.world.effectHost),
        same(game.world.cityProductionLayer),
        same(game.world.routeReviewLayer.markers),
        same(game.world.supplyLayer.markers),
        same(game.world.actionPaletteLayer),
        same(game.world.hexSelectionPaletteLayer),
      ]);
      final stack = layers.whereType<TileMarkerStack>().single;
      expect(stack.children, [
        same(game.world.objectiveLayer),
        same(game.world.artifactLayer),
        same(game.world.cityLayer),
      ]);
      expect(stack.children.map((layer) => layer.priority), [15, 17, 18]);
      expect(layers.map((component) => component.priority), [
        0,
        10,
        20,
        21,
        22,
        24,
        25,
        27,
        35,
        36,
        37,
        38,
        40,
        45,
        50,
        54,
        55,
        55,
        56,
        60,
        69,
        70,
        71,
        72,
        73,
        80,
        100,
      ]);
      for (final layer in layers) {
        if (layer == stack) continue;
        expect(layer.children, isEmpty);
      }
      for (final layer in stack.children) {
        expect(layer.children, isEmpty);
      }
      expect(game.world.terrainLayer.debugCacheUpdateCount, 1);
      expect(game.world.terrainLayer.debugViewMode, MapViewMode.tile);
      expect(game.world.referenceLayer.debugCacheUpdateCount, 1);
      expect(game.world.gridLayer.debugCacheUpdateCount, 1);
      expect(game.world.tileDetailsLayer.debugCacheUpdateCount, 1);
      expect(game.world.fogLayer.isVisible, isFalse);
    },
  );

  testWithGame<AonwFlameGame>(
    'reuses caches across visibility resize and idle updates',
    AonwFlameGame.new,
    (game) async {
      final scene = testMapScene(cols: 7, rows: 7);
      game.sceneSink.replaceScene(_snapshot(scene));
      await game.ready();
      final terrainIdentity = game.world.terrainLayer.debugIdentity;
      final referenceIdentity = game.world.referenceLayer.debugIdentity;
      final gridIdentity = game.world.gridLayer.debugIdentity;
      final detailsIdentity = game.world.tileDetailsLayer.debugIdentity;

      for (var frame = 0; frame < 120; frame++) {
        game.update(1 / 60);
      }
      game.onGameResize(Vector2(1200, 800));
      game.sceneSink.replaceScene(
        _snapshot(
          scene,
          interaction: const MapInteractionState(viewMode: MapViewMode.tile),
        ),
      );

      expect(game.world.terrainLayer.debugIdentity, same(terrainIdentity));
      expect(game.world.referenceLayer.debugIdentity, same(referenceIdentity));
      expect(game.world.gridLayer.debugIdentity, same(gridIdentity));
      expect(game.world.tileDetailsLayer.debugIdentity, same(detailsIdentity));
      expect(game.world.terrainLayer.debugCacheUpdateCount, 1);
      expect(game.world.referenceLayer.debugCacheUpdateCount, 1);
      expect(game.world.gridLayer.debugCacheUpdateCount, 1);
      expect(game.world.tileDetailsLayer.debugCacheUpdateCount, 1);
      expect(game.world.referenceLayer.debugVisibilityUpdateCount, 1);
      expect(game.world.referenceLayer.isVisible, isFalse);

      final replacement = testMapScene(cols: 7, rows: 7, contentHash: 'd' * 64);
      game.sceneSink.replaceScene(_snapshot(replacement));

      expect(game.world.terrainLayer.debugCacheUpdateCount, 2);
      expect(game.world.referenceLayer.debugCacheUpdateCount, 2);
      expect(game.world.gridLayer.debugCacheUpdateCount, 2);
    },
  );

  test('batches recipient fog and reuses unchanged visibility paths', () {
    final layer = MapFogLayerComponent();
    final cache = MapStaticRenderCache.build(
      testMapScene(cols: 3, rows: 2).map,
    );
    final fog = MapFogView(
      enabled: true,
      discoveredHexes: const [(col: 1, row: 0), (col: 2, row: 0)],
      visibleHexes: const [(col: 2, row: 0)],
    );
    layer.applyFog(cache, fog);

    expect(layer.isVisible, isTrue);
    expect(layer.debugHiddenHexCount, 4);
    expect(layer.debugDiscoveredHexCount, 1);
    expect(layer.debugHiddenPathMetricCount, 4);
    expect(layer.debugDiscoveredPathMetricCount, 1);
    expect(layer.debugPathBuildCount, 1);

    final equalFog = MapFogView(
      enabled: true,
      discoveredHexes: const [(col: 1, row: 0), (col: 2, row: 0)],
      visibleHexes: const [(col: 2, row: 0)],
    );
    layer.applyFog(cache, equalFog);
    expect(layer.debugPathBuildCount, 1);

    layer.applyFog(cache, MapFogView.disabled());
    expect(layer.isVisible, isFalse);
    expect(layer.debugHiddenPathMetricCount, 0);
    expect(layer.debugDiscoveredPathMetricCount, 0);
  });
}

MapRenderSnapshot _snapshot(
  MapScene scene, {
  MapInteractionState interaction = const MapInteractionState(),
}) => MapRenderSnapshot(
  map: scene.map,
  interaction: interaction,
  reference: scene.reference,
  player: scene.player,
);

MapView _withHeight(
  MapView source, {
  required MapHexCoordinate coordinate,
  required int height,
}) => MapView(
  mapId: source.mapId,
  contentHash: source.contentHash,
  gridLayout: source.gridLayout,
  cols: source.cols,
  rows: source.rows,
  defaultZoom: source.defaultZoom,
  tiles: [
    for (final tile in source.tiles)
      MapTileView(
        coordinate: tile.coordinate,
        displayTerrain: tile.displayTerrain,
        yieldTerrain: tile.yieldTerrain,
        movementTerrains: tile.movementTerrains,
        terrainTags: tile.terrainTags,
        resources: tile.resources,
        height: tile.coordinate == coordinate ? height : tile.height,
      ),
  ],
  objectives: source.objectives,
);

void _checkSurfacePicking(MapScene scene) {
  final game = AonwFlameGame();
  game.onGameResize(Vector2(640, 480));
  for (final mode in [
    MapViewMode.graphic,
    MapViewMode.tile,
    MapViewMode.graphic,
  ]) {
    game.replaceScene(
      _snapshot(scene, interaction: MapInteractionState(viewMode: mode)),
    );
    final camera = game.mapCamera;
    const hex = (col: 2, row: 2);
    final center = camera.screenForHex(hex)!;
    // The boundary moves from 32.22 to 24.78 below the reference center.
    expect(
      camera.hexAtScreen((x: center.x, y: center.y + 23 * camera.zoom)),
      hex,
    );
    expect(
      camera.hexAtScreen((x: center.x, y: center.y + 29 * camera.zoom)),
      mode.showsTerrain ? (col: 2, row: 3) : hex,
    );
    expect(game.world.gridLayer.useTileSurface, mode.showsTerrain);
  }
  game.onRemove();
}
