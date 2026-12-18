import 'dart:ui' as ui;

import 'package:aonw_flutter/features/artifacts/read_model/artifact_view.dart';
import 'package:aonw_flutter/features/cities/application/city_state.dart';
import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/city_map_layer.dart';
import 'package:aonw_flutter/game/map/map_marker_density.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  testWithGame<AonwFlameGame>(
    'the selected empire shares the rim and label pulse until ownership changes',
    AonwFlameGame.new,
    (game) async {
      final selected = testCityView(id: 'city');
      final sibling = testCityView(id: 'second', center: (col: 2, row: 1));
      final foreign = testCityView(
        id: 'foreign',
        center: (col: 0, row: 0),
        ownerPlayerId: 'other',
        owned: false,
      );
      final scene = testMapScene(cities: [selected, sibling, foreign]);
      game.replaceScene(_snapshot(scene));
      await game.ready();
      final layer = game.world.cityLayer;
      final first = layer.debugComponentForCity('city')!;
      final second = layer.debugComponentForCity('second')!;
      final other = layer.debugComponentForCity('foreign')!;
      final normal = await _render(second);
      game.replaceScene(_snapshot(scene, select: true));
      expect(layer.debugUpdatedCount, 0);
      expect(first.debugSelected, isTrue);
      expect(second.debugSelected, isTrue);
      expect(other.debugSelected, isFalse);
      expect(await _render(second), isNot(orderedEquals(normal)));
      const quarterPeriod = 1.15 / 4;
      first.update(quarterPeriod);
      second.update(quarterPeriod);
      expect(first.debugPulse, closeTo(1, 1e-8));
      expect(second.debugPulse, first.debugPulse);
      game.replaceScene(_snapshot(scene, select: true));
      expect(second.debugPulse, closeTo(1, 1e-8));
      game.setReducedMotion(true);
      expect(second.debugSelected, isTrue);
      expect(second.debugPulse, 0);
      game.setReducedMotion(false);
      expect(second.debugPulse, 0.5);

      final captured = testCityView(
        id: selected.id,
        ownerPlayerId: 'other',
        owned: false,
      );
      game.replaceScene(
        _snapshot(
          testMapScene(cities: [captured, sibling, foreign]),
          select: true,
        ),
      );
      expect(first.debugPopulation, isNull);
      expect(first.debugSelected, isTrue);
      expect(other.debugSelected, isTrue);
      expect(second.debugSelected, isFalse);
      expect(await _render(second), orderedEquals(normal));

      game.replaceScene(
        _snapshot(testMapScene(cities: [sibling, foreign]), select: true),
      );
      expect(second.debugSelected, isFalse);
      expect(other.debugSelected, isFalse);
    },
  );

  testWithGame<AonwFlameGame>(
    'updates the visible label and transaction-independent artifact and selection',
    AonwFlameGame.new,
    (game) async {
      final own = testCityView(id: 'city', name: 'Warszawa', population: 7);
      final original = testMapScene(cities: [own], actorColorValue: 0xff0080ff);
      game.replaceScene(_snapshot(original));
      await game.ready();
      final layer = game.world.cityLayer;
      final city = layer.debugComponentForCity('city')!;
      expect(city.debugPopulation, 7);
      expect(city.debugOwnerColor, const ui.Color(0xff0080ff));
      expect(city.debugSelected, isFalse);
      expect(city.debugStoredArtifact, isFalse);
      final label = await _render(city);
      expect(label.any((byte) => byte != 0), isTrue);
      final stored = testMapScene(
        cities: [own],
        actorColorValue: 0xff0080ff,
        artifacts: const [
          WorldArtifactView(
            id: 'relic',
            kind: WorldArtifactKindView.ancientImperialCrown,
            location: StoredArtifactLocationView('city'),
          ),
        ],
      );
      game.replaceScene(_snapshot(stored, select: true));
      expect(layer.debugComponentForCity('city'), same(city));
      expect(city.debugStoredArtifact, isTrue);
      expect(city.debugSelected, isTrue);
      expect(city.debugPulse, greaterThan(0));
      game.setReducedMotion(true);
      expect(city.debugPulse, 0);
      expect((await _render(city)), isNot(orderedEquals(label)));
      game.replaceScene(_snapshot(original));
      expect(city.debugSelected, isFalse);
      expect(city.debugStoredArtifact, isFalse);
      expect((await _render(city)), orderedEquals(label));
    },
  );

  testWithGame<AonwFlameGame>(
    'a renamed, larger city updates its tag and a new owner loses the population badge',
    AonwFlameGame.new,
    (game) async {
      MapRenderSnapshot cityScene(
        String name,
        int population, {
        bool owned = true,
      }) => _snapshot(
        testMapScene(
          cities: [
            testCityView(
              id: 'city',
              name: name,
              population: population,
              owned: owned,
              ownerPlayerId: owned ? 'preview-player' : 'another',
            ),
          ],
        ),
      );
      game.replaceScene(cityScene('A', 1));
      await game.ready();
      final city = game.world.cityLayer.debugComponentForCity('city')!;
      final first = await _render(city);
      game.replaceScene(
        cityScene('A very long city name on a strategic map', 11),
      );
      expect(city.debugPopulation, 11);
      final changed = await _render(city);
      expect(changed, isNot(orderedEquals(first)));
      game.replaceScene(cityScene('A', 1, owned: false));
      expect(city.debugPopulation, isNull);
      game.world.cityLayer.setMarkerZoom(0.275);
      expect(city.scale.x, 2);
      game.world.cityLayer.setMarkerZoom(1);
      expect(city.scale.x, 1);
    },
  );

  testWithGame<AonwFlameGame>(
    'label hits follow the painted width, rounded corners and marker zoom',
    AonwFlameGame.new,
    (game) async {
      MapRenderSnapshot scene(String name) => _snapshot(
        testMapScene(
          cities: [testCityView(id: 'city', name: name)],
        ),
      );
      game.replaceScene(scene('A'));
      await game.ready();
      final layer = game.world.cityLayer..setMarkerZoom(1);
      final city = layer.debugComponentForCity('city')!;
      final center = _labelCenter(city);
      expect(layer.cityIdAtLabel(center), isNull);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(center), 'city');
      expect(layer.cityIdAtLabel(center.translate(40, 0)), isNull);
      expect(layer.cityIdAtLabel(center.translate(0, 10)), isNull);

      game.replaceScene(scene('A very long city name on a strategic map'));
      layer.setMarkerZoom(1);
      expect(layer.cityIdAtLabel(center), isNull);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(center.translate(40, 0)), 'city');
      expect(layer.cityIdAtLabel(center.translate(59, 0)), isNull);
      expect(layer.cityIdAtLabel(center.translate(56, -8)), isNull);

      layer.setMarkerZoom(0.275);
      _paintLayer(layer);
      final scaled = _labelCenter(city);
      expect(layer.cityIdAtLabel(center), isNull);
      expect(layer.cityIdAtLabel(scaled.translate(80, 0)), 'city');
      expect(layer.cityIdAtLabel(scaled.translate(118, 0)), isNull);
    },
  );

  testWithGame<AonwFlameGame>(
    'clipped, hidden and removed city labels cannot be tapped',
    AonwFlameGame.new,
    (game) async {
      game.replaceScene(
        _snapshot(testMapScene(cities: [testCityView(id: 'city')])),
      );
      await game.ready();
      final layer = game.world.cityLayer;
      final center = _labelCenter(layer.debugComponentForCity('city')!);
      final left = center.translate(-10, 0);
      final right = center.translate(10, 0);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(right), 'city');
      _paintLayer(
        layer,
        clip: ui.Rect.fromLTWH(center.dx - 30, center.dy - 20, 30, 40),
      );
      expect(layer.cityIdAtLabel(left), 'city');
      expect(layer.cityIdAtLabel(right), isNull);
      _paintLayer(
        layer,
        clip: center.translate(500, 500) & const ui.Size.square(10),
      );
      expect(layer.cityIdAtLabel(left), isNull);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(left), 'city');
      layer.isVisible = false;
      expect(layer.cityIdAtLabel(left), isNull);
      layer.isVisible = true;
      game.replaceScene(_snapshot(testMapScene()));
      expect(layer.cityIdAtLabel(left), isNull);
    },
  );

  testWithGame<AonwFlameGame>(
    'overlapping cities paint by row then column even in reverse discovery order',
    AonwFlameGame.new,
    (game) async {
      final far = testCityView(id: 'far', center: (col: 2, row: 0));
      final back = testCityView(id: 'back', center: (col: 0, row: 1));
      final front = testCityView(id: 'front', center: (col: 1, row: 1));
      game.replaceScene(_snapshot(testMapScene(cities: [front, back, far])));
      await game.ready();
      final layer = game.world.cityLayer;
      final lower = layer.debugComponentForCity('back')!;
      final upper = layer.debugComponentForCity('front')!;
      final center = _labelCenter(lower);
      layer.debugComponentForCity('far')!.position.setFrom(lower.position);
      upper.position.setFrom(lower.position);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(center), 'front');
      upper.position.setValues(center.dx, center.dy);
      _paintLayer(layer);
      expect(layer.cityIdAtLabel(center), isNull);
      game.replaceScene(_snapshot(testMapScene(cities: [far, back])));
      expect(layer.cityIdAtLabel(center), 'back');
    },
  );

  test(
    'historical zoom density tucks badges towards the hex without hiding health',
    () {
      const full = MapMarkerDensity(1);
      const tactical = MapMarkerDensity(0.35);
      expect(full.statusTop(23, -22), -22);
      expect(full.statusWidth(64), closeTo(43.52, 1e-8));
      expect(tactical.statusWidth(64), 24);
      expect(tactical.statusTop(23, -22), 38);
      expect(tactical.spriteScale, closeTo(0.68, 1e-8));
      expect(const MapMarkerDensity(0.7).showState, isTrue);
      expect(
        const MapMarkerDensity(0.7, compactPortrait: true).showState,
        isFalse,
      );
      expect(const MapMarkerDensity(0.1).worldScale, 2.75);
    },
  );
}

MapRenderSnapshot _snapshot(MapScene scene, {bool select = false}) =>
    MapRenderSnapshot(
      map: scene.map,
      reference: scene.reference,
      player: scene.player,
      interaction: MapInteractionState(
        city: select ? const CityState(cityId: 'city') : null,
      ),
    );

ui.Offset _labelCenter(MapCityComponent city) => ui.Offset(
  city.position.x,
  city.position.y - (city.size.y / 2 + 13) * city.scale.y,
);

void _paintLayer(MapCityLayerComponent layer, {ui.Rect? clip}) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  if (clip != null) canvas.clipRect(clip);
  layer.renderTree(canvas);
  recorder.endRecording().dispose();
}

// Clip to the label alone, outside the terrain sprite.
Future<List<int>> _render(MapCityComponent city) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..translate(0, 27)
    ..clipRect(const ui.Rect.fromLTWH(0, -27, 120, 26));
  city.render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(120, 26);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}
