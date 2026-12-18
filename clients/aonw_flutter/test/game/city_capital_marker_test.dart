import 'dart:ui' as ui;

import 'package:aonw_flutter/features/cities/application/city_state.dart';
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
    'capital stars share archived name and health space during selection',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(_scene());
      await game.ready();
      final layer = game.world.cityLayer;
      final city = layer.debugComponentForCity('city')!;
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      for (final (index, (name, population, hp, selected, reduced)) in [
        ('Io', 7, 16, false, false),
        ('Io', 7, 8, true, false),
        ('Constantinople', 123, 4, true, true),
        ('Constantinople', 123, 0, false, false),
      ].indexed) {
        game.replaceScene(
          _scene(
            name: name,
            population: population,
            hp: hp,
            selected: selected,
          ),
        );
        layer.setReducedMotion(reduced);
        expect(layer.debugComponentForCity('city'), same(city));
        expect(city.debugSelected, selected);
        expect(city.debugPulse, selected && !reduced ? 0.5 : 0);
        canvas.save();
        canvas.translate(4 + 128.0 * (index % 2), 36 + 34.0 * (index ~/ 2));
        canvas.clipRect(
          const ui.Rect.fromLTWH(-4, -36, 128, 34),
          doAntiAlias: false,
        );
        city.render(canvas);
        canvas.restore();
      }
      final picture = recorder.endRecording();
      addTearDown(picture.dispose);
      final image = await picture.toImage(256, 68);
      addTearDown(image.dispose);
      await expectMapGolden(image, 'goldens/archived_city_capitals.png');
    },
  );

  testWithGame<AonwFlameGame>(
    'a changed capital redraws its label and updates only its painted hit area',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(_scene(capital: false));
      await game.ready();
      final layer = game.world.cityLayer;
      final city = layer.debugComponentForCity('city')!;
      ui.Offset anchor(double x, double y) => ui.Offset(
        city.position.x + x * city.scale.x,
        city.position.y + (y - city.size.y / 2) * city.scale.y,
      );

      for (final foreign in [false, true]) {
        for (final zoom in [1.0, .275]) {
          layer.setMarkerZoom(zoom);
          game.replaceScene(_scene(capital: false, foreign: foreign));
          _paint(layer);
          final oldLeft = [
            for (var x = -58.0; x <= 0; x++)
              if (layer.cityIdAtLabel(anchor(x, -23)) != null) x,
          ].first;
          final gained = anchor(oldLeft - 4, -23);
          expect(layer.cityIdAtLabel(gained), isNull);
          game.replaceScene(_scene(foreign: foreign));
          expect(layer.debugComponentForCity('city'), same(city));
          expect(city.debugPopulation, foreign ? isNull : 7);
          expect(layer.cityIdAtLabel(gained), isNull);
          _paint(layer);
          expect(layer.cityIdAtLabel(gained), 'city');
          expect(layer.cityIdAtLabel(anchor(oldLeft - 8, -23)), isNull);
          expect(layer.cityIdAtLabel(anchor(0, -8)), isNull);
          final star = anchor(oldLeft + 4, -23);
          _paint(
            layer,
            clip: ui.Rect.fromCenter(center: star, width: 4, height: 4),
          );
          expect(layer.cityIdAtLabel(star), 'city');
          expect(layer.cityIdAtLabel(gained), isNull);
          game.replaceScene(_scene(capital: false, foreign: foreign));
          _paint(layer);
          expect(layer.cityIdAtLabel(gained), isNull);
        }
      }
    },
  );
}

MapRenderSnapshot _scene({
  String name = 'Io',
  int population = 7,
  int hp = 16,
  bool capital = true,
  bool selected = false,
  bool foreign = false,
}) {
  final template = testCityView(id: 'city', population: population);
  final city = CityView(
    id: template.id,
    name: name,
    ownerPlayerId: foreign ? 'other' : template.ownerPlayerId,
    center: template.center,
    visibleControlledHexes: template.visibleControlledHexes,
    hitPoints: hp,
    baseHitPoints: 16,
    isCapital: capital,
    ownedDetails: foreign ? null : template.ownedDetails,
  );
  final scene = testMapScene(cities: [city], actorColorValue: 0xff0080ff);
  return MapRenderSnapshot(
    map: scene.map,
    reference: scene.reference,
    player: scene.player,
    interaction: selected
        ? const MapInteractionState(city: CityState(cityId: 'city'))
        : const MapInteractionState(),
  );
}

void _paint(MapCityLayerComponent layer, {ui.Rect? clip}) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (clip != null) canvas.clipRect(clip);
  layer.renderTree(canvas);
  recorder.endRecording().dispose();
}
