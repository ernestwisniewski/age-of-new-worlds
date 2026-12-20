import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';

const _activityColors = <ActivityCategoryView, Color>{
  ActivityCategoryView.combat: AonwColorTokens.danger,
  ActivityCategoryView.city: AonwColorTokens.resourcesAccent,
  ActivityCategoryView.diplomacy: AonwColorTokens.info,
  ActivityCategoryView.technology: AonwColorTokens.scienceAccent,
  ActivityCategoryView.other: AonwColorTokens.textMuted,
};

final class ActivityTimelineChart extends StatelessWidget {
  const ActivityTimelineChart({required this.view, this.category, super.key});
  final ActivityTimelineView view;
  final ActivityCategoryView? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    if (view.points.isEmpty) return const SizedBox.shrink();
    final points = category == null ? view.points : _filteredPoints();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_distribution(context, points), _details(l10n, points)],
    );
  }

  List<ActivityTimelinePointView> _filteredPoints() => [
    for (final point in view.points)
      ActivityTimelinePointView(
        turn: point.turn,
        counts: {
          for (final entry in point.counts.entries)
            if (entry.key == category) entry.key: entry.value,
        },
      ),
  ];

  Widget _details(
    AonwLocalizations l10n,
    List<ActivityTimelinePointView> points,
  ) => ExpansionTile(
    key: const ValueKey('activity-timeline-details'),
    tilePadding: EdgeInsets.zero,
    dense: true,
    title: Text(
      l10n.activityText('timeline'),
      style: AonwTextStyles.bodyStrong,
    ),
    children: [
      ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: 100,
          child: CustomPaint(
            painter: _TimelinePainter(points, view.currentTurn),
          ),
        ),
      ),
      SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(l10n.activityTurn(view.points.first.turn)),
            if (view.currentTurn > view.points.first.turn)
              Text(l10n.activityTurn(view.currentTurn)),
          ],
        ),
      ),
      for (final point in points)
        ListTile(
          title: Text(l10n.activityTurn(point.turn)),
          subtitle: Text(
            [
              for (final entry in point.counts.entries)
                if (entry.value > 0)
                  '${l10n.activityText(entry.key.name)}: ${entry.value}',
            ].join(' · '),
          ),
        ),
    ],
  );

  Widget _distribution(
    BuildContext context,
    List<ActivityTimelinePointView> points,
  ) {
    final totals = <ActivityCategoryView, int>{};
    for (final point in points) {
      for (final entry in point.counts.entries) {
        if (entry.value > 0) {
          totals[entry.key] = (totals[entry.key] ?? 0) + entry.value;
        }
      }
    }
    if (totals.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AonwRadii.pill),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).width < 480 ? 5 : 6,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final category in ActivityCategoryView.values)
              if (totals[category] case final count?)
                Expanded(
                  flex: count,
                  child: Tooltip(
                    message:
                        '${context.aonwL10n.activityText(category.name)}: $count',
                    child: ColoredBox(color: _activityColors[category]!),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

final class _TimelinePainter extends CustomPainter {
  _TimelinePainter(this.points, this.currentTurn);
  final int currentTurn;
  final List<ActivityTimelinePointView> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final maximum = points
        .map((p) => p.counts.values.fold(0, (a, b) => a + b))
        .reduce(math.max);
    if (maximum == 0) return;
    final extent = size.width / (currentTurn - points.first.turn + 1);
    final paint = Paint();
    for (var index = 0; index < points.length; index++) {
      var bottom = size.height;
      for (final entry in points[index].counts.entries) {
        final height = entry.value / maximum * (size.height - 8);
        paint.color = _activityColors[entry.key]!;
        canvas.drawRect(
          Rect.fromLTWH(
            (points[index].turn - points.first.turn) * extent,
            bottom - height,
            math.max(.5, extent - 1),
            height,
          ),
          paint,
        );
        bottom -= height;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TimelinePainter oldDelegate) =>
      !identical(oldDelegate.points, points) ||
      oldDelegate.currentTurn != currentTurn;
}
