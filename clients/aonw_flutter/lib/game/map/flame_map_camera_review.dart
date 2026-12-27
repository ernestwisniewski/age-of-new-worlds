part of 'flame_map_camera.dart';

/// Transient camera state for one map. No game state or routes are retained.
final class MapReviewCamera {
  const MapReviewCamera._(this._projection, this._transform);

  final MapViewportProjection _projection;
  final MapCameraTransform _transform;
}

extension FlameMapCameraReview on FlameMapCameraController {
  MapReviewCamera? get reviewTransform {
    final projection = _cache?.projection;
    final transform = _transform;
    if (projection == null || transform == null) return null;
    return MapReviewCamera._(projection, transform);
  }

  /// Keep the current window size if the device rotated during the preview.
  bool restoreReview(MapReviewCamera? saved) {
    final transform = _transform;
    if (saved == null ||
        transform == null ||
        !identical(saved._projection, _cache?.projection)) {
      return false;
    }
    cancelMotion();
    _apply(saved._transform.resized(transform.viewport));
    return true;
  }

  /// Frame the whole path, including detours, or inspect a particular stop.
  /// The insets are measured in logical pixels from the viewport edges.
  bool frameReview(
    Iterable<MapHexCoordinate> path, {
    required double top,
    required double bottom,
    MapHexCoordinate? focus,
  }) {
    final transform = _transform;
    final cache = _cache;
    if (transform == null || cache == null) return false;
    final frame = _reviewFrame(transform.viewport, top, bottom);
    if (frame == null) return false;
    final bounds = _reviewBounds(cache, focus == null ? path : [focus]);
    if (bounds == null) return false;

    // Leave terrain visible around a short route and avoid zooming into
    // a single marker. The normal camera limits still apply to long trips.
    final maxZoom = focus == null ? _authoredZoom.clamp(1.0, 1.3) : 1.5;
    final zoom = math
        .min(
          maxZoom,
          math.min(frame.width / bounds.width, frame.height / bounds.height),
        )
        .clamp(transform.minZoom, transform.maxZoom);
    final center = (
      x: bounds.center.dx - _combatOffset,
      y:
          bounds.center.dy +
          (transform.viewport.height / 2 - frame.center.dy) / zoom,
    );
    cancelMotion();
    _apply(
      MapCameraTransform.initial(
        viewport: transform.viewport,
        content: transform.content,
        authoredZoom: zoom,
        worldCenter: center,
      ),
    );
    return true;
  }

  Rect? _reviewFrame(MapViewportSize viewport, double top, double bottom) {
    if (!top.isFinite || !bottom.isFinite) return null;
    final upper = math.max(top, cinematicProjection?.clipBounds.top ?? 0.0);
    final lower = viewport.height - math.max(0.0, bottom);
    if (lower <= upper) return null;

    // Flame clips the flat world before applying the cinematic projection.
    // Crowded turn badges can move up or down by a full row. Scale their
    // clearance down in short landscape viewports to keep the route readable.
    final x = viewport.width / 2;
    final margin = math.min(48.0, (lower - upper) / 4);
    double flatY(double y) => _unprojectScreenPoint((x: x, y: y)).y;
    final y = flatY((upper + lower) / 2);
    final half = math.min(y - flatY(upper + margin), flatY(lower - margin) - y);
    return Rect.fromCenter(
      center: Offset(x, y),
      width: viewport.width - 2 * math.min(32.0, x / 2),
      height: 2 * half,
    );
  }
}

Rect? _reviewBounds(
  MapStaticRenderCache cache,
  Iterable<MapHexCoordinate> path,
) {
  Rect? bounds;
  for (final hex in path) {
    if (!cache.tilePaths.containsKey(hex)) return null;
    final center = cache.projection.hexTopFaceCenter(hex);
    final point = Rect.fromLTWH(center.x, center.y, 0, 0);
    bounds = bounds?.expandToInclude(point) ?? point;
  }
  return bounds;
}
