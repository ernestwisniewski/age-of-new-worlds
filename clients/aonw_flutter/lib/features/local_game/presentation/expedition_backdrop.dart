import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_menu_backdrop.dart';

/// The expedition map wash, coasts and hex pattern from aonw/menu/menu_route_backdrop.
final class ExpeditionBackdrop extends StatelessWidget {
  const ExpeditionBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AonwMenuBackdrop(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const _MenuRouteBackdropTint(),
        const CustomPaint(painter: _MenuRouteCartographyPainter()),
        child,
      ],
    ),
  );
}

class _MenuRouteBackdropTint extends StatelessWidget {
  const _MenuRouteBackdropTint();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AonwColorTokens.background.withAlpha(238),
            AonwColorTokens.surfaceDeep.withAlpha(216),
            AonwColorTokens.background.withAlpha(178),
            AonwColorTokens.background.withAlpha(230),
          ],
          stops: const [0, 0.34, 0.67, 1],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.72, -0.62),
            radius: 1.05,
            colors: [
              AonwColorTokens.brand.withAlpha(52),
              Colors.transparent,
              AonwColorTokens.background.withAlpha(180),
            ],
            stops: const [0, 0.42, 1],
          ),
        ),
      ),
    );
  }
}

class _MenuRouteCartographyPainter extends CustomPainter {
  const _MenuRouteCartographyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintHexes(canvas, size);
    final coast = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = AonwColorTokens.copper.withAlpha(56);
    final route = Path()
      ..moveTo(size.width * 0.08, size.height * 0.78)
      ..cubicTo(
        size.width * 0.24,
        size.height * 0.54,
        size.width * 0.42,
        size.height * 0.92,
        size.width * 0.58,
        size.height * 0.52,
      )
      ..cubicTo(
        size.width * 0.72,
        size.height * 0.18,
        size.width * 0.86,
        size.height * 0.36,
        size.width * 0.96,
        size.height * 0.12,
      );
    canvas.drawPath(route, coast);

    final horizon = Paint()
      ..shader = LinearGradient(
        colors: [
          AonwColorTokens.brand.withAlpha(0),
          AonwColorTokens.brand.withAlpha(72),
          AonwColorTokens.brand.withAlpha(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 1));
    canvas
      ..drawRect(Rect.fromLTWH(0, size.height * 0.18, size.width, 1), horizon)
      ..drawRect(Rect.fromLTWH(0, size.height * 0.82, size.width, 1), horizon);
  }

  void _paintHexes(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AonwColorTokens.brandDark.withAlpha(34);
    final cell = size.shortestSide < 520 ? 46.0 : 58.0;
    final rowHeight = cell * 0.86;

    final hex = Path()
      ..addPolygon([
        for (var i = 0; i < 6; i++)
          Offset.fromDirection(math.pi / 6 + math.pi * i / 3, cell * 0.47),
      ], true);
    for (var y = -rowHeight; y < size.height + rowHeight; y += rowHeight) {
      final row = (y / rowHeight).round();
      for (var x = -cell; x < size.width + cell; x += cell) {
        final cx = x + (row.isOdd ? cell * 0.5 : 0);
        final cy = y;
        if ((row + (x / cell).round()) % 3 == 0) {
          canvas.drawPath(hex.shift(Offset(cx, cy)), stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MenuRouteCartographyPainter oldDelegate) =>
      false;
}
