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
