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

  bool _secondaryFocused = false;
  double? _originX;
  final _beacons = _ReviewBeacons();
  (double, int?, bool, int?)? _layoutKey;

  void focus(MapStaticRenderCache cache, MapRouteReview review) {
    focusedTurn = review.focusedTurn;
    _secondaryFocused = review.secondaryFocused;
    _beacons.update(cache, review);
  }

  bool _isFocused(_StopBadge badge) =>
      _beacons.emphasizes(badge) ||
      (badge.turn == focusedTurn && badge.secondary == _secondaryFocused);

  void applyStops(
    MapStaticRenderCache cache,
    MapRouteReview review,
    bool Function(MapHexCoordinate) visible,
  ) {
    focus(cache, review);
    _originX = review.secondary == null
        ? null
        : mapProjectedTopFaceCenter(cache, review.origin).dx;
    stops = [
      for (final plan in [review, ?review.secondary])
        for (final stop in plan.stops)
          _StopBadge(
            stop,
            mapProjectedTopFaceCenter(cache, stop.coordinate),
            end: stop == plan.stops.last,
            secondary: plan != review,
            risk: MapStopRisk.at(
              stop.coordinate,
              threatened: (hex) => plan.threats.contains(hex) && visible(hex),
              inWithdrawal: (hex) =>
                  plan.withdrawal.contains(hex) && visible(hex),
            ),
          ),
    ];
    isVisible = true;
  }

  ui.Rect? boundsFor(int turn, bool secondary) {
    final rect = stops
        .where((badge) => badge.turn == turn && badge.secondary == secondary)
        .firstOrNull
        ?.rect;
    if (rect == null) return null;
    final zoom = _layoutKey!.$1;
    return ui.Rect.fromPoints(rect.topLeft / zoom, rect.bottomRight / zoom);
  }

  MapReviewHit? stopAt(ui.Offset point, double zoom, MapHexCoordinate? hex) {
    if (!isVisible || _beacons.turn != null) return null;
    _ensureLayout(zoom);
    final logical = point * zoom;
    _StopBadge? nearby;
    for (final badge in stops.reversed) {
      final rect = badge.rect;
      final border = _isFocused(badge) ? 5.0 : 2.0;
      if (rect != null && rect.inflate(border).contains(logical)) {
        return badge.hit;
      }
      if (badge.stop.coordinate == hex) {
        nearby = badge;
      } else if (rect != null && rect.inflate(8).contains(logical)) {
        nearby ??= badge;
      }
    }
    return nearby?.hit;
  }

  @override
  void render(ui.Canvas canvas) {
    if (!isVisible) return;
    final zoom = _reviewZoom(canvas);
    _ensureLayout(zoom);
    final clip = mapCanvasClipBounds(canvas).inflate(130 / zoom);
    canvas.save();
    canvas.scale(1 / zoom);
    // Keep connector lines behind all the number pills.
    for (final badge in stops) {
      if (!clip.contains(badge.center)) continue;
      final point = badge.center * zoom;
      final rect = badge.rect;
      if (rect?.center == point) continue;
      if (rect != null) {
        canvas.drawLine(point, rect.center, _ring..color = badge.accent);
      }
      canvas.drawCircle(point, 4, _fill..color = MapPalette.unitBackground);
      canvas.drawCircle(point, 2.5, _fill..color = badge.accent);
    }
    _beacons.paint(canvas);
    for (final badge in stops) {
      if (!clip.contains(badge.center)) continue;
      if (badge.rect case final rect?) _paintBadge(canvas, badge, rect);
    }
    canvas.restore();
  }

  void _ensureLayout(double zoom) {
    final next = (zoom, focusedTurn, _secondaryFocused, _beacons.turn);
    if (_layoutKey == next) return;
    _layoutKey = next;
    // Keep both destinations and prefer the primary stop at a shared tile.
    // Focusing one label must not swap the two under the pointer.
    final ordered = [
      ...stops.where((s) => s.end),
      ...stops.reversed.where((s) => !s.end && !s.secondary),
      ...stops.reversed.where((s) => !s.end && s.secondary),
    ];
    _layout(zoom, ordered);
    if (ordered.any((s) => s.rect == null && _isFocused(s))) {
      _layout(zoom, [
        ...ordered.where(_isFocused),
        ...ordered.where((s) => !_isFocused(s)),
      ]);
    }
  }

  void _layout(double zoom, List<_StopBadge> ordered) {
    final occupied = _beacons.reserve(zoom);
    for (final badge in ordered) {
      final base = ui.Rect.fromCenter(
        center: badge.center * zoom,
        width: badge.width,
        height: 24,
      );
      badge.rect = _position(base, occupied, zoom);
      if (badge.rect case final rect?) occupied.add(rect.inflate(8));
    }
  }

  void _paintBadge(ui.Canvas canvas, _StopBadge badge, ui.Rect rect) {
    final selected = _isFocused(badge);
    final radius = ui.Radius.circular(badge.secondary ? 5 : 12);
    final pill = ui.RRect.fromRectAndRadius(rect, radius);
    canvas.drawRRect(
      pill.inflate(selected ? 5 : 2),
      _fill..color = MapPalette.unitBackground,
    );
    if (selected) {
      canvas.drawRRect(pill.inflate(3.5), _ring..color = MapPalette.route);
    }
    final backing = badge.secondary
        ? MapPalette.unitOutline
        : MapPalette.withdrawalBacking;
    canvas.drawRRect(pill, _fill..color = badge.end ? badge.accent : backing);
    canvas.drawRRect(pill, _ring..color = badge.accent);
    if (badge.warning) {
      _paintWarning(
        canvas,
        ui.Offset(rect.left + 10, rect.center.dy),
        badge.risk,
      );
    }
    canvas.drawParagraph(
      badge.label,
      rect.center - ui.Offset(badge.warning ? 32 : 40, badge.label.height / 2),
    );
  }

  void _paintWarning(ui.Canvas canvas, ui.Offset center, MapStopRisk risk) {
    final color = risk == MapStopRisk.threat
        ? const ui.Color(0xFFFF766A)
        : MapPalette.unitWarning;
    canvas.drawCircle(center, 8, _fill..color = MapPalette.unitBackground);
    canvas.drawCircle(center, 7, _fill..color = color);
    canvas.drawLine(
      center.translate(0, -4),
      center.translate(0, 1),
      _ring..color = MapPalette.unitBackground,
    );
    canvas.drawCircle(
      center.translate(0, 4),
      1.2,
      _fill..color = MapPalette.unitBackground,
    );
  }

  // At low zoom, two neighboring stops can be closer than the width of
  // a number. Offset the second one and connect it to its actual hex.
  ui.Rect? _position(ui.Rect base, List<ui.Rect> occupied, double zoom) {
    if (!occupied.any(base.overlaps)) return base;
    // A warning pin with a three-digit turn is wider than a plain number.
    // Reserve room for it on either side of a shared stop at overview zoom.
    final move = math.max(44.0, base.width + 10);
    // At a crowded fork, try moving along the march first. A vertical
    // offset can put an arrival behind the panels on short viewports.
    final origin = _originX;
    if (origin != null && (base.center.dx - origin * zoom).abs() >= move) {
      final dx = origin * zoom < base.center.dx ? -move : move;
      final inward = base.translate(dx, 0);
      if (!occupied.any(inward.overlaps)) return inward;
    }
    for (final x in [0.0, move, -move]) {
      for (final y in const [0.0, -33.0, 33.0]) {
        final candidate = base.translate(x, y);
        if (!occupied.any(candidate.overlaps)) return candidate;
      }
    }
    return null;
  }

  void clear() {
    for (final badge in stops) {
      badge.label.dispose();
    }
    stops = const [];
    focusedTurn = null;
    _beacons.clear();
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
  _StopBadge(
    this.stop,
    this.center, {
    required this.end,
    required this.secondary,
    required this.risk,
  }) : label =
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
  final bool secondary;
  final MapStopRisk risk;

  MapReviewHit get hit => (coordinate: stop.coordinate, secondary: secondary);
  bool get warning => risk != MapStopRisk.clear;
  ui.Color get accent =>
      secondary ? MapPalette.routeSecondary : MapPalette.withdrawalTarget;
  final ui.Paragraph label;
  ui.Rect? rect;
  double get width =>
      math.max(24.0, label.maxIntrinsicWidth.ceilToDouble() + 12) +
      (warning ? 16 : 0);
}
