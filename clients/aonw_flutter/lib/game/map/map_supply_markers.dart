part of 'map_supply_layer.dart';

typedef _Badge = ({ui.Offset center, _Symbol icon});
typedef _Destination = ({ui.Offset center, SupplyCoverage coverage});

enum _Symbol {
  city(MapPalette.unitSuccess, ui.Offset(-32, 13)),
  heal(MapPalette.objectiveComplete, ui.Offset(32, 13)),
  blockade(MapPalette.roadBlockade, ui.Offset(30, -16)),
  pathBlockade(MapPalette.roadBlockade, ui.Offset(30, -16)),
  cutUnit(MapPalette.roadBlockade, ui.Offset(-30, -18)),
  threat(MapPalette.unitWarning, ui.Offset(-30, -18)),
  direct(MapPalette.unitSuccess, ui.Offset(32, -11)),
  road(MapPalette.routeSecondary, ui.Offset(32, -11)),
  missing(MapPalette.unitWarning, ui.Offset(32, -11)),
  unknown(MapPalette.unitTextBright, ui.Offset(32, -11));

  const _Symbol(this.accent, this.offset);

  final ui.Color accent;
  final ui.Offset offset;
}

/// Off-center symbols avoid the unit sprite, road surface and route target.
/// Their size stays readable on zoomed-out devices without growing over units.
final class _SupplyMarkers extends Component with HasVisibility {
  _SupplyMarkers() : super(priority: 73) {
    isVisible = false;
  }

  List<_Badge> fixed = const [];
  _Destination? destination;
  int rendered = 0;
  final _fill = ui.Paint()..color = MapPalette.unitSurfaceDeep;
  final _blocked = ui.Paint()..color = MapPalette.roadBlockade;
  final _rim = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.8;
  final _ink = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 2.4
    ..strokeJoin = ui.StrokeJoin.round
    ..strokeCap = ui.StrokeCap.round;

  static final _city = ui.Path()
    ..moveTo(-5, 5)
    ..lineTo(-5, -5)
    ..lineTo(-2, -5)
    ..lineTo(-2, -2)
    ..lineTo(2, -2)
    ..lineTo(2, -5)
    ..lineTo(5, -5)
    ..lineTo(5, 5)
    ..close()
    ..moveTo(0, 5)
    ..lineTo(0, 2);
  static final _question = ui.Path()
    ..moveTo(-3.5, -3.2)
    ..cubicTo(-3.5, -8, 4, -7, 3.5, -3)
    ..cubicTo(3.2, -.5, 0, -.5, 0, 1.4);

  @override
  void render(ui.Canvas canvas) {
    rendered = 0;
    if (!isVisible) return;
    final zoom = canvas.getTransform()[0].abs();
    if (zoom == 0) return;
    // Keep adjacent badges distinct on the compressed north/south axis.
    final radius = (zoom * 11).clamp(7.5, 13.0);
    final scale = (radius / (zoom * 11)).clamp(0.2, 2.4);
    final clip = mapCanvasClipBounds(canvas).inflate(15 * scale);
    for (final badge in fixed) {
      final center = badge.center + badge.icon.offset;
      if (clip.contains(center)) _paint(canvas, center, badge.icon, scale);
    }
    if (destination case final target?) {
      final icon = switch (target.coverage) {
        SupplyCoverage.city => _Symbol.direct,
        SupplyCoverage.road => _Symbol.road,
        SupplyCoverage.none => _Symbol.missing,
        SupplyCoverage.unknown => _Symbol.unknown,
      };
      final center = target.center + icon.offset;
      if (clip.contains(center)) _paint(canvas, center, icon, scale);
    }
  }

  void _background(ui.Canvas canvas, _Symbol icon) {
    _rim.color = icon.accent;
    if (icon == _Symbol.pathBlockade) {
      canvas
        ..drawCircle(ui.Offset.zero, 13, _fill)
        ..drawCircle(ui.Offset.zero, 13, _rim)
        ..drawCircle(ui.Offset.zero, 10.2, _blocked);
      _ink.color = MapPalette.unitSurfaceDeep;
    } else {
      canvas
        ..drawCircle(ui.Offset.zero, 11, _fill)
        ..drawCircle(ui.Offset.zero, 10.2, _rim);
      _ink.color = icon.accent;
    }
  }

  void _paint(ui.Canvas canvas, ui.Offset center, _Symbol icon, double scale) {
    rendered++;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale);
    _background(canvas, icon);
    switch (icon) {
      case _Symbol.city:
        canvas.drawPath(_city, _ink);
      case _Symbol.heal || _Symbol.direct || _Symbol.road:
        canvas
          ..drawLine(const ui.Offset(-5, 0), const ui.Offset(5, 0), _ink)
          ..drawLine(const ui.Offset(0, -5), const ui.Offset(0, 5), _ink);
      case _Symbol.missing || _Symbol.cutUnit:
        canvas.drawLine(const ui.Offset(-5, 0), const ui.Offset(5, 0), _ink);
      case _Symbol.blockade || _Symbol.pathBlockade:
        canvas
          ..drawLine(const ui.Offset(-4, -4), const ui.Offset(4, 4), _ink)
          ..drawLine(const ui.Offset(-4, 4), const ui.Offset(4, -4), _ink);
      case _Symbol.threat || _Symbol.unknown:
        if (icon == _Symbol.unknown) {
          canvas.drawPath(_question, _ink);
        } else {
          canvas.drawLine(const ui.Offset(0, -5), const ui.Offset(0, 1), _ink);
        }
        canvas.drawLine(const ui.Offset(0, 5), const ui.Offset(0, 5.2), _ink);
    }
    canvas.restore();
  }

  void clear() {
    fixed = const [];
    destination = null;
    rendered = 0;
    isVisible = false;
  }
}
