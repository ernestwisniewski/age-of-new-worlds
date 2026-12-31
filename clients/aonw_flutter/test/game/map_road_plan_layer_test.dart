import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/presentation/map_road_plan.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/map/map_road_plan_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:aonw_flutter/game/presentation/flame_scene_patch.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

const _path = [
  (col: 0, row: 0),
  (col: 1, row: 0),
  (col: 2, row: 0),
  (col: 3, row: 0),
];

void main() {
  test(
    'restores a selected road order and marks only missing segments',
    () async {
      final active = _snapshot();
      final cache = MapStaticRenderCache.build(active.map);
      final layer = MapRoadPlanLayer()..applySnapshot(cache, active);
      expect(layer.isVisible, isTrue);
      expect(layer.debugSiteCount, 3);

      final recorder = ui.PictureRecorder();
      layer.render(ui.Canvas(recorder));
      final picture = recorder.endRecording();
      final image = await picture.toImage(800, 360);
      final pixels = await image.toByteData();
      image.dispose();
      picture.dispose();
      expect(pixels!.buffer.asUint8List().any((byte) => byte > 0), isTrue);
    },
  );

  test('a bypass stops at its last new segment, even on the worker hex', () {
    final active = _snapshot(bypass: _path.last);
    final cache = MapStaticRenderCache.build(active.map);
    final layer = MapRoadPlanLayer();
    for (final path in [_path, _path.take(1).toList()]) {
      final order = _snapshot(path: path, bypass: path.last);
      final plan = selectedRoadPlan(order.interaction, order.player);
      expect(plan?.route, path);
      layer.applySnapshot(cache, order);
      expect(layer.isVisible, isTrue);
      expect(layer.debugSiteCount, path.length == 1 ? 1 : 3);
    }
    final patch = FlameScenePatch.between(_snapshot(), active);
    expect(patch.unitUpserts.single.id, 'w');
    expect(patch.movements, isEmpty);
  });

  test(
    'clears stale markings on selection, ownership, order or corridor changes',
    () {
      final active = _snapshot();
      final cache = MapStaticRenderCache.build(active.map);
      final layer = MapRoadPlanLayer();
      for (final next in [
        _snapshot(selected: false),
        _snapshot(owner: 'opponent'),
        _snapshot(ownedCity: false),
        _snapshot(path: const []),
        _snapshot(path: [_path.first, _path.last]),
        _snapshot(path: _path.sublist(1)),
      ]) {
        layer.applySnapshot(cache, active);
        expect(layer.isVisible, isTrue);
        layer.applySnapshot(cache, next);
        expect(layer.isVisible, isFalse);
        expect(layer.debugSiteCount, 0);
      }
    },
  );

  test(
    'a change inside the path refreshes the worker without faking a move',
    () {
      final before = _snapshot();
      final after = _snapshot(
        path: [_path.first, _path[1], (col: 2, row: 1), _path.last],
      );
      expect(FlameScenePatch.between(before, _snapshot()).unitUpserts, isEmpty);
      final patch = FlameScenePatch.between(before, after);
      expect(patch.unitUpserts.single.id, 'w');
      expect(patch.movements, isEmpty);
    },
  );
}

MapRenderSnapshot _snapshot({
  List<MapHexCoordinate> path = _path,
  MapHexCoordinate? bypass,
  String owner = 'preview-player',
  bool selected = true,
  bool ownedCity = true,
}) {
  final scene = testMapScene(
    cols: 5,
    units: [
      testVisibleUnit(
        id: 'w',
        kind: VisibleUnitKind.worker,
        ownerPlayerId: owner,
        workerJob: RoadConstructionJobView(
          target: _path.first,
          remainingTurns: 1,
          totalTurns: 2,
          destination: path.isEmpty ? null : 'port',
          path: path,
          bypass: bypass,
        ),
      ),
    ],
    cities: [
      testCityView(
        id: 'port',
        center: (col: 4, row: 0),
        owned: ownedCity,
        ownerPlayerId: ownedCity ? 'preview-player' : 'opponent',
      ),
    ],
    roads: const [
      RoadView(
        coordinate: (col: 2, row: 0),
        condition: TransportConditionView.operational,
      ),
    ],
  );
  return MapRenderSnapshot(
    map: scene.map,
    reference: scene.reference,
    interaction: MapInteractionState(selectedUnitId: selected ? 'w' : null),
    player: scene.player,
  );
}
