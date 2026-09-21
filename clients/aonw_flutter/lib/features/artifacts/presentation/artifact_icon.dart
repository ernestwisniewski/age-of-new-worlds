import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/artifact_view.dart';
import 'artifact_glyph.dart';

final class ArtifactIcon extends StatelessWidget {
  const ArtifactIcon({required this.kind, this.size = 48, super.key});

  final WorldArtifactKindView kind;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _ArtifactPainter(kind)),
  );
}

final class _ArtifactPainter extends CustomPainter {
  const _ArtifactPainter(this.kind);
  final WorldArtifactKindView kind;
  static final _paint = Paint()
    ..color = AonwColorTokens.brandLight
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.55
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) =>
      paintArtifactGlyph(canvas, Offset.zero & size, kind, _paint);

  @override
  bool shouldRepaint(_ArtifactPainter oldDelegate) => oldDelegate.kind != kind;
}
