part of 'artifact_map_layer.dart';

/// The archive uses the same stone during excavation and on an empty hex.
/// The inner light identifies the artifact. Only the rim follows selection.
abstract final class _ArtifactMarkerPainter {
  static const center = ui.Offset(17, 18);
  static const _gold = AonwColorTokens.brand;
  static const _light = AonwColorTokens.brandLight;
  static const _dark = AonwColorTokens.brandDark;
  static const _glyphBounds = ui.Rect.fromLTWH(5, 6, 24, 24);
  static const _inset = ui.Rect.fromLTWH(7.5, 8.5, 19, 19);
  static const _glintCenter = ui.Offset(24, 7);
  static final _body = _stonePath(center);
  static final _shadow = _stonePath(center.translate(0, 2.5));
  static final _rimGradients = {
    for (final rim in [_gold, _light])
      rim: ui.Gradient.linear(
        center.translate(-12, -14),
        center.translate(12, 14),
        [_light, rim, _dark],
        const [0, 0.48, 1],
      ),
  };
  static final _glows = {
    for (final kind in WorldArtifactKindView.values)
      kind: ui.Color.lerp(_typeColor(kind), _light, 0.68)!,
  };
  static final _cores = {
    for (final glow in _glows.entries)
      glow.key: ui.Gradient.radial(center.translate(-2, -3), 11, [
        glow.value.withAlpha(232),
        _dark.withAlpha(150),
      ]),
  };

  static const sharedPaintCount = 7;
  static final _fill = ui.Paint();
  static final _glow = ui.Paint();
  static final _halo = ui.Paint()..style = ui.PaintingStyle.stroke;
  static final _dropShadow = ui.Paint()
    ..color = const ui.Color(0x40000000)
    ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3.5);
  static final _outline = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.35
    ..color = const ui.Color(0x70000000);
  static final _glyph = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.55
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..color = AonwColorTokens.textBright;
  static final _glint = ui.Paint()
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 1.05
    ..strokeCap = ui.StrokeCap.round
    ..color = const ui.Color(0x9CFFFFFF);

  static void paint(
    ui.Canvas canvas,
    WorldArtifactKindView kind, {
    required bool selected,
    required double pulse,
  }) {
    final rim = selected ? _light : _gold;
    _paintGlow(canvas, kind, pulse);
    canvas
      ..drawPath(_shadow, _solid(_dark.withAlpha(218)))
      ..drawPath(_body, _gradient(_rimGradients[rim]!))
      ..drawPath(_body, _outline)
      ..drawOval(_inset.inflate(1.8), _solid(_dark))
      ..drawOval(_inset.inflate(0.9), _solid(rim))
      ..drawOval(_inset, _solid(AonwColorTokens.background))
      ..drawOval(_inset.deflate(2.7), _gradient(_cores[kind]!));
    paintArtifactGlyph(canvas, _glyphBounds, kind, _glyph);
    canvas
      ..drawLine(
        _glintCenter.translate(-2.8, 0),
        _glintCenter.translate(2.8, 0),
        _glint,
      )
      ..drawLine(
        _glintCenter.translate(0, -2.8),
        _glintCenter.translate(0, 2.8),
        _glint,
      );
  }

  static ui.Paint _solid(ui.Color color) => _fill
    ..shader = null
    ..color = color;

  static ui.Paint _gradient(ui.Gradient gradient) => _fill
    ..color = const ui.Color(0xFF000000)
    ..shader = gradient;

  static void _paintGlow(
    ui.Canvas canvas,
    WorldArtifactKindView kind,
    double pulse,
  ) {
    canvas
      ..drawOval(
        ui.Rect.fromCenter(
          center: center,
          width: 48 + pulse * 18,
          height: 39 + pulse * 15,
        ),
        _glow
          ..color = _glows[kind]!.withAlpha((68 + pulse * 92).round())
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            7.5 + pulse * 4.4,
          ),
      )
      ..drawOval(
        ui.Rect.fromCenter(
          center: center,
          width: 36 + pulse * 12,
          height: 30 + pulse * 10,
        ),
        _halo
          ..strokeWidth = 1.2 + pulse
          ..color = _light.withAlpha((88 + pulse * 96).round())
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            2.6 + pulse * 1.8,
          ),
      )
      ..drawOval(
        ui.Rect.fromCenter(
          center: center.translate(0, 9),
          width: 23,
          height: 7,
        ),
        _dropShadow,
      );
  }

  static ui.Path _stonePath(ui.Offset center) {
    final path = ui.Path();
    for (var i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + i * math.pi / 3;
      final radius = i.isEven ? 14.5 : 12.4;
      final point = center.translate(
        math.cos(angle) * radius,
        math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  static ui.Color _typeColor(WorldArtifactKindView kind) => switch (kind) {
    WorldArtifactKindView.ancientImperialCrown => const ui.Color(0xFF8B2F22),
    WorldArtifactKindView.astronomersTablets => const ui.Color(0xFF235D8E),
    WorldArtifactKindView.prophetMask => const ui.Color(0xFF6F3B8B),
    WorldArtifactKindView.heroSword => const ui.Color(0xFF7A7F88),
    WorldArtifactKindView.merchantsSeal => const ui.Color(0xFF9A6A1B),
    WorldArtifactKindView.firstPeoplesChronicle => const ui.Color(0xFF2E6E4F),
    WorldArtifactKindView.templeReliquary => const ui.Color(0xFF8A3A56),
    WorldArtifactKindView.queensMirror => const ui.Color(0xFF31706E),
  };
}
