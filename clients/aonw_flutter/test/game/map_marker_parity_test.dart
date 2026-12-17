import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:aonw_flutter/design_system/assets/texture_packer_sprite_frame_repository.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/camera/map_viewport_projection.dart';
import 'package:aonw_flutter/features/map/presentation/map_target_feedback.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_selection_layer.dart';
import 'package:aonw_flutter/game/map/map_sprite_catalog.dart';
import 'package:aonw_flutter/game/map/map_target_feedback_painter.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

// Original aonw c6473641, Flutter 3.44.2, macOS ARM64. Each rawRgba
// frame is 160 x 96, centered at (80, 48) on an empty canvas. The reference
// draws HexOutlinePainter or HoverIntentMarker at (0, 0), reduced motion,
// with the original grid's Y scale, and blue as the founding player.
const _markers = <String, String>{
  'selection':
      '236847c794a07fe3902e46a85f2c926540f759a00705bf266757b1c563d0f9f3',
  'move': '79b1325b0b2e0ddf08a5e7c759a883d7dc0978c0661fd760c522b5c8a7028aaf',
  'blocked': '0e9953d4ca827576e729227e93ae615c3bd66665e0e1a8e8bcd64efd0fde0bc8',
  'attack': '5570f016cc0d843530ab2e147a43c8b29221e5c77ed0afe15e6ceee384bd1741',
  'founding':
      '3daef49081e9655fe08d54089d2f83781535a914a3839c10a78289c69420760b',
  'worker': '96f6d9ab221b7ffc3a1662bd4d59718a3dab59a9400603cd737407f08d45ffde',
  'trade': '9ba2831736d9f14ca8f3a258e54a2ae35043379c0dba249d03b22485bd436b76',
  'workedHex':
      '1f480f373c9e9604b3383950f60d99c65f117b326bda486290f0110cbb2b16a5',
  'inspect': '32058a791c0db1cb85836c50e9229dc331409e38198f1b133822367c1f53a870',
  'expansion':
      '18bfc78aa71312a39519c22987a1fcb7298d0e265ff806ec5e58f7119c265b2b',
};
const _coordinate = (col: 0, row: 0);
const _sy = MapViewportProjection.perspectiveY;
const _width = 160;
const _height = 96;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('preserves terrain and resource icons and atlas positions', () {
    const base = 'assets/runtime/sprites/icons_map/icons_map';
    expect(
      sha256.convert(File('$base.atlas').readAsBytesSync()).toString(),
      '199a267e90af7f1f52dc8c94de9ee426641232cf1d776e1cf935ad0df9d9e092',
    );
    expect(
      sha256.convert(File('${base}_0.webp').readAsBytesSync()).toString(),
      '2341a6e45c86d5264c35e30ed43742569ce62c0eb09eb4ddcb915f314908b6c8',
    );
    final manifest =
        jsonDecode(
              File(
                TexturePackerSpriteFrameRepository.manifestPath,
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    expect((manifest['atlases'] as Map)['icons_map'], '$base.atlas');
    final frames = manifest['frames'] as Map;
    expect(
      frames.keys.where(
        (id) =>
            id.toString().startsWith('map.terrain.') ||
            id.toString().startsWith('map.resource.'),
      ),
      hasLength(43),
    );
    for (final terrain in MapTerrain.values) {
      final name = switch (terrain) {
        MapTerrain.lake => 'coast',
        MapTerrain.wetlands => 'river',
        _ => terrain.name,
      };
      final id = MapSpriteCatalog.terrainFrame(terrain).value;
      expect(frames[id], _iconRegion('terrain_$name'), reason: id);
    }
    for (final resource in MapResource.values) {
      // These region names, including the spelling of tobacco, are authored.
      final name = switch (resource) {
        MapResource.banana => 'bananas',
        MapResource.horses => 'horse',
        MapResource.iron => 'ironore',
        MapResource.tobacco => 'tobbacco',
        _ => resource.name,
      };
      final id = MapSpriteCatalog.resourceFrame(resource).value;
      expect(frames[id], _iconRegion(name), reason: id);
    }
  });

  test('a passive selection has a continuous rim and an open center', () async {
    final image = await _render('selection');
    expect(_alpha(image, 80, 48), 0);
    for (var x = 56; x <= 104; x++) {
      expect(_alpha(image, x, 16), greaterThan(230));
    }
  });

  test(
    'movement dot and rejected movement cross have distinct footprints',
    () async {
      final move = await _render('move');
      final blocked = await _render('blocked');
      expect(_alpha(move, 80, 48), 255);
      expect(_alpha(move, 80, 19), greaterThan(90));
      expect(_alpha(blocked, 80, 19), 0);
      expect(_alpha(blocked, 80, 48), greaterThan(160));
      expect(_alpha(blocked, 90, 48), 0);
    },
  );

  test('legal attacks are hatched inside the full top face', () async {
    final attack = await _render('hatch');
    expect(_alpha(attack, 80, 48), greaterThan(90));
    final alpha = {for (var x = 55; x <= 105; x++) _alpha(attack, x, 48)};
    expect(alpha, contains(90));
    expect(alpha.length, greaterThan(2));
    expect(_alpha(attack, 23, 48), greaterThanOrEqualTo(90));
    expect(_alpha(attack, 20, 20), 0);
  });

  test(
    'each marker matches its archived raster on Apple Silicon',
    () async {
      for (final entry in _markers.entries) {
        final rgba = await _render(entry.key);
        expect(sha256.convert(rgba).toString(), entry.value, reason: entry.key);
      }
    },
    skip: Abi.current() != Abi.macosArm64,
  );
}

Map<String, Object> _iconRegion(String name) => {
  'atlas': 'icons_map',
  'region': 'map.icon.$name',
  'index': -1,
};

int _alpha(Uint8List bytes, int x, int y) => bytes[4 * (y * _width + x) + 3];

Future<Uint8List> _render(String name) async {
  final scene = testMapScene();
  final cache = MapStaticRenderCache.build(scene.map);
  final center = mapProjectedTopFaceCenter(cache, _coordinate);
  final rec = ui.PictureRecorder();
  final canvas = ui.Canvas(rec)
    ..translate(_width / 2, _height / 2)
    ..translate(-center.dx, -center.dy);
  if (name == 'selection') {
    final layer = MapSelectionLayerComponent();
    layer.applySelection(
      cache,
      MapInteractionState(selected: _coordinate),
      scene.player,
      map: scene.map,
    );
    layer.render(canvas);
  } else {
    canvas.scale(1, _sy);
    _paintMarker(canvas, cache, center, name);
  }
  final picture = rec.endRecording();
  final image = await picture.toImage(_width, _height);
  final bytes = await image.toByteData();
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List();
}

void _paintMarker(
  ui.Canvas canvas,
  MapStaticRenderCache cache,
  ui.Offset center,
  String name,
) {
  final corners = mapProjectedTopFaceCorners(
    cache,
    _coordinate,
    scale: name == 'hatch' ? 1 : .9,
  );
  final path = mapPathFromCorners([
    for (final point in corners) ui.Offset(point.dx, point.dy / _sy),
  ]);
  if (name == 'hatch') {
    paintAttackTarget(canvas, path);
    return;
  }
  final kind = name == 'blocked'
      ? MapTargetFeedbackKind.move
      : MapTargetFeedbackKind.values.byName(name);
  final status = switch (name) {
    'blocked' => MapTargetFeedbackStatus.blocked,
    'inspect' => MapTargetFeedbackStatus.informational,
    _ => MapTargetFeedbackStatus.available,
  };
  paintMapTargetFeedback(
    canvas,
    path,
    ui.Offset(center.dx, center.dy / _sy),
    MapTargetFeedbackView(coordinate: _coordinate, kind: kind, status: status),
    actorColor: const ui.Color(0xff4285f4),
  );
}
