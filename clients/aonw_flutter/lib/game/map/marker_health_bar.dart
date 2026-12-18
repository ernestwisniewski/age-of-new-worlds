import 'dart:ui' as ui;

import '../../features/map/presentation/map_palette.dart';

/// The archived city and unit markers share a four-pixel bar and a six-pixel
/// gap. Each caller reuses the fill and stroke paints from its own layer.
abstract final class MapMarkerHealthBar {
  static const _healthHeight = 4.0;
  static const verticalFootprint = _healthHeight + 6;
  static const _strokeWidth = 1.0;
  static final _healthBackdropPaint = ui.Paint()
    ..color = MapPalette.unitHealthBackdrop;

  static ui.RRect shape({
    required double centerX,
    required double top,
    required double width,
  }) => ui.RRect.fromRectAndRadius(
    ui.Rect.fromLTWH(
      centerX - width / 2,
      top - verticalFootprint,
      width,
      _healthHeight,
    ),
    const ui.Radius.circular(_healthHeight / 2),
  );

  static void paint(
    ui.Canvas canvas,
    ui.RRect outer,
    double fraction, {
    required ui.Paint fillPaint,
    required ui.Paint strokePaint,
  }) {
    final inner = outer.outerRect.deflate(_strokeWidth);
    final fill = ui.Rect.fromLTWH(
      inner.left,
      inner.top,
      inner.width * fraction,
      inner.height,
    );
    canvas
      ..drawRRect(outer, _healthBackdropPaint)
      ..drawRRect(
        ui.RRect.fromRectAndRadius(fill, ui.Radius.circular(inner.height / 2)),
        fillPaint..color = _healthColor(fraction),
      )
      ..drawRRect(
        outer,
        strokePaint
          ..color = MapPalette.unitTextBright.withAlpha(220)
          ..strokeWidth = 1,
      );
  }

  static ui.Color _healthColor(double fraction) {
    if (fraction >= 0.5) {
      return ui.Color.lerp(
        MapPalette.unitWarning,
        MapPalette.unitSuccess,
        (fraction - 0.5) / 0.5,
      )!;
    }
    return ui.Color.lerp(
      MapPalette.unitDanger,
      MapPalette.unitWarning,
      fraction / 0.5,
    )!;
  }
}
