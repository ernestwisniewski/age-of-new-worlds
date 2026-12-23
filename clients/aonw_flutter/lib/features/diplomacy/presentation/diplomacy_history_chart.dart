import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../read_model/diplomacy_history_view.dart';

final class DiplomacyHistoryChart extends StatefulWidget {
  const DiplomacyHistoryChart({required this.view, super.key});
  final DiplomacyHistoryView view;

  @override
  State<DiplomacyHistoryChart> createState() => _DiplomacyHistoryChartState();
}

final class _DiplomacyHistoryChartState extends State<DiplomacyHistoryChart> {
  int? _selected;

  @override
  void didUpdateWidget(DiplomacyHistoryChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.view != oldWidget.view) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    if (view.points.isEmpty) return const SizedBox.shrink();
    final index = _selected ?? view.points.length - 1;
    final point = view.points[index];
    final l10n = context.aonwL10n;
    return Container(
      padding: const EdgeInsets.all(AonwSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: AonwColorTokens.background.withAlpha(128),
        border: Border.all(color: AonwColorTokens.copper.withAlpha(64)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _axis('+100', l10n.diplomacyHistoryText('score')),
          SizedBox(
            height: 64,
            child: LayoutBuilder(
              builder: (context, bounds) =>
                  _plot(context, index, bounds.biggest),
            ),
          ),
          _axis(
            '−100',
            l10n.diplomacyHistoryTurns(
              view.points.first.turn,
              view.currentTurn,
            ),
          ),
          const SizedBox(height: AonwSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.diplomacyScoreReason(point.reason.name),
              style: AonwTextStyles.bodyStrong,
            ),
          ),
          Text(
            l10n.diplomacyHistoryEntry(
              point.turn,
              point.delta,
              point.scoreAfter,
            ),
            style: AonwTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _axis(String bound, String label) => Row(
    spacing: AonwSpacing.sm,
    children: [
      Text(bound, style: AonwTextStyles.chipLabel),
      Expanded(
        child: Text(
          label,
          textAlign: TextAlign.end,
          style: AonwTextStyles.chipLabel,
        ),
      ),
    ],
  );

  Widget _plot(BuildContext context, int index, Size size) {
    final colors = Theme.of(context).colorScheme;
    final view = widget.view;
    final points = [for (final point in view.points) _position(point, size)];
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // The expanded history below the chart exposes every change as text.
        excludeFromSemantics: true,
        onTapUp: (details) {
          var nearest = 0;
          var distance = double.infinity;
          for (final (i, point) in points.indexed) {
            final d = (point - details.localPosition).distanceSquared;
            if (d <= distance) {
              distance = d;
              nearest = i;
            }
          }
          setState(() => _selected = nearest);
        },
        child: CustomPaint(
          key: const ValueKey('diplomacy-history-chart'),
          painter: _ScorePainter(
            points,
            index,
            colors.primary,
            colors.outlineVariant,
          ),
        ),
      ),
    );
  }

  Offset _position(DiplomacyHistoryPointView point, Size size) {
    final first = widget.view.points.first.turn;
    final turns = widget.view.currentTurn - first;
    final x = turns == 0 ? 1 : (point.turn - first) / turns;
    final y = (100 - point.scoreAfter.clamp(-100, 100)) / 200;
    return Offset(
      6 + x * math.max(0.0, size.width - 12),
      6 + y * math.max(0.0, size.height - 12),
    );
  }
}

final class _ScorePainter extends CustomPainter {
  const _ScorePainter(this.points, this.selected, this.color, this.gridColor);
  final List<Offset> points;
  final int selected;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final zeroY = size.height / 2;
    canvas.drawLine(Offset(6, zeroY), Offset(size.width - 6, zeroY), grid);
    grid.color = gridColor.withAlpha(90);
    for (final x in [6.0, size.width / 2, size.width - 6]) {
      canvas.drawLine(Offset(x, 6), Offset(x, size.height - 6), grid);
    }
    final focus = points[selected];
    grid.color = color.withAlpha(135);
    canvas.drawLine(Offset(focus.dx, 0), Offset(focus.dx, size.height), grid);
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    final dot = Paint()..color = color;
    for (final point in points) {
      canvas.drawCircle(point, 2.6, dot);
    }
    canvas.drawCircle(focus, 5.5, dot);
    dot.color = AonwColorTokens.background;
    canvas.drawCircle(focus, 2.6, dot);
  }

  @override
  bool shouldRepaint(covariant _ScorePainter oldDelegate) =>
      points != oldDelegate.points ||
      selected != oldDelegate.selected ||
      color != oldDelegate.color ||
      gridColor != oldDelegate.gridColor;
}
