part of 'flame_map_camera.dart';

extension FlameMapCameraProjection on FlameMapCameraController {
  /// Flame clips the world to this viewport before cinematic projection.
  Rect get visibleWorldBounds {
    final transform = _transform;
    if (transform == null) return Rect.zero;
    final width = transform.viewport.width / transform.zoom;
    final height = transform.viewport.height / transform.zoom;
    return Rect.fromLTWH(
      transform.worldCenter.x + _combatOffset - width / 2,
      transform.worldCenter.y - height / 2,
      width,
      height,
    );
  }

  Rect get cinematicClipBounds => _cinematicProjection.clipBounds;

  bool get cinematicEnabled => _cinematicEnabled;

  Float64List? get cinematicMatrix =>
      _cinematicEnabled ? _cinematicProjection.matrix : null;

  bool setCinematicEnabled(bool enabled) {
    if (_cinematicEnabled == enabled) return false;
    _cinematicEnabled = enabled;
    return true;
  }

  /// Apply a transient displacement in world units. The base transform still
  /// owns pan, follow and zoom, so cancelling a shake preserves user input.
  void setCombatOffset(double offset) {
    if (_combatOffset == offset) return;
    _combatOffset = offset;
    final transform = _transform;
    if (transform != null) {
      _camera.viewfinder.position = _visualCenter(transform);
    }
  }

  Vector2 _visualCenter(MapCameraTransform transform) =>
      Vector2(transform.worldCenter.x + _combatOffset, transform.worldCenter.y);

  AonwPoint projectScreenPoint(AonwPoint point) {
    final shifted = _combatOffset == 0
        ? point
        : (x: point.x - _combatOffset * zoom, y: point.y);
    return _cinematicEnabled ? _cinematicProjection.project(shifted) : shifted;
  }

  AonwPoint _unprojectScreenPoint(AonwPoint point) =>
      _cinematicEnabled ? _cinematicProjection.unproject(point) : point;
}
