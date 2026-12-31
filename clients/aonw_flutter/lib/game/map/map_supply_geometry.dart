part of 'map_supply_layer.dart';

/// The simulation has already resolved membership, ownership and blockades.
/// Only visibility, bounds and delivery-path continuity are checked here.
final class _SupplyGeometry {
  _SupplyGeometry(this.cache, this.player, this.supply);

  final MapStaticRenderCache cache;
  final PlayerMapView player;
  final ArmySupplyMapView supply;
  final paths = MapPathRegionBuilder<_Ink>(padding: 12);
  final badges = <_Badge>[];

  bool _known(MapHexCoordinate hex) =>
      cache.tilePaths.containsKey(hex) &&
      player.fog.visibilityAt(hex) != MapFogVisibilityView.hidden;

  void build(UnitActionOptionsView options) {
    for (final hex in supply.city.where(_known)) {
      _area(hex, road: false);
    }
    for (final hex in supply.road.where(_known)) {
      _area(hex, road: true);
    }
    final valid = _validPath(options);
    if (valid) _delivery(options.supply!.status);
    _roadWarnings();
    // A city's blocked dispatch road can lie beside the delivery path.
    final selected = valid && options.supply!.status == ArmySupplyStatusView.cut
        ? supply.pathBlockades.toSet()
        : const <MapHexCoordinate>{};
    for (final hex in supply.blockades.where(_visible)) {
      _badge(
        hex,
        selected.contains(hex) ? _Symbol.pathBlockade : _Symbol.blockade,
      );
    }
    _cutUnits();
  }

  // Inset the warnings to leave the outer delivery coverage edges readable.
  void _roadWarnings() {
    for (final hex in supply.disconnectedRoads.where(_known)) {
      if (supply.blockades.contains(hex) && !_visible(hex)) continue;
      paths.add(
        _Ink.disconnected,
        mapProjectedTopFacePath(cache, hex, scale: .82),
      );
    }
    for (final hex in supply.threatened.where(_known)) {
      final corners = mapProjectedTopFaceCorners(cache, hex, scale: .82);
      final outline = ui.Path();
      for (var index = 0; index < 6; index++) {
        _dashes(outline, corners[index], corners[(index + 1) % 6], 2);
      }
      paths.add(_Ink.threatened, outline);
      _badge(hex, _Symbol.threat);
    }
  }

  void _cutUnits() {
    final marked = <MapHexCoordinate>{};
    for (final unit in visibleCutUnits(supply, player)) {
      if (cache.tilePaths.containsKey(unit.coordinate) &&
          marked.add(unit.coordinate)) {
        _badge(unit.coordinate, _Symbol.cutUnit);
      }
    }
  }

  /// Mint dots distinguish proposed movement from a supply delivery or cut.
  void addRecovery(ArmySupplyRecoveryView plan) {
    final path = plan.path;
    if (!path.every(_visible)) return;
    var start = mapProjectedTopFaceCenter(cache, path.first);
    for (final hex in path.skip(1)) {
      final end = mapProjectedTopFaceCenter(cache, hex);
      final dots = ui.Path();
      final step = (end - start) / 5;
      for (var index = 0; index < 5; index++) {
        dots.addOval(
          ui.Rect.fromCircle(center: start + step * (index + .5), radius: 2.8),
        );
      }
      paths.add(_Ink.recovery, dots);
      start = end;
    }
    _badge(plan.target, _Symbol.heal);
  }

  bool _visible(MapHexCoordinate hex) =>
      cache.tilePaths.containsKey(hex) &&
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;

  void _area(MapHexCoordinate hex, {required bool road}) {
    final corners = mapProjectedTopFaceCorners(cache, hex);
    paths.add(road ? _Ink.road : _Ink.city, mapPathFromCorners(corners));
    if (road) paths.add(_Ink.hatch, _hatch(corners));
    final neighbors = oddQNeighbors(hex);
    final edge = ui.Path();
    var exposed = false;
    for (var i = 0; i < 6; i++) {
      final next = (i + 1) % 6;
      final neighbor = neighbors[next];
      // A city owns the shared border with road-only coverage.
      if (_known(neighbor) &&
          (supply.city.contains(neighbor) ||
              (road && supply.road.contains(neighbor)))) {
        continue;
      }
      edge
        ..moveTo(corners[i].dx, corners[i].dy)
        ..lineTo(corners[next].dx, corners[next].dy);
      exposed = true;
    }
    if (exposed) paths.add(road ? _Ink.roadEdge : _Ink.cityEdge, edge);
  }

  ui.Path _hatch(List<ui.Offset> corners) {
    final center = (corners[0] + corners[3]) / 2;
    final path = ui.Path();
    for (final x in [-24.0, 0.0, 24.0]) {
      path
        ..moveTo(center.dx + x - 10, center.dy + 15)
        ..lineTo(center.dx + x + 10, center.dy - 15);
    }
    return path;
  }

  bool _validPath(UnitActionOptionsView options) {
    final path = supply.path;
    if (path.isEmpty ||
        player.cityAt(path.first)?.ownerPlayerId != player.actorPlayerId ||
        player.controlledUnitById(options.unitId)?.coordinate != path.last) {
      return false;
    }
    for (final (index, hex) in path.indexed) {
      if (!_known(hex)) return false;
      if (index > 0 && !oddQNeighbors(path[index - 1]).contains(hex)) {
        return false;
      }
    }
    return true;
  }

  void _delivery(ArmySupplyStatusView status) {
    final path = supply.path;
    final cut = status == ArmySupplyStatusView.cut;
    _badge(path.first, _Symbol.city);
    if (!cut) _badge(path.last, _Symbol.heal);
    var start = mapProjectedTopFaceCenter(cache, path.first);
    for (final hex in path.skip(1)) {
      final end = mapProjectedTopFaceCenter(cache, hex);
      if (cut) {
        final segment = ui.Path();
        _dashes(segment, start, end, 4);
        paths.add(_Ink.cut, segment);
      } else {
        paths.add(
          _Ink.delivery,
          ui.Path()
            ..moveTo(start.dx, start.dy)
            ..lineTo(end.dx, end.dy),
        );
      }
      start = end;
    }
  }

  // A generous gap remains visible at the minimum camera zoom, even on
  // short vertical edges in the perspective projection.
  void _dashes(ui.Path path, ui.Offset start, ui.Offset end, int count) {
    final step = (end - start) / count.toDouble();
    for (var i = 0; i < count; i++) {
      final a = start + step * (i + .23);
      final b = start + step * (i + .77);
      path
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
  }

  void _badge(MapHexCoordinate hex, _Symbol icon) {
    badges.add((center: mapProjectedTopFaceCenter(cache, hex), icon: icon));
  }
}
