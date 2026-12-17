import 'dart:convert';
import 'dart:math' as math;

import 'package:aonw_engine_client/aonw_engine_client.dart';
import 'package:aonw_flutter/features/map/infrastructure/map_reference_bundle_loader.dart';
import 'package:aonw_flutter/features/map/infrastructure/map_view_mapper.dart';
import 'package:aonw_flutter/features/map/presentation/camera/map_camera_transform.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// From the archived map documents at c6473641, printed by
// tool/check_reference_maps.py. No dependency on a second checkout in CI.
const _terrainHashes = {
  'aonw2_starter':
      'db619f64af512eba3fb627986d178d84e3dcf2379b188c5923692749f8ea21d5',
  'dravonia':
      'd47fd8d797be9826ffccd8aeef07cd3e797385d099ffc3e79f3d88e28aef1758',
  'myranth': 'f50cc8fc92bfc01a936f250dc7f88482e265c72f543899aa6c1d211aba5d35f5',
  'terenos': 'a54ea6846a03e71c9443f8de2d9ce99afdb6bc7e7b7e20f958a5cc2696bb7863',
  'verdantia':
      '40bc070b52483c0a6594bd3952eee8dc9d73f124a16c55947bfbdf4c63901380',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final entry in _terrainHashes.entries) {
    test(
      '${entry.key} retains archived terrain, zoom and hex picking',
      () async {
        final folder = 'assets/maps/${entry.key}';
        final session = (await createAonwEngineSession())!;
        addTearDown(session.close);
        final result = await session.send(
          AonwClientRequest.inspectMap(
            mapDocument: await rootBundle.loadString('$folder/map.json'),
          ),
        );
        final map = const MapViewMapper().fromWire(
          result.require<AonwMapInspectedResponse>().map,
        );
        final reference = await MapReferenceBundleLoader(
          rootBundle,
        ).load(manifestAsset: '$folder/map_texture_manifest.json', map: map);
        expect(map.mapId, entry.key);
        expect(_terrainHash(map), entry.value);
        final cache = MapStaticRenderCache.build(map);
        expect(cache.size.width, closeTo(reference.worldWidth, 1e-6));
        expect(cache.size.height, closeTo(reference.worldHeight * 0.62, 1e-6));
        final camera = MapCameraTransform.initial(
          viewport: (width: 1280, height: 900),
          content: (width: cache.size.width, height: cache.size.height),
          authoredZoom: map.defaultZoom,
        );
        expect(camera.zoom, 1);
        for (final tile in map.tiles) {
          final hex = tile.coordinate;
          final center = cache.projection.hexCenter(hex);
          final y =
              (hex.row + 0.5 + (hex.col.isOdd ? 0.5 : 0)) * math.sqrt(3) * 60;
          expect(center.x, 60 + hex.col * 90);
          expect(center.y, closeTo(y * 0.62, 1e-6));
          final screen = camera.worldToScreen(center);
          expect(cache.projection.hexAt(camera.screenToWorld(screen)), hex);
          expect(
            reference.pages.any((page) {
              final d = page.destination;
              return center.x >= d.x &&
                  center.x <= d.x + d.width &&
                  y >= d.y &&
                  y <= d.y + d.height;
            }),
            isTrue,
            reason: 'Texture gap at $hex',
          );
        }
      },
    );
  }
}

String _terrainHash(MapView map) {
  final values = [
    for (var col = 0; col < map.cols; col++)
      for (var row = 0; row < map.rows; row++)
        _terrainFields(map.tileAt((col: col, row: row))!),
  ];
  return sha256.convert(utf8.encode(jsonEncode(values))).toString();
}

List<Object> _terrainFields(MapTileView tile) => [
  tile.coordinate.col,
  tile.coordinate.row,
  tile.displayTerrain.name,
  tile.yieldTerrain.name,
  tile.movementTerrains.map((terrain) => terrain.name).toList()..sort(),
];
