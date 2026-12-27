import 'dart:ui' as ui;

import 'package:aonw_flutter/features/map/presentation/input/map_viewport_intent.dart';
import 'package:aonw_flutter/features/map/presentation/map_render_snapshot.dart';
import 'package:aonw_flutter/features/map/presentation/map_route_review.dart';
import 'package:aonw_flutter/features/map/read_model/map_view.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/game/aonw_flame_game.dart';
import 'package:aonw_flutter/game/map/flame_map_camera.dart';
import 'package:aonw_flutter/game/map/map_interaction_geometry.dart';
import 'package:aonw_flutter/game/map/map_route_layer.dart';
import 'package:aonw_flutter/game/map/static_map_layers.dart';
import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/map_target_feedback_test_fixture.dart';
import '../support/map_test_fixture.dart';
import '../support/route_animation_test_fixture.dart';

part 'map_route_comparison_checks.dart';
part 'map_route_simulation_checks.dart';

const _start = (col: 2, row: 2);
const _rest = (col: 3, row: 2);
const _end = (col: 4, row: 2);
const _threat = (col: 4, row: 4);
const _withdrawal = (col: 2, row: 4);
const _both = (col: 3, row: 4);

MapRouteReview _review(MapRenderSnapshot scene, {bool merchant = false}) =>
    MapRouteReview(
      route: merchant ? null : scene.interaction.route!,
      origin: _start,
      target: _end,
      stops: [
        if (!merchant) (coordinate: _rest, turn: 123),
        (coordinate: _end, turn: 124),
      ],
      threats: const [_threat, _both],
      withdrawal: const [_withdrawal, _both],
    );

