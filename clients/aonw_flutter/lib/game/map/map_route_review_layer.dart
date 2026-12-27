part of 'map_route_layer.dart';

enum _ReviewPath { withdrawal, threat, hatch, route, start, end }

/// A read-only overlay. Terrain markings sit behind units, while the
/// numbered stops stay above unit sprites and destination city labels.
final class MapRouteReviewLayerComponent extends Component with HasVisibility {
  MapRouteReviewLayerComponent() : super(priority: 36) {
    isVisible = false;
  }

  final _markers = _ReviewMarkers();
  Component get markers => _markers;
  MapStaticRenderCache? _cache;
  PlayerMapView? _player;
  MapRouteReview? _review;
  MapPathRegions<_ReviewPath> _paths = MapPathRegions.empty();
  final _line = _reviewStroke(MapPalette.withdrawalTarget, 5);
  final _edge = _reviewStroke(MapPalette.selectionBacking, 9);
  late final _passes = [
    (
      _ReviewPath.withdrawal,
      ui.Paint()..color = MapPalette.unitWarning.withAlpha(55),
    ),
    (_ReviewPath.threat, ui.Paint()..color = MapPalette.attackTargetFill),
    (_ReviewPath.hatch, _reviewStroke(MapPalette.attackTargetHatch, 3)),
    (_ReviewPath.threat, _reviewStroke(MapPalette.unitShadow, 5)),
    (_ReviewPath.withdrawal, _reviewStroke(MapPalette.unitShadow, 5)),
    (_ReviewPath.threat, _reviewStroke(const ui.Color(0xFFFF766A), 3)),
    (_ReviewPath.withdrawal, _reviewStroke(MapPalette.unitWarning, 3)),
    (_ReviewPath.route, _edge),
    (_ReviewPath.route, _line),
    (_ReviewPath.start, _edge),
    (_ReviewPath.start, _reviewStroke(MapPalette.route, 3)),
    (_ReviewPath.end, _edge),
    (_ReviewPath.end, _line),
  ];

  int _builds = 0;
  int _threatCount = 0;
  int _withdrawalCount = 0;

  @visibleForTesting
  int get debugBuildCount => _builds;
  @visibleForTesting
  int get debugSegmentCount => (_review?.route?.steps.length ?? 1) - 1;
  @visibleForTesting
  int get debugThreatCount => _threatCount;
  @visibleForTesting
  int get debugWithdrawalCount => _withdrawalCount;
  @visibleForTesting
  List<int> get debugStopTurns => [
    for (final badge in _markers.stops) badge.turn,
  ];
  @visibleForTesting
  int? get debugFocusedTurn => _markers.focusedTurn;
  @visibleForTesting
  ui.Rect? debugStopBounds(int turn) => _markers.boundsFor(turn);
  @visibleForTesting
  int get debugDrawnPathCount => _paths.selectedPathCount;
  @visibleForTesting
  int get debugBatchCount => _paths.batchBuildCount;

  /// A shifted number is above the terrain and can cover another stop.
  /// Only review stops are tappable, never cities or orders beneath them.
  MapHexCoordinate? stopAt(
    ui.Offset worldPoint, {
    required double zoom,
    required MapHexCoordinate? hex,
  }) => _markers.stopAt(worldPoint, zoom, hex);

  void applyReview(
    MapStaticRenderCache cache,
    MapRouteReview review,
    PlayerMapView player,
  ) {
    if (_matches(cache, review, player)) {
      _markers.focusedTurn = review.focusedTurn;
      return;
    }
    clearLayer();
    bool visible(MapHexCoordinate hex) =>
        cache.tilePaths.containsKey(hex) &&
        player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
    if (!_visibleReview(review, player, visible)) return;

    _review = review;
    _cache = cache;
    _player = player;
    _builds++;
    final paths = MapPathRegionBuilder<_ReviewPath>(padding: 14);
    for (final hex in review.withdrawal.where(visible)) {
      _withdrawalCount++;
      paths.add(
        _ReviewPath.withdrawal,
        mapProjectedTopFacePath(cache, hex, scale: .94),
      );
    }
    for (final hex in review.threats.where(visible)) {
      _threatCount++;
      // Keep both borders readable where the two warnings coincide.
      final corners = mapProjectedTopFaceCorners(
        cache,
        hex,
        scale: review.withdrawal.contains(hex) ? .78 : .94,
      );
      paths.add(_ReviewPath.threat, mapPathFromCorners(corners));
      paths.add(_ReviewPath.hatch, _threatHatch(corners));
    }
    if (review.route case final route?) _addItinerary(paths, cache, route);
    paths.add(
      _ReviewPath.start,
      mapProjectedTopFacePath(cache, review.origin, scale: .68),
    );
    paths.add(
      _ReviewPath.end,
      mapProjectedTopFacePath(cache, review.target, scale: .82),
    );
    _paths = paths.build();
    _markers.applyStops(cache, review);
    isVisible = true;
  }

