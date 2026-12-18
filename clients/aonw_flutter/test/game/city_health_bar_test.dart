import 'dart:ui' as ui;

import 'package:aonw_flutter/features/cities/read_model/city_view.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/city_map_layer.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';
import 'map_image_golden.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWithGame<AonwFlameGame>(
    'city bars match the archive across damage levels and ownership changes',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(_snapshot(hp: null));
      await game.ready();
      final layer = game.world.cityLayer;
      final city = layer.debugComponentForCity('city')!;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      for (final (index, hp) in <int?>[null, 12, 10, 4, 0, 20].indexed) {
        final foreign = index == 3 || index == 4;
        game.replaceScene(
          _snapshot(hp: hp, base: index == 2 ? 20 : 16, foreign: foreign),
        );
        expect(layer.debugComponentForCity('city'), same(city));
        expect(city.debugPopulation, foreign ? isNull : 7);
        canvas.save();
        canvas.translate(120.0 * (index % 3), 12.0 + 8 * (index ~/ 3));
        canvas.clipRect(
          const ui.Rect.fromLTWH(0, -12, 120, 8),
          doAntiAlias: false,
        );
        city.render(canvas);
        canvas.restore();
      }
      final picture = recorder.endRecording();
      addTearDown(picture.dispose);
      final image = await picture.toImage(360, 16);
      addTearDown(image.dispose);
      // CityMarker at c6473641, cropped to exclude platform-specific text.
      // Full by default, then 75%, 50%, 25%, empty and capped at full.
      await expectMapGolden(image, 'goldens/archived_city_health.png');
    },
  );

  testWithGame<AonwFlameGame>(
    'the raised nameplate handles zoom, clipping and unknown base health',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(_snapshot(hp: 7, base: null));
      await game.ready();
      final layer = game.world.cityLayer;
      final city = layer.debugComponentForCity('city')!;
      ui.Offset anchor(double y) => ui.Offset(
        city.position.x,
        city.position.y + (y - city.size.y / 2) * city.scale.y,
      );

      for (final base in <int?>[null, 16, 0, 16, null]) {
        game.replaceScene(_snapshot(hp: 7, base: base));
        for (final zoom in [1.0, .275]) {
          layer.setMarkerZoom(zoom);
          _paint(layer);
          final elevated = base == 16;
          expect(layer.cityIdAtLabel(anchor(-23)), elevated ? 'city' : isNull);
          // The bar must never trigger a city label tap.
          expect(layer.cityIdAtLabel(anchor(-8)), elevated ? isNull : 'city');
          if (elevated) {
            // The very top of the label can be visible without any sprite.
            final edge = anchor(-30);
            final count = city.debugPaintCount;
            _paint(
              layer,
              clip: ui.Rect.fromCenter(center: edge, width: 6, height: 2),
            );
            expect(city.debugPaintCount, count + 1);
            expect(layer.cityIdAtLabel(edge), 'city');
            expect(layer.cityIdAtLabel(anchor(-23)), isNull);
          }
        }
      }
    },
  );
  testWithGame<AonwFlameGame>(
    'a nearer health bar blocks the label behind it only where painted',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(
        _snapshot(
          hp: 9,
          behind: testCityView(id: 'back', center: (col: 0, row: 1)),
        ),
      );
      await game.ready();
      final layer = game.world.cityLayer..setMarkerZoom(1);
      final front = layer.debugComponentForCity('city')!;
      final back = layer.debugComponentForCity('back')!;
      final label = ui.Offset(
        back.position.x,
        back.position.y - back.size.y / 2 - 13,
      );
      front.position.setValues(back.position.x, back.position.y - 5);
      _paint(layer);
      expect(layer.cityIdAtLabel(label), isNull);
      // A point in the gap between the bar and the sprite still reaches the label.
      expect(layer.cityIdAtLabel(label.translate(0, 4)), 'back');
    },
  );
}

MapRenderSnapshot _snapshot({
  required int? hp,
  int? base = 16,
  bool foreign = false,
  CityView? behind,
}) {
  final template = testCityView(id: 'city', name: 'Gdańsk', population: 7);
  final city = CityView(
    id: template.id,
    name: template.name,
    ownerPlayerId: foreign ? 'other' : template.ownerPlayerId,
    center: template.center,
    visibleControlledHexes: template.visibleControlledHexes,
    hitPoints: hp,
    baseHitPoints: base,
    ownedDetails: foreign ? null : template.ownedDetails,
  );
  final scene = testMapScene(
    cities: [?behind, city],
    actorColorValue: 0xff0080ff,
  );
  return MapRenderSnapshot(
    map: scene.map,
    reference: scene.reference,
    player: scene.player,
    interaction: const MapInteractionState(),
  );
}

void _paint(MapCityLayerComponent layer, {ui.Rect? clip}) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (clip != null) canvas.clipRect(clip);
  layer.renderTree(canvas);
  recorder.endRecording().dispose();
}
