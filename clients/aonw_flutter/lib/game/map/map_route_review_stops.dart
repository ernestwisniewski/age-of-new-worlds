part of 'map_route_layer.dart';

/// Pins use screen-sized text even when the map is zoomed out. Reuse laid
/// out paragraphs while panning and moving focus between scheduled stops.
final class _ReviewMarkers extends Component with HasVisibility {
  _ReviewMarkers() : super(priority: 72) {
    isVisible = false;
  }

  List<_StopBadge> stops = const [];
  int? focusedTurn;
  final _fill = ui.Paint();
  final _ring = _reviewStroke(MapPalette.withdrawalTarget, 2);

  void applyStops(MapStaticRenderCache cache, MapRouteReview review) {
    focusedTurn = review.focusedTurn;
    stops = [
      for (final stop in review.stops)
        _StopBadge(
          stop,
          mapProjectedTopFaceCenter(cache, stop.coordinate),
          stop == review.stops.last,
        ),
    ];
    isVisible = true;
  }

  (double, int?)? _layoutKey;

  ui.Rect? boundsFor(int turn) {
    final rect = stops.where((badge) => badge.turn == turn).firstOrNull?.rect;
    if (rect == null) return null;
    final zoom = _layoutKey!.$1;
    return ui.Rect.fromPoints(rect.topLeft / zoom, rect.bottomRight / zoom);
  }

  MapHexCoordinate? stopAt(
    ui.Offset point,
    double zoom,
    MapHexCoordinate? hex,
  ) {
    if (!isVisible) return null;
    if (_layoutKey != (zoom, focusedTurn)) _layout(zoom);
    final logical = point * zoom;
    MapHexCoordinate? nearby;
    for (final badge in stops.reversed) {
      final rect = badge.rect;
      final coordinate = badge.stop.coordinate;
      final border = badge.turn == focusedTurn ? 5.0 : 2.0;
      if (rect != null && rect.inflate(border).contains(logical)) {
        return coordinate;
      }
      if (coordinate == hex) {
        nearby = coordinate;
      } else if (rect != null && rect.inflate(8).contains(logical)) {
        nearby ??= coordinate;
      }
    }
    return nearby;
  }

  @override
  void render(ui.Canvas canvas) {
    if (!isVisible) return;
    final zoom = _reviewZoom(canvas);
    if (_layoutKey != (zoom, focusedTurn)) _layout(zoom);
    final clip = mapCanvasClipBounds(canvas).inflate(72 / zoom);
    canvas.save();
    canvas.scale(1 / zoom);
    // Keep connector lines behind all the number pills.
    for (final badge in stops) {
      if (!clip.contains(badge.center)) continue;
      final point = badge.center * zoom;
      final rect = badge.rect;
      if (rect?.center == point) continue;
      if (rect != null) {
        canvas.drawLine(
          point,
          rect.center,
          _ring..color = MapPalette.withdrawalTarget,
        );
      }
      canvas.drawCircle(point, 4, _fill..color = MapPalette.unitBackground);
      canvas.drawCircle(point, 2.5, _fill..color = MapPalette.withdrawalTarget);
    }
    for (final badge in stops) {
      if (!clip.contains(badge.center)) continue;
      if (badge.rect case final rect?) _paintBadge(canvas, badge, rect);
    }
    canvas.restore();
  }

  void _layout(double zoom) {
    _layoutKey = (zoom, focusedTurn);
    final occupied = <ui.Rect>[];
    // Keep label positions stable during pan. Give the selected stop and
    // destination priority when crowded at overview zoom.
    final selected = focusedTurn == null
        ? null
        : stops.where((badge) => badge.turn == focusedTurn).firstOrNull;
    for (final badge in [
      ?selected,
      ...stops.reversed.where((badge) => badge != selected),
    ]) {
      final base = ui.Rect.fromCenter(
        center: badge.center * zoom,
        width: badge.width,
        height: 24,
      );
      badge.rect = _position(base, occupied);
      if (badge.rect case final rect?) {
        occupied.add(rect.inflate(badge == selected ? 8 : 5));
      }
    }
  }

  void _paintBadge(ui.Canvas canvas, _StopBadge badge, ui.Rect rect) {
    final selected = badge.turn == focusedTurn;
    final pill = ui.RRect.fromRectAndRadius(rect, const ui.Radius.circular(12));
    canvas.drawRRect(
      pill.inflate(selected ? 5 : 2),
      _fill..color = MapPalette.unitBackground,
    );
    if (selected) {
      canvas.drawRRect(pill.inflate(3.5), _ring..color = MapPalette.route);
    }
    final green = MapPalette.withdrawalTarget;
    canvas.drawRRect(
      pill,
      _fill..color = badge.end ? green : MapPalette.withdrawalBacking,
    );
    canvas.drawRRect(pill, _ring..color = green);
    canvas.drawParagraph(
      badge.label,
      rect.center - ui.Offset(40, badge.label.height / 2),
    );
  }

  // At low zoom, two neighboring stops can be closer than the width of
  // a number. Offset the second one and connect it to its actual hex.
  ui.Rect? _position(ui.Rect base, List<ui.Rect> occupied) {
    for (final offset in const [
      ui.Offset.zero,
      ui.Offset(0, -33),
      ui.Offset(0, 33),
      ui.Offset(44, 0),
      ui.Offset(-44, 0),
      ui.Offset(38, -33),
      ui.Offset(-38, -33),
      ui.Offset(38, 33),
      ui.Offset(-38, 33),
    ]) {
      final candidate = base.shift(offset);
      if (!occupied.any(candidate.overlaps)) return candidate;
    }
    return null;
  }

  void clear() {
    for (final badge in stops) {
      badge.label.dispose();
    }
    stops = const [];
    focusedTurn = null;
    _layoutKey = null;
    isVisible = false;
  }

  @override
  void onRemove() {
    clear();
    super.onRemove();
  }
}

final class _StopBadge {
  _StopBadge(this.stop, this.center, this.end)
    : label =
          (ui.ParagraphBuilder(
                  ui.ParagraphStyle(
                    fontFamily: AonwTypography.bodyFamily,
                    fontSize: 14,
                    fontWeight: ui.FontWeight.w800,
                    textAlign: ui.TextAlign.center,
                    height: 1,
                  ),
                )
                ..pushStyle(
                  ui.TextStyle(
                    color: end ? MapPalette.unitBackground : MapPalette.route,
                  ),
                )
                ..addText('${stop.turn}'))
              .build()
            ..layout(const ui.ParagraphConstraints(width: 80));

  final MapRouteStop stop;
  int get turn => stop.turn;
  final ui.Offset center;
  final bool end;
  final ui.Paragraph label;
  ui.Rect? rect;
  double get width => math.max(24, label.maxIntrinsicWidth.ceilToDouble() + 12);
}
