part of 'city_management_overlay_layer.dart';

enum _YieldBadgeKind { food, production, gold, defense, empty }

final class _YieldBadge {
  const _YieldBadge(this.kind, this.value, this.color);

  final _YieldBadgeKind kind;
  final String value;
  final ui.Color color;
}

extension _MapCityManagementOverlayRendering
    on MapCityManagementOverlayLayerComponent {
  void _renderCityManagement(ui.Canvas canvas) {
    final clip = mapCanvasClipBounds(canvas);
    for (final hex in _hexes) {
      if (!clip.overlaps(hex.bounds)) continue;
      canvas.drawPicture(hex.picture);
      _renderedHexCount += 1;
    }
  }

  void _paintManagementHex(ui.Canvas canvas, _CityManagementHexGeometry hex) {
    final color = _managementColor(hex.kind);
    canvas
      ..drawPath(
        hex.path,
        ui.Paint()
          ..color = color.withAlpha(
            _visibleAlpha(_managementFillAlpha(hex.kind)),
          ),
      )
      ..drawPath(
        hex.path,
        ui.Paint()
          ..color = color.withAlpha(
            _visibleAlpha(
              hex.kind == MapCityManagementHexKind.workedLocked ? 110 : 245,
            ),
          )
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = _managementStrokeWidth(hex.kind)
          ..strokeCap = ui.StrokeCap.round
          ..strokeJoin = ui.StrokeJoin.round,
      );
    if (_dimmed) return;
    final tileYield = hex.tileYield;
    final assignment =
        hex.kind != MapCityManagementHexKind.growthCandidate &&
        hex.kind != MapCityManagementHexKind.growthRecommended;
    if (assignment) _drawAssignment(canvas, hex, color);
    if (tileYield != null) {
      _drawYieldBadges(canvas, hex, tileYield, color, belowMarker: assignment);
    }
  }

  ui.Color _managementColor(MapCityManagementHexKind kind) => switch (kind) {
    MapCityManagementHexKind.growthRecommended => AonwColorTokens.info,
    MapCityManagementHexKind.growthCandidate => AonwColorTokens.warning,
    MapCityManagementHexKind.workedManual => AonwColorTokens.warning,
    MapCityManagementHexKind.workedAuto => AonwColorTokens.successLight,
    MapCityManagementHexKind.workedIdle => AonwColorTokens.info,
    MapCityManagementHexKind.workedLocked => AonwColorTokens.textSecondary,
  };

  int _managementFillAlpha(MapCityManagementHexKind kind) => switch (kind) {
    MapCityManagementHexKind.growthRecommended ||
    MapCityManagementHexKind.growthCandidate => 90,
    MapCityManagementHexKind.workedManual => 94,
    MapCityManagementHexKind.workedAuto => 68,
    MapCityManagementHexKind.workedIdle => 30,
    MapCityManagementHexKind.workedLocked => 12,
  };

  double _managementStrokeWidth(MapCityManagementHexKind kind) =>
      switch (kind) {
        MapCityManagementHexKind.growthRecommended ||
        MapCityManagementHexKind.workedManual => 2.8,
        _ => 1.5,
      };

  int _visibleAlpha(int alpha) => _dimmed && alpha > 60 ? 60 : alpha;

  // Offset from the resource and hover marker in the centre of each tile.
  // These vectors are recorded once, along with the hex, in its cached picture.
  void _drawAssignment(
    ui.Canvas canvas,
    _CityManagementHexGeometry hex,
    ui.Color color,
  ) {
    final center = hex.center + const ui.Offset(-22, -13);
    final stroke = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = ui.StrokeCap.round
      ..strokeJoin = ui.StrokeJoin.round;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawCircle(
        ui.Offset.zero,
        11,
        ui.Paint()..color = AonwColorTokens.surface,
      )
      ..drawCircle(ui.Offset.zero, 10.5, stroke);
    switch (hex.kind) {
      case MapCityManagementHexKind.workedManual:
        canvas
          ..drawPath(
            ui.Path()
              ..moveTo(-4, -5)
              ..lineTo(4, -5)
              ..moveTo(3, -5)
              ..lineTo(3, -1)
              ..lineTo(5, 1.5)
              ..lineTo(-5, 1.5)
              ..lineTo(-3, -1)
              ..lineTo(-3, -5),
            stroke,
          )
          ..drawLine(const ui.Offset(0, 1.5), const ui.Offset(0, 6), stroke);
      case MapCityManagementHexKind.workedAuto:
        final arrow = ui.Path()
          ..moveTo(-5.3, -1)
          ..cubicTo(-4, -6.5, 2.8, -7, 5, -2)
          ..lineTo(5, -5.2)
          ..moveTo(5, -2)
          ..lineTo(1.7, -2);
        canvas
          ..drawPath(arrow, stroke)
          ..scale(-1, -1)
          ..drawPath(arrow, stroke);
      case MapCityManagementHexKind.workedIdle:
        canvas
          ..drawLine(const ui.Offset(-5, 0), const ui.Offset(5, 0), stroke)
          ..drawLine(const ui.Offset(0, -5), const ui.Offset(0, 5), stroke);
      case MapCityManagementHexKind.workedLocked:
        canvas
          ..drawPath(
            ui.Path()
              ..moveTo(-3, -1)
              ..lineTo(-3, -3)
              ..cubicTo(-3, -7, 3, -7, 3, -3)
              ..lineTo(3, -1),
            stroke,
          )
          ..drawRRect(
            ui.RRect.fromRectAndRadius(
              const ui.Rect.fromLTRB(-4.5, -1, 4.5, 5.5),
              const ui.Radius.circular(1.5),
            ),
            stroke,
          );
      case MapCityManagementHexKind.growthCandidate ||
          MapCityManagementHexKind.growthRecommended:
        throw StateError('Growth candidates have yield badges.');
    }
    canvas.restore();
  }

  void _drawYieldBadges(
    ui.Canvas canvas,
    _CityManagementHexGeometry hex,
    YieldValueView value,
    ui.Color outlineColor, {
    required bool belowMarker,
  }) {
    final center = hex.center;
    final badges = _yieldBadges(value);
    final rows = badges.length <= 2
        ? [badges]
        : [badges.take(2).toList(), badges.skip(2).toList()];
    const badgeHeight = 15.0;
    const gap = 2.5;
    const rowGap = 2.0;
    final rowWidths = [
      for (final row in rows)
        row.fold<double>(0, (sum, badge) => sum + _badgeWidth(badge)) +
            gap * (row.length - 1),
    ];
    final totalHeight = rows.length * badgeHeight + rowGap * (rows.length - 1);
    // Keep the pin and automation symbols visible above one or two rows.
    var top = belowMarker
        ? center.dy + (rows.length == 1 ? 4.0 : -2.0)
        : center.dy - totalHeight / 2 - 3;
    for (var rowIndex = 0; rowIndex < rows.length; rowIndex += 1) {
      final row = rows[rowIndex];
      var left = center.dx - rowWidths[rowIndex] / 2;
      for (final badge in row) {
        final width = _badgeWidth(badge);
        final rect = ui.Rect.fromLTWH(left, top, width, badgeHeight);
        hex.bounds = hex.bounds.expandToInclude(rect.inflate(1));
        _drawYieldBadge(canvas, rect, badge, outlineColor);
        left += width + gap;
      }
      top += badgeHeight + rowGap;
    }
  }

  List<_YieldBadge> _yieldBadges(YieldValueView value) {
    final badges = <_YieldBadge>[
      if (value.food > 0)
        _YieldBadge(
          _YieldBadgeKind.food,
          '${value.food}',
          AonwColorTokens.success,
        ),
      if (value.production > 0)
        _YieldBadge(
          _YieldBadgeKind.production,
          '${value.production}',
          AonwColorTokens.copper,
        ),
      if (value.gold > 0)
        _YieldBadge(
          _YieldBadgeKind.gold,
          '${value.gold}',
          AonwColorTokens.brand,
        ),
      if (value.defense > 0)
        _YieldBadge(
          _YieldBadgeKind.defense,
          '${value.defense}',
          AonwColorTokens.info,
        ),
    ];
    return badges.isEmpty
        ? const [
            _YieldBadge(
              _YieldBadgeKind.empty,
              '0',
              AonwColorTokens.textTertiary,
            ),
          ]
        : badges;
  }

  double _badgeWidth(_YieldBadge badge) => switch (badge.value.length) {
    1 => 24,
    2 => 29,
    final length => 20 + length * 8.8,
  };

  void _drawYieldBadge(
    ui.Canvas canvas,
    ui.Rect rect,
    _YieldBadge badge,
    ui.Color outlineColor,
  ) {
    final rrect = ui.RRect.fromRectAndRadius(rect, const ui.Radius.circular(6));
    final accent = ui.Color.lerp(outlineColor, badge.color, 0.42)!;
    canvas
      ..drawRRect(
        rrect,
        ui.Paint()..color = AonwColorTokens.background.withAlpha(235),
      )
      ..drawRRect(
        rrect,
        ui.Paint()
          ..color = accent.withAlpha(220)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    _drawYieldGlyph(
      canvas,
      badge.kind,
      rect.centerLeft + const ui.Offset(8.2, 0.1),
      AonwColorTokens.brandLight,
    );
    final paragraph = _paragraph(
      badge.value,
      fontSize: 8.8,
      width: badge.value.length > 2 ? badge.value.length * 8.8 : 14,
    );
    canvas.drawParagraph(
      paragraph,
      ui.Offset(
        rect.right - 4 - paragraph.maxIntrinsicWidth,
        rect.top + (rect.height - paragraph.height) / 2 - 0.5,
      ),
    );
    paragraph.dispose();
  }

  void _drawYieldGlyph(
    ui.Canvas canvas,
    _YieldBadgeKind kind,
    ui.Offset center,
    ui.Color color,
  ) {
    final paint = ui.Paint()
      ..color = color
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = ui.StrokeCap.round
      ..strokeJoin = ui.StrokeJoin.round;
    switch (kind) {
      case _YieldBadgeKind.food:
        canvas
          ..drawOval(
            ui.Rect.fromCenter(center: center, width: 5.5, height: 8),
            paint,
          )
          ..drawLine(center, center + const ui.Offset(0, 4), paint);
      case _YieldBadgeKind.production:
        canvas
          ..drawLine(
            center + const ui.Offset(-2.5, -3),
            center + const ui.Offset(2.5, 3),
            paint,
          )
          ..drawLine(
            center + const ui.Offset(-3, -1),
            center + const ui.Offset(-0.5, -3.5),
            paint,
          );
      case _YieldBadgeKind.gold:
        canvas.drawCircle(center, 3.4, paint);
      case _YieldBadgeKind.defense:
        final shield = ui.Path()
          ..moveTo(center.dx, center.dy - 4)
          ..lineTo(center.dx + 3.5, center.dy - 2)
          ..lineTo(center.dx + 2.5, center.dy + 2)
          ..lineTo(center.dx, center.dy + 4)
          ..lineTo(center.dx - 2.5, center.dy + 2)
          ..lineTo(center.dx - 3.5, center.dy - 2)
          ..close();
        canvas.drawPath(shield, paint);
      case _YieldBadgeKind.empty:
        canvas.drawLine(
          center + const ui.Offset(-3, 0),
          center + const ui.Offset(3, 0),
          paint,
        );
    }
  }

  ui.Paragraph _paragraph(
    String text, {
    required double fontSize,
    required double width,
  }) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        fontFamily: AonwTypography.bodyFamily,
        fontSize: fontSize,
        fontWeight: ui.FontWeight.w900,
        maxLines: 1,
        textAlign: ui.TextAlign.left,
      ),
    )..pushStyle(ui.TextStyle(color: AonwColorTokens.textBright));
    final paragraph = (builder..addText(text)).build()
      ..layout(ui.ParagraphConstraints(width: width));
    return paragraph;
  }
}
