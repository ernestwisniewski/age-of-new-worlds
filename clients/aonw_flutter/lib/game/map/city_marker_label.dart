part of 'city_map_layer.dart';

/// Cached historical 116 × 18 city label. Only the recipient's population is
/// available. Never infer a capital from order or a health ratio from raw HP.
final class _CityMarkerLabel {
  _CityMarkerLabel(
    String name,
    int? population,
    double centerX, {
    required bool hasHealthBar,
  }) {
    if (population != null) {
      _population = _layout(
        population.toString(),
        const TextStyle(
          color: MapPalette.unitBackground,
          fontFamily: 'Lato',
          fontSize: 10,
          fontWeight: ui.FontWeight.w800,
          fontFeatures: [ui.FontFeature.tabularFigures()],
          height: 1,
        ),
      );
      _badgeWidth = math.max(18, _population!.width + 8);
    }
    final reserved = _badgeWidth > 0 ? 5 + _badgeWidth : 0.0;
    _name = _layout(
      name.trim().isEmpty ? 'City' : name.trim(),
      const TextStyle(
        color: MapPalette.unitGoldLight,
        fontFamily: 'Cinzel',
        fontSize: 10,
        fontWeight: ui.FontWeight.w700,
        height: 1,
      ),
      maxWidth: math.max(0, 116 - 12 - reserved),
    );
    final width = math.min(116.0, 12 + _name.width + reserved);
    final lift = hasHealthBar ? MapMarkerHealthBar.verticalFootprint : 0.0;
    _shape = ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(centerX - width / 2, -22 - lift, width, 18),
      const ui.Radius.circular(9),
    );
  }

  late final TextPainter _name;
  TextPainter? _population;
  double _badgeWidth = 0;
  late final ui.RRect _shape;

  bool contains(ui.Offset point) => _shape.contains(point);

  static TextPainter _layout(
    String text,
    TextStyle style, {
    double? maxWidth,
  }) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: ui.TextDirection.ltr,
    maxLines: 1,
    ellipsis: maxWidth == null ? null : '...',
  )..layout(maxWidth: maxWidth ?? double.infinity);

  void paint(ui.Canvas canvas, ui.Color owner, MapMarkerPulse pulse) {
    final rect = _shape.outerRect;
    const radius = ui.Radius.circular(9);
    final fill = MapCityComponent._fill;
    final stroke = MapCityComponent._stroke;
    canvas
      ..drawRRect(
        ui.RRect.fromRectAndRadius(rect.shift(const ui.Offset(0, 1.5)), radius),
        fill..color = const ui.Color(0x82000000),
      )
      ..drawRRect(
        _shape,
        fill..color = MapPalette.unitBackground.withAlpha(220),
      );
    final t = pulse.value;
    if (pulse.active) {
      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(
          rect.inflate(1.3 + t),
          ui.Radius.circular(10.3 + t),
        ),
        stroke
          ..color = owner.withAlpha(30 + (60 * t).round())
          ..strokeWidth = 1 + t * 0.55,
      );
    }
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(rect.deflate(0.5), radius),
      stroke
        ..color = pulse.active
            ? MapPalette.unitTextBright.withAlpha(220 + (27 * t).round())
            : owner.withAlpha(220)
        ..strokeWidth = pulse.active ? 1.05 + t * 0.35 : 1,
    );
    _name.paint(
      canvas,
      ui.Offset(rect.left + 6, rect.center.dy - _name.height / 2),
    );
    if (_population case final value?) {
      final badge = ui.Rect.fromLTWH(
        rect.right - 6 - _badgeWidth,
        rect.top + 3,
        _badgeWidth,
        12,
      );
      canvas.drawRRect(
        ui.RRect.fromRectAndRadius(badge, const ui.Radius.circular(6)),
        fill..color = owner.withAlpha(245),
      );
      value.paint(
        canvas,
        badge.center.translate(-value.width / 2, -value.height / 2),
      );
    }
  }

  void dispose() {
    _name.dispose();
    _population?.dispose();
  }
}
