part of 'map_screen.dart';

extension _MapScreenRouteMap on _MapScreenState {
  void _showRouteMap(_RouteReview review, MapRouteReview? preview) {
    if (!_activeRouteReview(review)) return;
    final camera = _flameGame.mapCamera;
    review.savedCamera ??= camera.reviewTransform;
    review.preview = preview;
    _showTurnReview(review);
    _synchronizeFlameScene();
    if (preview == null) {
      camera.restoreReview(review.savedCamera);
      review.savedCamera = null;
    }
  }

  void _discardRouteMap(_RouteReview review, GameSessionState state) {
    if (review.preview == null) return;
    if (state is GameSessionReady &&
        identical(review.session, _turnSession) &&
        state.recipient.actorPlayerId == review.player.actorPlayerId) {
      _flameGame.mapCamera.restoreReview(review.savedCamera);
    }
    review.preview = null;
    review.savedCamera = null;
  }

  void _frameRouteMap(
    _RouteReview review,
    MapRouteReview preview,
    double top,
    double bottom,
  ) {
    if (!_activeRouteReview(review) || !identical(review.preview, preview)) {
      return;
    }
    final active = preview.secondaryFocused ? preview.secondary! : preview;
    final focus = active.stops
        .where((stop) => stop.turn == preview.focusedTurn)
        .firstOrNull;
    final camera = _flameGame.mapCamera;
    review.savedCamera ??= camera.reviewTransform;
    camera.frameReview(
      [
        ..._itinerary(preview),
        if (preview.secondary case final other?) ..._itinerary(other),
      ],
      top: top,
      bottom: bottom,
      focus: focus?.coordinate,
    );
  }

  Iterable<MapHexCoordinate> _itinerary(MapRouteReview review) =>
      review.route?.steps.map((step) => step.coordinate) ??
      [review.origin, review.target];

  void _handleReviewTap(MapHexIntent intent) {
    final review = _turnReview;
    if (review is! _RouteReview || intent is! MapHexSelectIntent) return;
    final preview = review.preview;
    if (preview == null || preview.simulationTurn != null) return;
    final active = intent.secondaryRoute ? preview.secondary : preview;
    if (active == null) return;
    for (final stop in active.stops) {
      if (stop.coordinate == intent.coordinate) {
        _showRouteMap(
          review,
          preview.focus(stop.turn, secondary: intent.secondaryRoute),
        );
        return;
      }
    }
  }
}
