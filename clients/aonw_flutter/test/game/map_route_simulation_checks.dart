part of 'map_route_review_test.dart';

MapRouteReview _simulationPair() => MapRouteReview(
  route: routeAnimationPlan([_start, _rest]),
  origin: _start,
  target: _rest,
  firstTurn: 122,
  stops: const [(coordinate: _rest, turn: 123)],
  threats: const [],
  withdrawal: const [],
  secondary: MapRouteReview(
    route: routeAnimationPlan([_start, _rest, _fork]),
    origin: _start,
    target: _fork,
    firstTurn: 122,
    stops: const [
      (coordinate: _rest, turn: 123),
      (coordinate: _fork, turn: 124),
    ],
    threats: const [],
    withdrawal: const [],
  ),
);

void _simulationChecks() {
  test(
    'the pair shares a beacon until one route leaves the first stop',
    () async {
      final scene = routeAnimationSnapshot();
      final cache = MapStaticRenderCache.build(scene.map);
      final layer = MapRouteReviewLayerComponent();
      addTearDown(layer.clearLayer);
      final pair = _simulationPair();
      void show(int? turn) =>
          layer.applyReview(cache, pair.simulate(turn), scene.player);
      final rest = mapProjectedTopFaceCenter(cache, _rest);
      show(null);
      _record(layer).dispose();
      final original = layer.debugStopBounds(123);
      for (final (turn, hex) in [(122, _start), (123, _rest)]) {
        show(turn);
        final center = mapProjectedTopFaceCenter(cache, hex);
        final shared = await _sample(layer, [
          center.translate(0, -9),
          center.translate(0, -15),
        ]);
        expect(shared.first.g, greaterThan(shared.first.b));
        expect(shared.last.b, greaterThan(shared.last.g));
        expect(layer.stopAt(rest, zoom: 1, hex: _rest), isNull);
      }
      // Both turn labels move aside, leaving the shared position readable.
      final first = layer.debugStopBounds(123)!;
      final second = layer.debugStopBounds(123, secondary: true)!;
      expect(first.overlaps(second), isFalse);
      expect([first, second].any((rect) => rect.contains(rest)), isFalse);
      show(124);
      final apart = await _sample(layer, [
        rest,
        mapProjectedTopFaceCenter(cache, _fork),
      ]);
      expect(apart.first.g, greaterThan(apart.first.b));
      expect(apart.last.b, greaterThan(apart.last.g));
      show(null);
      _record(layer).dispose();
      expect(layer.debugStopBounds(123), original);
      expect(layer.stopAt(rest, zoom: 1, hex: _rest), isNotNull);
      expect(layer.debugBuildCount, 1);
      expect(layer.debugBatchCount, 1);
    },
  );

  test(
    'crowded warning labels keep both position markers clear at low zoom',
    () {
      final scene = routeAnimationSnapshot();
      final cache = MapStaticRenderCache.build(scene.map);
      final layer = MapRouteReviewLayerComponent();
      addTearDown(layer.clearLayer);
      final pair = _pair(danger: true);
      for (final turn in [123, 124, 123]) {
        layer.applyReview(cache, pair.simulate(turn), scene.player);
        _record(layer, zoom: .25).dispose();
        final labels = [
          layer.debugStopBounds(turn)!,
          layer.debugStopBounds(turn, secondary: true)!,
        ];
        expect(labels.first.overlaps(labels.last), isFalse);
        for (final plan in [pair, pair.secondary!]) {
          final center = mapProjectedTopFaceCenter(
            cache,
            plan.positionAt(turn),
          );
          expect(labels.any((rect) => rect.contains(center)), isFalse);
        }
      }
      expect(layer.debugBuildCount, 1);
    },
  );

  test('a simulated merchant pair marks only visible arrivals', () async {
    final scene = routeAnimationSnapshot();
    final cache = MapStaticRenderCache.build(scene.map);
    final layer = MapRouteReviewLayerComponent();
    addTearDown(layer.clearLayer);
    final review = _pair(merchant: true).simulate(124);
    final first = mapProjectedTopFaceCenter(cache, _end);
    final second = mapProjectedTopFaceCenter(cache, _fork);
    final points = [first, second, mapProjectedTopFaceCenter(cache, _rest)];
    layer.applyReview(cache, review, scene.player);
    final colors = await _sample(layer, points);
    expect(colors.first.g, greaterThan(colors.first.b));
    expect(colors[1].b, greaterThan(colors[1].g));
    expect(colors.last.a, 0);

    layer.applyReview(
      cache,
      review,
      targetFeedbackPlayer(
        scene.player,
        fog: MapFogView(
          enabled: true,
          visibleHexes: const [_start, _end],
          discoveredHexes: const [_fork],
        ),
      ),
    );
    expect(layer.isVisible, isFalse);
    expect(
      (await _sample(layer, points)).every((pixel) => pixel.a == 0),
      isTrue,
    );
  });

  final hits = <MapHexIntent>[];
  testWithGame<AonwFlameGame>(
    'playing a turn suppresses selection until the timeline closes',
    () => AonwFlameGame(onHexIntent: hits.add),
    (game) async {
      final scene = routeAnimationSnapshot();
      final pair = _simulationPair();
      void show(int? turn) => game.replaceScene(
        MapRenderSnapshot(
          map: scene.map,
          reference: scene.reference,
          player: scene.player,
          interaction: scene.interaction,
          routeReview: pair.simulate(turn),
        ),
      );
      game.onGameResize(Vector2(640, 480));
      show(123);
      game.setViewportActive(true);
      await game.ready();
      final camera = game.mapCamera;
      camera.centerOnHex(_rest);
      final position = camera.screenForHex(_rest)!;
      game.handleViewportTap(Vector2(position.x, position.y));
      expect(hits, isEmpty);
      show(null);
      game.handleViewportTap(Vector2(position.x, position.y));
      expect(hits.single.coordinate, _rest);
      expect(game.world.routeReviewLayer.debugBuildCount, 1);
    },
  );
}
