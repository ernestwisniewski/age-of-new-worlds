import 'dart:ui' as ui;

import 'package:aonw_flutter/game/map/artifact_map_layer.dart';
import 'package:aonw_flutter/game/map/city_map_layer.dart';
import 'package:aonw_flutter/game/map/objective_map_layer.dart';
import 'package:aonw_flutter/game/map/tile_marker_stack.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWithGame<FlameGame>(
    'a monument on a lower row stays above a city at strategic zoom',
    FlameGame.new,
    (game) async {
      final painted = <String>[];
      final objectives = MapObjectiveLayerComponent()..isVisible = true;
      final artifacts = MapArtifactLayerComponent()..isVisible = true;
      final cities = MapCityLayerComponent()..isVisible = true;
      final stack = TileMarkerStack([objectives, artifacts, cities]);
      await game.add(stack);
      const warsaw = (col: 2, row: 2);
      final monument = _Marker('monument', painted);
      final capital = _Marker('city', painted);
      final relic = _Marker('artifact', painted);
      objectives
        ..placeOnTile(monument, (col: 3, row: 3))
        ..add(monument);
      cities
        ..placeOnTile(capital, warsaw)
        ..add(capital);
      await game.ready();
      _paint(stack);
      expect(painted, ['city', 'monument']);

      // A late disclosure must respect per-tile order, not creation time.
      artifacts
        ..placeOnTile(relic, warsaw)
        ..add(relic);
      await game.ready();
      painted.clear();
      _paint(stack);
      expect(painted, ['artifact', 'city', 'monument']);

      artifacts.placeOnTile(relic, (col: 3, row: 3));
      await game.ready();
      painted.clear();
      _paint(stack);
      expect(painted, ['city', 'monument', 'artifact']);

      objectives.isVisible = false;
      relic.removeFromParent();
      await game.ready();
      painted.clear();
      _paint(stack);
      expect(painted, ['city']);
    },
  );
}

void _paint(TileMarkerStack stack) {
  final recorder = ui.PictureRecorder();
  stack.renderTree(ui.Canvas(recorder));
  recorder.endRecording().dispose();
}

final class _Marker extends Component {
  _Marker(this.id, this.painted);
  final String id;
  final List<String> painted;

  @override
  void render(ui.Canvas canvas) => painted.add(id);
}
