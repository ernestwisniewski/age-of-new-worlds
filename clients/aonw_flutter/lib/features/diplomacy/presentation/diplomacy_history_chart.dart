import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../l10n/l10n.dart';
import '../read_model/diplomacy_history_view.dart';

final class DiplomacyHistoryChart extends StatelessWidget {
  const DiplomacyHistoryChart({required this.view, super.key});
  final DiplomacyHistoryView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('+100'),
            const Spacer(),
            Text(l10n.diplomacyHistoryText('score')),
          ],
        ),
        SizedBox(
          height: 104,
          child: ExcludeSemantics(
            child: CustomPaint(
              key: const ValueKey('diplomacy-history-chart'),
              painter: _ScorePainter(
                view.points,
                view.currentTurn,
                colors.primary,
                colors.outlineVariant,
              ),
            ),
          ),
        ),
        Row(
          children: [
            const Text('−100'),
            const Spacer(),
            Flexible(
              child: Text(
                l10n.diplomacyHistoryTurns(
                  view.points.first.turn,
                  view.currentTurn,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _ScorePainter extends CustomPainter {
  const _ScorePainter(
    this.points,
    this.currentTurn,
    this.color,
    this.gridColor,
  );
  final List<DiplomacyHistoryPointView> points;
  final int currentTurn;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final width = math.max(0.0, size.width - 4);
    final height = math.max(0.0, size.height - 4);
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = 2 + height * fraction;
      canvas.drawLine(Offset(2, y), Offset(2 + width, y), grid);
    }
    if (points.isEmpty) return;
    final firstTurn = points.first.turn;
    final duration = math.max(1, currentTurn - firstTurn);
    final path = Path();
    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final x = 2 + width * (point.turn - firstTurn) / duration;
      final y = 2 + height * (100 - point.scoreAfter) / 200;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = color);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ScorePainter oldDelegate) =>
      !identical(points, oldDelegate.points) ||
      currentTurn != oldDelegate.currentTurn ||
      color != oldDelegate.color ||
      gridColor != oldDelegate.gridColor;
}
