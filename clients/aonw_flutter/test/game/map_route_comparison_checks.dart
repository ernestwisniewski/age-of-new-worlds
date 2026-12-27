part of 'map_route_review_test.dart';

const _fork = (col: 3, row: 3);
const _danger = (col: 3, row: 1);

MapRouteReview _pair({bool merchant = false, bool danger = false}) {
  final threats = [if (danger) _danger];
  MapRouteReview branch(MapHexCoordinate target, [MapRouteReview? other]) =>
      MapRouteReview(
        route: merchant ? null : routeAnimationPlan([_start, _rest, target]),
        origin: _start,
        target: target,
        stops: [
          if (!merchant) (coordinate: _rest, turn: 123),
          (coordinate: target, turn: 124),
        ],
        threats: threats,
        withdrawal: const [],
        secondary: other,
      );
  return branch(_end, branch(_fork));
}

void _comparisonChecks() {
  test(
    'shared road, selected march and second trail differ in color and dash',
    () async {
      final scene = routeAnimationSnapshot();
      final cache = MapStaticRenderCache.build(scene.map);
      final layer = MapRouteReviewLayerComponent();
      addTearDown(layer.clearLayer);
      final junction = mapProjectedTopFaceCenter(cache, _rest);
      ui.Offset sample(MapHexCoordinate target, double t) => ui.Offset.lerp(
        junction,
        mapProjectedTopFaceCenter(cache, target),
        t,
      )!;
      final points = [
        sample(_start, .5),
        sample(_end, .5),
        for (var i = 3; i <= 7; i++) sample(_fork, i / 10),
      ];
      layer.applyReview(cache, _pair(), scene.player);
      final colors = await _sample(layer, points);
      expect(colors[0].r, greaterThan(.95));
      expect(colors[0].g, greaterThan(.95));
      expect(colors[0].b, greaterThan(.95));
      expect(colors[1].g, greaterThan(colors[1].b));
      final branch = colors.skip(2);
      expect(branch.any((c) => c.b > .9 && c.b > c.g), isTrue);
      expect(branch.any((c) => c.b < .5), isTrue);

      // Replacing a pair with merchant destinations clears both trails.
      layer.applyReview(cache, _pair(merchant: true), scene.player);
      expect(layer.debugStopTurns, [124, 124]);
      final merchant = await _sample(layer, [
        sample(_start, .5),
        sample(_end, .5),
        sample(_fork, .35),
      ]);
      expect(merchant.every((c) => c.a == 0), isTrue);
    },
  );

  test(
    'shared stop labels flag nearby danger without revealing hidden cells',
    () async {
      final scene = routeAnimationSnapshot();
      final cache = MapStaticRenderCache.build(scene.map);
      final layer = MapRouteReviewLayerComponent();
      addTearDown(layer.clearLayer);
      final pair = _pair(danger: true);
      layer.applyReview(cache, pair, scene.player);
      _record(layer).dispose();
      final primary = layer.debugStopBounds(123)!;
      final secondary = layer.debugStopBounds(123, secondary: true)!;
      final colors = await _sample(layer, [
        for (final rect in [primary, secondary])
          ui.Offset(rect.left + 6, rect.center.dy),
      ]);
      for (final color in colors) {
        expect(color.r, greaterThan(.9));
        expect(color.g, greaterThan(color.b));
      }

      PlayerMapView fog(bool revealBranch) => targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          visibleHexes: [_start, _rest, _end, if (revealBranch) _fork],
          discoveredHexes: const [_danger],
        ),
      );
      layer.applyReview(cache, pair, fog(true));
      _record(layer).dispose();
      expect(layer.debugThreatCount, 0);
      expect(layer.debugStopBounds(123)!.width, lessThan(primary.width));
      expect(
        layer.debugStopBounds(123, secondary: true)!.width,
        lessThan(secondary.width),
      );
      layer.applyReview(cache, pair, fog(false));
      expect(layer.isVisible, isFalse);
      expect(layer.debugStopTurns, isEmpty);
    },
  );

  for (final cinematic in [false, true]) {
    final events = <MapHexIntent>[];
    testWithGame<AonwFlameGame>(
      'same-turn comparison labels select the right plan at one hex (tilt $cinematic)',
      () => AonwFlameGame(onHexIntent: events.add),
      (game) async {
        final scene = routeAnimationSnapshot();
        game.onGameResize(Vector2(640, 480));
        game.setCinematicCamera(cinematic);
        void show(MapRouteReview review) => game.replaceScene(
          MapRenderSnapshot(
            map: scene.map,
            reference: scene.reference,
            player: scene.player,
            interaction: scene.interaction,
            routeReview: review,
          ),
        );
        final pair = _pair(danger: true);
        show(pair);
        game.setViewportActive(true);
        await game.ready();
        final camera = game.mapCamera;
        camera.applyIntent(
          const MapZoomIntent(focalPoint: (x: 320, y: 240), factor: .05),
        );
        camera.centerOnHex(_rest);
        final layer = game.world.routeReviewLayer;
        _record(layer, zoom: camera.zoom).dispose();
        final first = layer.debugStopBounds(123)!;
        final second = layer.debugStopBounds(123, secondary: true)!;
        expect(first.overlaps(second), isFalse);
        for (final secondary in [false, true]) {
          final center = (secondary ? second : first).center;
          final screen = camera.projectScreenPoint(
            camera.debugTransform!.worldToScreen((x: center.dx, y: center.dy)),
          );
          game.handleViewportTap(Vector2(screen.x, screen.y));
          final hit = events.single as MapHexSelectIntent;
          expect(hit.coordinate, _rest);
          expect(hit.secondaryRoute, secondary);
          events.clear();
          show(pair.focus(123, secondary: secondary));
          _record(layer, zoom: camera.zoom).dispose();
          expect(layer.debugStopBounds(123), first);
          expect(layer.debugStopBounds(123, secondary: true), second);
          expect(layer.debugBuildCount, 1);
        }
      },
    );
  }
}
