import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/tile_marker_stack.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keep the widget test and both performance workloads on the same scene.
void expectGameplayLayers(AonwWorld world) {
  expect(world.children, hasLength(27));
  expect(world.children, contains(same(world.roadPlanLayer)));
  expect(world.roadPlanLayer.children, isEmpty);
  expect(world.children, contains(same(world.supplyLayer)));
  expect(world.children, contains(same(world.supplyLayer.markers)));
  final stacks = world.children.whereType<TileMarkerStack>();
  expect(stacks, hasLength(1));
  expect(
    stacks.single.children,
    unorderedEquals([
      world.objectiveLayer,
      world.artifactLayer,
      world.cityLayer,
    ]),
  );
}
