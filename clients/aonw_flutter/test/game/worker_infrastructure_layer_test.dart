import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/application/map_interaction_state.dart';
import 'package:aonw_flutter/features/map/presentation/map_palette.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/read_model/map_scene.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/pending_action_view.dart';
import 'package:aonw_flutter/features/workers/read_model/worker_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:aonw_flutter/game/map/worker_infrastructure_layer.dart';
import 'package:aonw_flutter/game/presentation/flame_scene_patch.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_test_fixture.dart';

void main() {
  testWithGame<AonwFlameGame>(
    'updates the visible marker independently of a co-located pillaged road',
    AonwFlameGame.new,
    (game) async {
      const hex = (col: 0, row: 0);
      MapRenderSnapshot scene(bool pillaged) => _snapshot(
        testMapScene(
          fieldImprovements: [
            FieldImprovementView(
              coordinate: hex,
              improvement: FieldImprovementKind.mine,
              pillaged: pillaged,
            ),
          ],
          roads: const [
            RoadView(
              coordinate: hex,
              condition: TransportConditionView.pillaged,
            ),
          ],
        ),
      );
      game.replaceScene(scene(false));
      await game.ready();
      final layer = game.world.workerInfrastructureLayer;
      final site = layer.debugImprovementAt(hex)!;
      final initial = await _renderColors(site.render);
      game.replaceScene(scene(true));
      expect(layer.debugImprovementAt(hex), same(site));
      expect(site.debugImprovement.pillaged, isTrue);
      expect(
        await _renderColors(site.render),
        contains(MapPalette.roadDamage.toARGB32()),
      );
      game.replaceScene(scene(false));
      expect(layer.debugImprovementAt(hex), same(site));
      expect(site.debugImprovement.pillaged, isFalse);
      expect(await _renderColors(site.render), initial);
      expect(
        layer.debugRoadAt(hex)?.condition,
        TransportConditionView.pillaged,
      );
    },
  );

  test('a broken segment remains visible until repaired or hidden', () async {
    final layer = MapWorkerInfrastructureLayerComponent();
    final cache = MapStaticRenderCache.build(testMapScene().map);
    MapRenderSnapshot? previous;
    Future<Set<int>> update(TransportConditionView? condition) async {
      final next = _snapshot(
        testMapScene(
          roads: [
            if (condition != null)
              RoadView(coordinate: (col: 1, row: 0), condition: condition),
          ],
        ),
      );
      layer.applyPatch(FlameScenePatch.between(previous, next), cache);
      previous = next;
      return _colors(layer);
    }

    final broken = await update(TransportConditionView.pillaged);
    expect(layer.isVisible, isTrue);
    expect(layer.debugRoadPathMetricCount, 0);
    expect(broken, contains(MapPalette.roadDamage.toARGB32()));
    expect(broken, isNot(contains(MapPalette.roadBlockade.toARGB32())));
    expect(await update(TransportConditionView.pillaged), broken);
    expect(layer.debugRoadGeometryBuildCount, 1);
    final repaired = await update(TransportConditionView.operational);
    expect(layer.debugRoadPathMetricCount, 1);
    expect(repaired, isNot(contains(MapPalette.roadDamage.toARGB32())));
    expect(await update(TransportConditionView.pillaged), broken);
    expect(await update(null), isEmpty);
    expect(layer.isVisible, isFalse);
  });

  test(
    'network-only changes rebuild visible markings and clear stale colors',
    () async {
      final layer = MapWorkerInfrastructureLayerComponent();
      final cache = MapStaticRenderCache.build(testMapScene().map);
      MapRenderSnapshot? previous;
      Future<Set<int>> update(RoadNetworkStatusView? network) async {
        final scene = testMapScene(
          cities: [testCityView(center: (col: 2, row: 0))],
          roads: [
            for (final col in [0, 1])
              RoadView(
                coordinate: (col: col, row: 0),
                condition: TransportConditionView.operational,
                network: network,
              ),
          ],
        );
        final next = _snapshot(scene);
        layer.applyPatch(FlameScenePatch.between(previous, next), cache);
        previous = next;
        expect(layer.debugOperationalRoadCount, 2);
        expect(layer.debugRoadPathMetricCount, 2);
        return _colors(layer);
      }

      final isolated = await update(RoadNetworkStatusView.isolated);
      expect(isolated, contains(MapPalette.roadMarking.toARGB32()));
      final connected = await update(RoadNetworkStatusView.connected);
      expect(connected, contains(MapPalette.roadConnected.toARGB32()));
      expect(connected, isNot(contains(MapPalette.roadMarking.toARGB32())));
      final blocked = await update(RoadNetworkStatusView.blockaded);
      expect(blocked, contains(MapPalette.roadBlockade.toARGB32()));
      expect(blocked, isNot(contains(MapPalette.roadConnected.toARGB32())));
      expect(await update(null), isolated);
      expect(await update(null), isolated);
      expect(layer.debugRoadGeometryBuildCount, 4);
    },
  );

  test('a change of city ownership removes the gold approach', () async {
    MapRenderSnapshot scene(bool own) => _snapshot(
      testMapScene(
        cities: [
          testCityView(
            center: (col: 2, row: 0),
            owned: own,
            ownerPlayerId: own ? 'preview-player' : 'other',
          ),
        ],
        roads: const [
          RoadView(
            coordinate: (col: 1, row: 0),
            condition: TransportConditionView.operational,
            network: RoadNetworkStatusView.connected,
          ),
        ],
      ),
    );
    final layer = MapWorkerInfrastructureLayerComponent();
    final first = scene(true);
    final cache = MapStaticRenderCache.build(first.map);
    layer.applyPatch(FlameScenePatch.between(null, first), cache);
    final gold = MapPalette.roadConnected.toARGB32();
    expect(await _colors(layer), contains(gold));
    layer.applyPatch(FlameScenePatch.between(first, scene(false)), cache);
    expect(await _colors(layer), isNot(contains(gold)));
    expect(layer.debugRoadGeometryBuildCount, 2);
  });

  testWithGame<AonwFlameGame>(
    'batches connected roads and joins visible city centers',
    AonwFlameGame.new,
    (game) async {
      final city = testCityView(center: (col: 2, row: 0));
      final scene = testMapScene(
        cities: [city],
        roads: const [
          RoadView(
            coordinate: (col: 0, row: 0),
            condition: TransportConditionView.operational,
          ),
          RoadView(
            coordinate: (col: 1, row: 0),
            condition: TransportConditionView.operational,
          ),
        ],
      );
      game.replaceScene(_snapshot(scene));
      await game.ready();

      final layer = game.world.workerInfrastructureLayer;
      expect(layer.debugRoadCount, 2);
      expect(layer.debugOperationalRoadCount, 2);
      expect(layer.debugRoadPathMetricCount, 2);
      expect(layer.debugCityConnectionCount, 1);
      expect(layer.debugRoadGeometryBuildCount, 1);
      expect(layer.children, isEmpty);
      expect(layer.isVisible, isTrue);
    },
  );

  testWithGame<AonwFlameGame>(
    'reconciles improvements and road conditions by coordinate',
    AonwFlameGame.new,
    (game) async {
      const improvement = FieldImprovementView(
        coordinate: (col: 0, row: 0),
        improvement: FieldImprovementKind.farm,
        eraColumn: 2,
      );
      const roadCoordinate = (col: 1, row: 0);
      final initial = testMapScene(
        fieldImprovements: const [improvement],
        roads: const [
          RoadView(
            coordinate: roadCoordinate,
            condition: TransportConditionView.operational,
          ),
        ],
      );
      game.replaceScene(_snapshot(initial, selected: improvement.coordinate));
      await game.ready();
      final layer = game.world.workerInfrastructureLayer;
      final stableImprovement = layer.debugImprovementAt(
        improvement.coordinate,
      );
      expect(layer.debugOperationalRoadCount, 1);
      expect(layer.debugRoadPathMetricCount, 1);
      expect(layer.children, hasLength(1), reason: 'roads are batched');
      expect(stableImprovement?.debugEraColumn, 2);
      expect(stableImprovement?.debugSelected, isTrue);

      const modern = FieldImprovementView(
        coordinate: (col: 0, row: 0),
        improvement: FieldImprovementKind.farm,
        eraColumn: 3,
      );

      final pillaged = testMapScene(
        fieldImprovements: const [modern],
        roads: const [
          RoadView(
            coordinate: roadCoordinate,
            condition: TransportConditionView.pillaged,
          ),
        ],
      );
      game.replaceScene(_snapshot(pillaged));

      expect(
        layer.debugImprovementAt(improvement.coordinate),
        same(stableImprovement),
      );
      expect(stableImprovement?.debugEraColumn, 3);
      expect(stableImprovement?.debugSelected, isFalse);
      expect(
        layer.debugRoadAt(roadCoordinate)?.condition,
        TransportConditionView.pillaged,
      );
      expect(layer.debugOperationalRoadCount, 0);
      expect(layer.debugRoadPathMetricCount, 0);
      expect(layer.debugCreatedCount, 2);
      expect(layer.debugUpdatedCount, 2);
      expect(layer.debugSharedPaintCount, 14);

      game.replaceScene(
        _snapshot(
          testMapScene(fieldImprovements: const [modern]),
          selected: modern.coordinate,
        ),
      );
      expect(layer.debugRoadCount, 0);
      expect(layer.debugRemovedCount, 1);
      expect(stableImprovement?.debugSelected, isTrue);
    },
  );
}

MapRenderSnapshot _snapshot(MapScene scene, {MapHexCoordinate? selected}) =>
    MapRenderSnapshot(
      map: scene.map,
      interaction: MapInteractionState(selected: selected),
      reference: scene.reference,
      player: scene.player,
    );

Future<Set<int>> _colors(MapWorkerInfrastructureLayerComponent layer) =>
    _renderColors(layer.render);

Future<Set<int>> _renderColors(void Function(ui.Canvas) render) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..scale(2);
  render(canvas);
  final picture = recorder.endRecording();
  final image = await picture.toImage(600, 520);
  picture.dispose();
  final bytes = (await image.toByteData())!;
  image.dispose();
  final colors = <int>{};
  for (var i = 0; i < bytes.lengthInBytes; i += 4) {
    final rgba = bytes.getUint32(i);
    if ((rgba & 255) == 255) colors.add(0xff000000 | rgba >>> 8);
  }
  return colors;
}