void main() {
  _comparisonChecks();
  _simulationChecks();
  testWithGame<AonwFlameGame>(
    'review hides live route and selection temporarily and reuses geometry',
    AonwFlameGame.new,
    (game) async {
      final scene = routeAnimationSnapshot();
      final review = _review(scene);
      void show(MapRouteReview review) => game.replaceScene(
        MapRenderSnapshot(
          map: scene.map,
          reference: scene.reference,
          player: scene.player,
          interaction: scene.interaction,
          routeReview: review,
        ),
      );
      game.replaceScene(scene);
      await game.ready();
      final world = game.world;
      final layer = world.routeReviewLayer;
      expect(world.routeLayer.isVisible, isTrue);
      expect(world.selectionLayer.isVisible, isTrue);
      show(review);
      expect(layer.isVisible, isTrue);
      expect(world.routeLayer.isVisible, isFalse);
      expect(world.selectionLayer.isVisible, isFalse);
      game.replaceCursor(_end);
      expect(world.selectionLayer.isVisible, isFalse);
      expect(layer.debugSegmentCount, 2);
      expect(layer.debugStopTurns, [123, 124]);
      expect(layer.debugFocusedTurn, isNull);
      show(review.focus(123));
      expect(layer.debugFocusedTurn, 123);
      show(review);
      expect(layer.debugBuildCount, 1);
      expect(layer.debugFocusedTurn, isNull);
      game.replaceScene(scene);
      expect(world.routeLayer.isVisible, isTrue);
      expect(world.selectionLayer.isVisible, isTrue);
      expect(layer.isVisible, isFalse);
      expect(layer.debugStopTurns, isEmpty);
      show(_review(scene, merchant: true));
      expect(layer.debugStopTurns, [124]);
      expect(layer.debugSegmentCount, 0);
      game.clearScene();
      expect(layer.isVisible, isFalse);
      expect(layer.debugStopTurns, isEmpty);
    },
  );

  for (final cinematic in [false, true]) {
    final events = <MapHexIntent>[];
    testWithGame<AonwFlameGame>(
      'taps follow displaced badges and ignore other hexes (tilt $cinematic)',
      () => AonwFlameGame(onHexIntent: events.add),
      (game) async {
        final scene = routeAnimationSnapshot();
        game.onGameResize(Vector2(640, 480));
        game.setCinematicCamera(cinematic);
        game.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            reference: scene.reference,
            player: scene.player,
            interaction: scene.interaction,
            routeReview: _review(scene),
          ),
        );
        game.setViewportActive(true);
        await game.ready();
        final camera = game.mapCamera;
        camera.applyIntent(
          const MapZoomIntent(focalPoint: (x: 320, y: 240), factor: .05),
        );
        camera.centerOnHex(_rest);
        final layer = game.world.routeReviewLayer;
        _record(layer, zoom: camera.zoom).dispose();
        final bounds = layer.debugStopBounds(123)!;
        final end = layer.debugStopBounds(124)!;
        expect(bounds.overlaps(end), isFalse);
        expect(bounds.height * camera.zoom, closeTo(24, 1e-6));
        final screen = camera.projectScreenPoint(
          camera.debugTransform!.worldToScreen((
            x: bounds.center.dx,
            y: bounds.center.dy,
          )),
        );
        final underLabel = camera.hexAtScreen(screen);
        expect(underLabel, isNot(_rest));
        final elsewhere = camera.screenForHex((col: 7, row: 6))!;
        expect(underLabel, isNotNull);
        game.handleViewportTap(Vector2(elsewhere.x, elsewhere.y));
        expect(events, isEmpty);
        game.handleViewportTap(Vector2(screen.x, screen.y));
        expect(events.single.coordinate, _rest);
        expect((events.single as MapHexSelectIntent).preferredCityId, isNull);
        events.clear();
        game.replaceScene(scene);
        game.handleViewportTap(Vector2(screen.x, screen.y));
        expect(events.single.coordinate, underLabel);
      },
    );
  }

  test('fog filters warnings and rejects hidden or obsolete routes', () {
    final scene = routeAnimationSnapshot(roads: false);
    final cache = MapStaticRenderCache.build(scene.map);
    final layer = MapRouteReviewLayerComponent();
    final review = _review(scene);
    final fog = MapFogView(
      enabled: true,
      visibleHexes: const [_start, _rest, _end, _both],
      discoveredHexes: const [_threat],
    );
    layer.applyReview(
      cache,
      review,
      targetFeedbackPlayer(scene.player, fog: fog),
    );
    expect(layer.isVisible, isTrue);
    expect(layer.debugThreatCount, 1);
    expect(layer.debugWithdrawalCount, 1);
    for (final player in [
      targetFeedbackPlayer(scene.player, stamp: testSessionStamp(revision: 1)),
      targetFeedbackPlayer(scene.player, actorPlayerId: 'other'),
      targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [_start, _end],
          discoveredHexes: const [_rest],
        ),
      ),
    ]) {
      layer.applyReview(cache, review, scene.player);
      expect(layer.isVisible, isTrue);
      layer.applyReview(cache, review, player);
      expect(layer.isVisible, isFalse);
      expect(layer.debugStopTurns, isEmpty);
      expect(layer.debugThreatCount, 0);
      expect(layer.debugWithdrawalCount, 0);
    }
  });

  test('review batches visible paths and culls offscreen terrain', () {
    final scene = routeAnimationSnapshot();
    final cache = MapStaticRenderCache.build(scene.map);
    final layer = MapRouteReviewLayerComponent();
    final review = _review(scene);
    layer.applyReview(cache, review, scene.player);
    _record(layer).dispose();
    expect(layer.debugDrawnPathCount, greaterThan(0));
    expect(layer.debugBatchCount, 1);
    layer.applyReview(cache, review.focus(124), scene.player);
    _record(layer, zoom: .25).dispose();
    expect(layer.debugBatchCount, 1);
    _record(layer, clip: const ui.Rect.fromLTWH(1500, 955, 50, 24)).dispose();
    expect(layer.debugDrawnPathCount, 0);
    layer.clearLayer();
  });

  test(
    'paints road, both warning types and numbered stops without inventing a merchant path',
    () async {
      final scene = routeAnimationSnapshot();
      final cache = MapStaticRenderCache.build(scene.map);
      final layer = MapRouteReviewLayerComponent();
      final review = _review(scene);
      final segment = ui.Offset.lerp(
        mapProjectedTopFaceCenter(cache, _start),
        mapProjectedTopFaceCenter(cache, _rest),
        .5,
      )!;
      final stop = mapProjectedTopFaceCenter(cache, _rest);
      final samples = [
        segment,
        mapProjectedTopFaceCenter(cache, _threat),
        mapProjectedTopFaceCenter(cache, _withdrawal),
        mapProjectedTopFaceCenter(cache, _both),
        stop + const ui.Offset(0, -16),
        stop + const ui.Offset(0, -9),
      ];
      layer.applyReview(cache, review, scene.player);
      final colors = await _sample(layer, samples);
      expect(colors[0].g, greaterThan(colors[0].r));
      expect(colors[1].r, greaterThan(colors[1].g));
      expect(colors[2].g, greaterThan(colors[2].b));
      expect(colors[3].a, greaterThan(colors[1].a));
      expect(colors[4].a, 0);
      expect(colors[5].a, greaterThan(.8));
      layer.applyReview(cache, review.focus(123), scene.player);
      expect((await _sample(layer, samples))[4].a, greaterThan(0));
      layer.applyReview(cache, _review(scene, merchant: true), scene.player);
      final merchant = await _sample(layer, samples);
      expect(merchant[0].a, 0);
      expect(merchant[5].a, 0);
      layer.clearLayer();
      expect(
        (await _sample(layer, samples)).every((pixel) => pixel.a == 0),
        isTrue,
      );
    },
  );
}

ui.Picture _record(
  MapRouteReviewLayerComponent layer, {
  double zoom = 1,
  ui.Rect clip = const ui.Rect.fromLTWH(0, 0, 760, 500),
}) {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..clipRect(clip)
    ..scale(zoom);
  layer.render(canvas);
  layer.markers.renderTree(canvas);
  return recorder.endRecording();
}

Future<List<ui.Color>> _sample(
  MapRouteReviewLayerComponent layer,
  List<ui.Offset> points,
) async {
  final picture = _record(layer);
  final image = await picture.toImage(760, 500);
  final bytes = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return points.map((point) {
    final index = (point.dy.floor() * 760 + point.dx.floor()) * 4;
    return ui.Color.fromARGB(
      bytes.getUint8(index + 3),
      bytes.getUint8(index),
      bytes.getUint8(index + 1),
      bytes.getUint8(index + 2),
    );
  }).toList();
}
