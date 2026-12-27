part of 'map_route_layer.dart';

/// Exact end-of-turn positions stay anchored to the map. Only their number
/// labels may move aside. At a shared position both outlines remain visible.
final class _ReviewBeacons {
  int? turn;
  ui.Offset _first = ui.Offset.zero;
  ui.Offset _second = ui.Offset.zero;
  late ui.RRect _circle;
  late ui.RRect _square;
  final _fill = ui.Paint();
  final _rim = _reviewStroke(MapPalette.withdrawalTarget, 2.5);

  void update(MapStaticRenderCache cache, MapRouteReview review) {
    final other = review.secondary;
    final next = review.simulationTurn;
    if (other == null || next == null) {
      clear();
      return;
    }
    if (turn == next) return;
    turn = next;
    _first = mapProjectedTopFaceCenter(cache, review.positionAt(next));
    _second = mapProjectedTopFaceCenter(cache, other.positionAt(next));
  }

  bool emphasizes(_StopBadge badge) {
    final current = turn;
    if (current == null) return false;
    // The faster unit stays at its destination until the comparison ends.
    return badge.turn == current || (badge.end && badge.turn < current);
  }

  List<ui.Rect> reserve(double zoom) {
    if (turn == null) return [];
    final a = _first * zoom;
    final b = _second * zoom;
    final shared = a == b;
    final delta = a - b;
    final space = math.max(delta.dx.abs(), delta.dy.abs());
    final radius = shared ? 9.0 : ((space - 4) / 2).clamp(4.0, 11.0);
    _circle = ui.RRect.fromRectAndRadius(
      ui.Rect.fromCircle(center: a, radius: radius),
      ui.Radius.circular(radius),
    );
    _square = ui.RRect.fromRectAndRadius(
      ui.Rect.fromCircle(center: b, radius: shared ? 15.0 : radius),
      const ui.Radius.circular(3),
    );
    return [
      if (!shared) _circle.outerRect.inflate(6),
      _square.outerRect.inflate(6),
    ];
  }

  void paint(ui.Canvas canvas) {
    if (turn == null) return;
    _paintPosition(canvas, _square, MapPalette.routeSecondary);
    _paintPosition(canvas, _circle, MapPalette.withdrawalTarget);
  }

  void _paintPosition(ui.Canvas canvas, ui.RRect ring, ui.Color color) {
    canvas.drawRRect(ring.inflate(3), _fill..color = MapPalette.unitBackground);
    canvas.drawRRect(ring, _rim..color = color);
    canvas.drawRRect(ring.deflate(ring.width * .32), _fill..color = color);
  }

  void clear() => turn = null;
}
