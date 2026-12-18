import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design_system/aonw_tokens.dart';

/// The two interlocking gears from the archived map rail. The settings route
/// takes over the screen, so the rail only needs the closed state.
final class MapOptionsGlyph extends StatelessWidget {
  const MapOptionsGlyph({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 25,
    child: CustomPaint(painter: _AntiqueGearsPainter()),
  );
}

final class _AntiqueGearsPainter extends CustomPainter {
  const _AntiqueGearsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glowPaint = Paint()
      ..color = AonwColorTokens.copper.withAlpha(42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final bodyPaint = Paint()
      ..color = AonwColorTokens.background.withAlpha(168);
    final strokePaint = Paint()
      ..color = AonwColorTokens.brand.withAlpha(230)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accentPaint = Paint()
      ..color = AonwColorTokens.copper.withAlpha(210)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round;

    _drawGear(
      canvas,
      center: Offset(size.width * 0.43, size.height * 0.42),
      toothRadius: size.width * 0.35,
      rootRadius: size.width * 0.28,
      hubRadius: size.width * 0.095,
      teeth: 10,
      rotation: -math.pi / 14,
      fill: bodyPaint,
      stroke: strokePaint,
      glow: glowPaint,
      spoke: accentPaint,
    );
    _drawGear(
      canvas,
      center: Offset(size.width * 0.68, size.height * 0.67),
      toothRadius: size.width * 0.23,
      rootRadius: size.width * 0.18,
      hubRadius: size.width * 0.065,
      teeth: 8,
      rotation: math.pi / 9,
      fill: bodyPaint,
      stroke: accentPaint,
      glow: null,
      spoke: strokePaint,
    );
  }

  void _drawGear(
    Canvas canvas, {
    required Offset center,
    required double toothRadius,
    required double rootRadius,
    required double hubRadius,
    required int teeth,
    required double rotation,
    required Paint fill,
    required Paint stroke,
    required Paint? glow,
    required Paint spoke,
  }) {
    final gear = _gearPath(
      center: center,
      toothRadius: toothRadius,
      rootRadius: rootRadius,
      teeth: teeth,
      rotation: rotation,
    );
    if (glow != null) canvas.drawPath(gear, glow);
    canvas
      ..drawPath(gear, fill)
      ..drawPath(gear, stroke);

    final spokeCount = teeth <= 8 ? 4 : 5;
    for (var i = 0; i < spokeCount; i++) {
      final angle = rotation + (math.pi * 2 * i / spokeCount);
      final end = Offset(
        center.dx + math.cos(angle) * (rootRadius - hubRadius * 0.55),
        center.dy + math.sin(angle) * (rootRadius - hubRadius * 0.55),
      );
      canvas.drawLine(center, end, spoke);
    }
    canvas
      ..drawCircle(center, hubRadius * 1.55, fill)
      ..drawCircle(center, hubRadius * 1.55, stroke)
      ..drawCircle(center, hubRadius * 0.48, spoke);
  }

  Path _gearPath({
    required Offset center,
    required double toothRadius,
    required double rootRadius,
    required int teeth,
    required double rotation,
  }) {
    final path = Path();
    final points = teeth * 2;
    for (var i = 0; i < points; i++) {
      final angle = rotation + (math.pi * 2 * i / points);
      final radius = i.isEven ? toothRadius : rootRadius;
      final point = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_AntiqueGearsPainter oldDelegate) => false;
}
