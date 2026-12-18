part of 'objective_map_layer.dart';

/// The four glyphs and outline use the archive's 38 × 36 local coordinates.
/// Only the glow varies per frame. A progress change rebuilds the rim once.
final class _ObjectivePainter {
  _ObjectivePainter(this.objective);

  final MapObjectiveView objective;
  static const _center = ui.Offset(19, 18);
  static const _dark = AonwColorTokens.brandDark;
  static final _body = _trianglePath(_center);
  static final _shadow = _trianglePath(_center.translate(0, 2.7));
  static final _badge = _innerTrianglePath(_center);
  static final _perimeter = _body.computeMetrics().first;
  static final _glyphs = {
    for (final type in MapObjectiveType.values)
      type: _glyph(type, _center.translate(0, 1)),
  };

  static const sharedPaintCount = 6;
  static final _ground = ui.Paint()
    ..color = AonwColorTokens.background.withAlpha(112)
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3);
  static final _shade = ui.Paint()..color = _dark.withAlpha(210);
  static final _edge = _stroke(1.15, AonwColorTokens.background.withAlpha(150));
  static final _rim = _stroke(4, _dark);
  static final _surface = ui.Paint()
    ..color = AonwColorTokens.surface.withAlpha(232);
  static final _ink = _stroke(1.45, MapPalette.unitTextBright)
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round;
  static ui.Paint _stroke(double width, ui.Color color) => ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  final _glow = ui.Paint();
  final _face = ui.Paint();
  final _highlight = _stroke(2.1, AonwColorTokens.brandLight);
  final _progress = _stroke(1.65, AonwColorTokens.brandLight)
    ..strokeCap = ui.StrokeCap.round;
  ui.Path? _held;
  ({ui.Color color, int turns, bool complete})? _state;

  void update(
    MapObjectiveProgressView? progress,
    List<MatchParticipantView> players,
  ) {
    final status = progress?.status;
    final controller = progress?.controllerPlayerId;
    final player = players.where((p) => p.id == controller).firstOrNull;
    final complete = status == MapObjectiveStatusView.completed;
    final controlled =
        controller != null &&
        (complete || status == MapObjectiveStatusView.holding);
    final color = switch (status) {
      MapObjectiveStatusView.contested => AonwColorTokens.warning,
      MapObjectiveStatusView.completed => MapPalette.objectiveComplete,
      MapObjectiveStatusView.holding when player != null => ui.Color(
        player.colorValue,
      ),
      _ => AonwColorTokens.brandLight,
    };
    final turns = controlled ? progress!.holdTurns : 0;
    final state = (color: color, turns: turns, complete: complete);
    if (_state == state) return;
    _state = state;
    _highlight.color = color;
    _progress
      ..color = color
      ..strokeWidth = complete ? 2.3 : 1.65;
    _face.shader = ui.Gradient.linear(
      _center.translate(-10, -14),
      _center.translate(10, 17),
      [color.withAlpha(236), AonwColorTokens.brand, _dark],
      const [0, 0.5, 1],
    );
    final fraction = (turns / math.max(1, objective.requiredHoldTurns)).clamp(
      0.0,
      1.0,
    );
    _held = fraction == 0
        ? null
        : _perimeter.extractPath(0, _perimeter.length * fraction);
  }

  void paint(ui.Canvas canvas, double pulse) {
    _glow
      ..color = _highlight.color.withAlpha((72 + pulse * 88).round())
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, 5.5 + pulse * 3.5);
    canvas
      ..drawOval(
        ui.Rect.fromCenter(
          center: _center.translate(0, 8),
          width: 34 + pulse * 13,
          height: 22 + pulse * 8,
        ),
        _glow,
      )
      ..drawOval(
        ui.Rect.fromCenter(
          center: _center.translate(0, 12),
          width: 24,
          height: 6,
        ),
        _ground,
      )
      ..drawPath(_shadow, _shade)
      ..drawPath(_body, _face)
      ..drawPath(_body, _edge)
      ..drawPath(_badge, _rim)
      ..drawPath(_badge, _highlight)
      ..drawPath(_badge, _surface)
      ..drawPath(_glyphs[objective.type]!, _ink);
    if (_held case final path?) canvas.drawPath(path, _progress);
  }

  static ui.Path _glyph(MapObjectiveType type, ui.Offset c) => switch (type) {
    MapObjectiveType.ruins => _ruinsGlyph(c),
    MapObjectiveType.strategicPass => _passGlyph(c),
    MapObjectiveType.holySite => _holySiteGlyph(c),
    MapObjectiveType.legendaryResource => _legendaryGlyph(c),
  };

  static ui.Path _trianglePath(ui.Offset c) => ui.Path()
    ..moveTo(c.dx, c.dy - 16)
    ..lineTo(c.dx + 16.5, c.dy + 15)
    ..lineTo(c.dx - 16.5, c.dy + 15)
    ..close();

  static ui.Path _innerTrianglePath(ui.Offset c) => ui.Path()
    ..moveTo(c.dx, c.dy - 8.8)
    ..lineTo(c.dx + 9.3, c.dy + 8.4)
    ..lineTo(c.dx - 9.3, c.dy + 8.4)
    ..close();

  static ui.Path _ruinsGlyph(ui.Offset c) => ui.Path()
    ..moveTo(c.dx - 5.8, c.dy + 5.5)
    ..lineTo(c.dx + 5.8, c.dy + 5.5)
    ..moveTo(c.dx - 4.8, c.dy + 2.4)
    ..lineTo(c.dx - 4.8, c.dy - 4.8)
    ..moveTo(c.dx, c.dy + 2.4)
    ..lineTo(c.dx, c.dy - 5.8)
    ..moveTo(c.dx + 4.8, c.dy + 2.4)
    ..lineTo(c.dx + 4.8, c.dy - 3.8)
    ..moveTo(c.dx - 6.2, c.dy - 5.8)
    ..lineTo(c.dx + 5.1, c.dy - 5.8);

  static ui.Path _passGlyph(ui.Offset c) => ui.Path()
    ..moveTo(c.dx - 6.4, c.dy + 5.4)
    ..lineTo(c.dx - 2.2, c.dy - 5.4)
    ..lineTo(c.dx + 0.2, c.dy + 1.6)
    ..lineTo(c.dx + 3.1, c.dy - 4.8)
    ..lineTo(c.dx + 6.4, c.dy + 5.4);

  static ui.Path _holySiteGlyph(ui.Offset c) => ui.Path()
    ..addOval(ui.Rect.fromCircle(center: c, radius: 5.6))
    ..moveTo(c.dx, c.dy - 7.2)
    ..lineTo(c.dx, c.dy + 7.2)
    ..moveTo(c.dx - 4.8, c.dy - 1.7)
    ..lineTo(c.dx + 4.8, c.dy - 1.7);

  static ui.Path _legendaryGlyph(ui.Offset c) => ui.Path()
    ..moveTo(c.dx, c.dy - 6.8)
    ..lineTo(c.dx + 2.0, c.dy - 2.0)
    ..lineTo(c.dx + 6.8, c.dy)
    ..lineTo(c.dx + 2.0, c.dy + 2.0)
    ..lineTo(c.dx, c.dy + 6.8)
    ..lineTo(c.dx - 2.0, c.dy + 2.0)
    ..lineTo(c.dx - 6.8, c.dy)
    ..lineTo(c.dx - 2.0, c.dy - 2.0)
    ..close();
}
