import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';

const activityColors = <ActivityCategoryView, Color>{
  ActivityCategoryView.combat: Color(0xffef817e),
  ActivityCategoryView.city: Color(0xffdfb95d),
  ActivityCategoryView.diplomacy: Color(0xff85c3e5),
  ActivityCategoryView.technology: Color(0xffb3a0e8),
  ActivityCategoryView.other: Color(0xff9bcba3),
};

final class ActivityTimelineChart extends StatelessWidget {
  const ActivityTimelineChart({required this.view, this.category, super.key});
  final ActivityTimelineView view;
  final ActivityCategoryView? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    if (view.points.isEmpty) return const SizedBox.shrink();
    final points = [
      for (final point in view.points)
        ActivityTimelinePointView(
          turn: point.turn,
          counts: {
            for (final entry in point.counts.entries)
              if (category == null || entry.key == category)
                entry.key: entry.value,
          },
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.activityText('timeline'),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        ExcludeSemantics(
          child: SizedBox(
            height: 100,
            child: CustomPaint(
              painter: _TimelinePainter(points, view.currentTurn),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.activityTurn(view.points.first.turn)),
            if (view.currentTurn > view.points.first.turn)
              Text(l10n.activityTurn(view.currentTurn)),
          ],
        ),
        ExpansionTile(
          key: const ValueKey('activity-timeline-details'),
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.activityText('details')),
          children: [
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
        ),
      ],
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
        paint.color = activityColors[entry.key]!;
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
