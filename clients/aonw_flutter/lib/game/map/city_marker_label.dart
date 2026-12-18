part of 'city_map_layer.dart';

/// Cached historical 116 × 18 city label. The star shares the visible
/// nameplate's hit area, including when population is private.
final class _CityMarkerLabel {
  _CityMarkerLabel(
    String name,
    int? population,
    double centerX, {
    required bool hasHealthBar,
    required bool isCapital,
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
    final badgeSpace = _badgeWidth > 0 ? 5 + _badgeWidth : 0.0;
    final starSpace = isCapital ? 2 * _starRadius + 4 : 0.0;
    _name = _layout(
      name.trim().isEmpty ? 'City' : name.trim(),
      const TextStyle(
        color: MapPalette.unitGoldLight,
        fontFamily: 'Cinzel',
        fontSize: 10,
        fontWeight: ui.FontWeight.w700,
        height: 1,
      ),
      maxWidth: math.max(0, 116 - 12 - starSpace - badgeSpace),
    );
    final width = math.min(116.0, 12 + starSpace + _name.width + badgeSpace);
    final lift = hasHealthBar ? MapMarkerHealthBar.verticalFootprint : 0.0;
    _shape = ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(centerX - width / 2, -22 - lift, width, 18),
      const ui.Radius.circular(9),
    );
    final rect = _shape.outerRect;
    if (isCapital) {
      _star = _starPath(ui.Offset(rect.left + 6 + _starRadius, rect.center.dy));
    }
    _nameOffset = ui.Offset(
      rect.left + 6 + starSpace,
      rect.center.dy - _name.height / 2,
    );
  }

  static const _starRadius = 4.2;
  ui.Path? _star;
  late final ui.Offset _nameOffset;
  late final TextPainter _name;
  TextPainter? _population;
  double _badgeWidth = 0;
  late final ui.RRect _shape;

  bool contains(ui.Offset point) => _shape.contains(point);

  static ui.Path _starPath(ui.Offset center) {
    final path = ui.Path();
    for (var index = 0; index < 10; index++) {
      final radius = index.isEven ? _starRadius : _starRadius * 0.47;
      final angle = -math.pi / 2 + index * math.pi / 5;
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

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
    if (_star case final star?) {
      canvas
        ..drawPath(star, fill..color = MapPalette.unitGoldLight)
        ..drawPath(
          star,
          stroke
            ..color = const ui.Color(0x82000000)
            ..strokeWidth = 0.55,
        );
    }
    _name.paint(canvas, _nameOffset);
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
