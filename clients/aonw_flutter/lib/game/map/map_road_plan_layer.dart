import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

import '../../features/map/presentation/map_palette.dart';
import '../../features/map/presentation/map_render_snapshot.dart';
import '../../features/map/presentation/map_road_plan.dart';
import '../../features/map/read_model/map_view.dart';
import '../../features/map/read_model/odd_q_neighbors.dart';
import '../../features/map/read_model/player_map_view.dart';
import 'map_path_regions.dart';
import 'static_map_layers.dart';

enum _Mark { path, site, city }

/// A dashed survey line, diamonds on new construction and a destination
/// ring. Keep the actual road surface and movement orders independent.
final class MapRoadPlanLayer extends Component with HasVisibility {
  MapRoadPlanLayer() : super(priority: 38) {
    isVisible = false;
  }

  MapStaticRenderCache? _cache;
  PlayerMapView? _player;
  MapRoadPlan? _plan;
  MapPathRegions<_Mark> _paths = MapPathRegions.empty();
  final _ink = _stroke(MapPalette.roadConnected, 4);
  final _edge = _stroke(MapPalette.selectionBacking, 8);
  late final _passes = [
    (_Mark.path, _edge),
    (_Mark.path, _ink),
    (_Mark.site, ui.Paint()..color = MapPalette.selectionBacking),
    (_Mark.site, _ink),
    (_Mark.city, _edge),
    (_Mark.city, _ink),
  ];

  static ui.Paint _stroke(ui.Color color, double width) => ui.Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..style = ui.PaintingStyle.stroke;

  @visibleForTesting
  int get debugSiteCount => _siteCount;
  int _siteCount = 0;

  void applySnapshot(MapStaticRenderCache cache, MapRenderSnapshot snapshot) {
    final player = snapshot.player;
    final plan = snapshot.routeReview == null
        ? selectedRoadPlan(snapshot.interaction, player)
        : null;
    if (plan == null) {
      clearLayer();
      return;
    }
    if (_plan == plan &&
        identical(_player, player) &&
        identical(_cache, cache)) {
      return;
    }
    clearLayer();
    final route = [...plan.path, plan.destination];
    if (!_knownPath(cache, player, route)) return;
    _plan = plan;
    _player = player;
    _cache = cache;
    final sites = plan.buildHexes?.toSet();
    final builder = MapPathRegionBuilder<_Mark>(padding: 20);
    var center = _position(cache, route.first);
    for (final next in route.skip(1)) {
      final end = _position(cache, next);
      builder.add(_Mark.path, _dashes(center, end));
      center = end;
    }
    for (final hex in plan.path) {
      if (sites?.contains(hex) ??
          (player.roadAt(hex) == null && player.cityAt(hex) == null)) {
        builder.add(_Mark.site, _diamond(_position(cache, hex)));
        _siteCount++;
      }
    }
    builder.add(
      _Mark.city,
      ui.Path()..addOval(ui.Rect.fromCircle(center: center, radius: 46)),
    );
    _paths = builder.build();
    isVisible = true;
  }

  bool _knownPath(
    MapStaticRenderCache cache,
    PlayerMapView player,
    List<MapHexCoordinate> route,
  ) {
    for (final (index, hex) in route.indexed) {
      if (!cache.tilePaths.containsKey(hex) ||
          player.fog.visibilityAt(hex) == MapFogVisibilityView.hidden ||
          (index > 0 && !oddQNeighbors(route[index - 1]).contains(hex))) {
        return false;
      }
    }
    return true;
  }

  ui.Offset _position(MapStaticRenderCache cache, MapHexCoordinate hex) {
    final point = cache.projection.hexTopFaceCenter(hex);
    return ui.Offset(point.x, point.y);
  }

  ui.Path _diamond(ui.Offset p) => ui.Path()
    ..moveTo(p.dx, p.dy - 11)
    ..lineTo(p.dx + 11, p.dy)
    ..lineTo(p.dx, p.dy + 11)
    ..lineTo(p.dx - 11, p.dy)
    ..close();

  ui.Path _dashes(ui.Offset start, ui.Offset end) {
    final delta = (end - start) / 5;
    final path = ui.Path();
    for (var i = 0; i < 5; i++) {
      final a = start + delta * (i + .17);
      final b = start + delta * (i + .83);
      path
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    return path;
  }

  @override
  void render(ui.Canvas canvas) {
    if (!isVisible) return;
    final zoom = canvas.getTransform()[0].abs();
    _ink.strokeWidth = (3.4 / zoom).clamp(3, 10);
    _edge.strokeWidth = _ink.strokeWidth * 2;
    renderMapPathRegions(canvas, _paths, _passes);
  }

  void clearLayer() {
    if (_plan == null) return;
    _cache = null;
    _player = null;
    _plan = null;
    _paths = MapPathRegions.empty();
    _siteCount = 0;
    isVisible = false;
  }
}