  bool _matches(
    MapStaticRenderCache cache,
    MapRouteReview review,
    PlayerMapView player,
  ) =>
      identical(_cache, cache) &&
      identical(_player, player) &&
      identical(_review?.route, review.route) &&
      identical(_review?.stops, review.stops) &&
      identical(_review?.withdrawal, review.withdrawal) &&
      identical(_review?.threats, review.threats);

  @override
  void render(ui.Canvas canvas) {
    if (!isVisible) return;
    final zoom = _reviewZoom(canvas);
    // Keep a minimum screen-space width when fitting a long march.
    _line.strokeWidth = (3.4 / zoom).clamp(3, 14);
    _edge.strokeWidth = _line.strokeWidth * 1.8;
    renderMapPathRegions(canvas, _paths, _passes);
  }

  void clearLayer() {
    if (_review == null) return;
    _review = null;
    _cache = null;
    _player = null;
    _threatCount = _withdrawalCount = 0;
    _paths = MapPathRegions.empty();
    _markers.clear();
    isVisible = false;
  }

  @override
  void onRemove() {
    clearLayer();
    super.onRemove();
  }
}

bool _visibleReview(
  MapRouteReview review,
  PlayerMapView player,
  bool Function(MapHexCoordinate) visible,
) {
  if (!visible(review.origin) ||
      !visible(review.target) ||
      review.stops.isEmpty ||
      review.stops.last.coordinate != review.target ||
      review.stops.any((stop) => !visible(stop.coordinate))) {
    return false;
  }
  final route = review.route;
  if (route == null) return player.controlledUnitAt(review.origin) != null;
  if (route.steps.length < 2 ||
      route.steps.first.coordinate != review.origin ||
      route.steps.last.coordinate != review.target) {
    return false;
  }
  return route.stamp.matches(player.stamp) &&
      player.controlledUnitById(route.unitId)?.coordinate == review.origin &&
      route.steps.every((step) => visible(step.coordinate));
}

void _addItinerary(
  MapPathRegionBuilder<_ReviewPath> paths,
  MapStaticRenderCache cache,
  RoutePlanView route,
) {
  final points = [
    for (final step in route.steps)
      mapProjectedTopFaceCenter(cache, step.coordinate),
  ];
  for (var i = 1; i < points.length; i++) {
    paths.add(
      _ReviewPath.route,
      _routeSegmentPath(
        points,
        i,
        followsRoad: route.roadStepIndices.contains(i),
      ),
    );
  }
}

ui.Paint _reviewStroke(ui.Color color, double width) => ui.Paint()
  ..style = ui.PaintingStyle.stroke
  ..strokeCap = ui.StrokeCap.round
  ..strokeJoin = ui.StrokeJoin.round
  ..strokeWidth = width
  ..color = color;

double _reviewZoom(ui.Canvas canvas) =>
    CameraComponent.currentCamera?.viewfinder.zoom ??
    canvas.getTransform()[0].abs().clamp(.2, 5.0);

ui.Path _threatHatch(List<ui.Offset> corners) {
  final path = ui.Path();
  // Parallel stripes between opposite sides of the projected hex.
  for (final t in [0.0, .25, .5, .75, 1.0]) {
    final start = ui.Offset.lerp(corners[0], corners[5], t)!;
    final end = ui.Offset.lerp(corners[2], corners[3], t)!;
    path
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }
  for (final side in [1, 4]) {
    final corner = corners[side];
    final start = ui.Offset.lerp(corner, corners[side + 1], .5)!;
    final end = ui.Offset.lerp(corner, corners[side - 1], .5)!;
    path
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy);
  }
  return path;
}
