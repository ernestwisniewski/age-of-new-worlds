import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../design_system/aonw_tokens.dart';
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
        Row(
          children: [
            const Text('+100', style: AonwTextStyles.chipLabel),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.diplomacyHistoryText('score'),
                textAlign: TextAlign.end,
                style: AonwTextStyles.chipLabel,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 84,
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
            const Text('−100', style: AonwTextStyles.chipLabel),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.diplomacyHistoryTurns(
                  view.points.first.turn,
                  view.currentTurn,
                ),
                style: AonwTextStyles.chipLabel,
                textAlign: TextAlign.end,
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
    final zeroY = 2 + height / 2;
    canvas.drawLine(Offset(2, zeroY), Offset(2 + width, zeroY), grid);
    if (points.isEmpty) return;
    final firstTurn = points.first.turn;
    final duration = currentTurn - firstTurn;
    double turnX(int turn) =>
        duration == 0 ? 2 + width : 2 + width * (turn - firstTurn) / duration;
    grid.color = gridColor.withValues(alpha: 0.35);
    for (final turn in {
      firstTurn,
      ((firstTurn + currentTurn) / 2).round(),
      currentTurn,
    }) {
      final x = turnX(turn);
      canvas.drawLine(Offset(x, 2), Offset(x, height + 2), grid);
    }
    final dot = Paint()..color = color;
    final path = Path();
    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      final x = turnX(point.turn);
      final y = 2 + height * (100 - point.scoreAfter) / 200;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 2.6, dot);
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
