import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/activity_state.dart';
import '../application/completed_turn_summary.dart';
import '../read_model/activity_history_view.dart';
import '../read_model/activity_timeline_view.dart';
import 'activity_entry_copy.dart';
import 'activity_panel_header.dart';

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
      _TimelinePlot(points: points, currentTurn: view.currentTurn),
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
    final totals = _totals(points);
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

Map<ActivityCategoryView, int> _totals(List<ActivityTimelinePointView> points) {
  final totals = <ActivityCategoryView, int>{};
  for (final point in points) {
    for (final entry in point.counts.entries) {
      if (entry.value > 0) {
        totals[entry.key] = (totals[entry.key] ?? 0) + entry.value;
      }
    }
  }
  return totals;
}

/// The counter shows the whole recorded timeline without building the log's
/// per-turn rows. Opening the log keeps the same recipient and snapshot.
final class TurnTimelinePreview extends StatelessWidget {
  const TurnTimelinePreview({
    required this.player,
    required this.state,
    required this.onRetry,
    required this.onHistory,
    super.key,
  });

  final PlayerMapView player;
  final ActivityState? state;
  final VoidCallback onRetry;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final view = state?.timeline;
    final summary = CompletedTurnSummary.forPlayer(player, state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        if (summary != null) ...[_openLog(l10n), _TurnRecap(summary: summary)],
        if (summary == null || view?.points.isNotEmpty == true)
          Text(l10n.activityText('timeline'), style: AonwTextStyles.cardTitle),
        if (view != null && view.points.isNotEmpty) ...[
          _TimelinePlot(
            points: view.points,
            currentTurn: view.currentTurn,
            height: 66,
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final entry in _totals(view.points).entries)
                _legend(l10n, entry.key, entry.value),
            ],
          ),
        ],
        ActivityRecordingStatus(
          state: state,
          onRetry: onRetry,
          showEmpty: player.turn <= 1,
        ),
        if (summary == null) _openLog(l10n),
      ],
    );
  }

  Widget _openLog(AonwLocalizations l10n) => AonwButton(
    key: const ValueKey('open-turn-history'),
    label: l10n.activityText('title'),
    variant: AonwButtonVariant.secondary,
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.activityLog,
      size: 16,
      color: AonwColorTokens.brand,
    ),
    onPressed: onHistory,
  );

  Widget _legend(
    AonwLocalizations l10n,
    ActivityCategoryView category,
    int count,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 5,
    children: [
      ColoredBox(
        color: _activityColors[category]!,
        child: const SizedBox.square(dimension: 8),
      ),
      Flexible(
        child: Text(
          '${l10n.activityText(category.name)}: $count',
          style: AonwTextStyles.bodyStrong,
        ),
      ),
    ],
  );
}

final class _TurnRecap extends StatelessWidget {
  const _TurnRecap({required this.summary});
  final CompletedTurnSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      key: const ValueKey('completed-turn-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.xs,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.completedTurnSummary(summary.turn),
            style: AonwTextStyles.cardTitle,
          ),
        ),
        Text(
          summary.count == 0
              ? l10n.completedTurnEmpty
              : l10n.completedTurnCount(summary.count),
          style: AonwTextStyles.bodySmall,
        ),
        for (final entry in summary.highlights)
          Row(
            key: ValueKey(('completed-turn-highlight', entry.sequence)),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AonwSpacing.sm,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: ColoredBox(
                  color: _activityColors[entry.category]!,
                  child: const SizedBox.square(dimension: 8),
                ),
              ),
              Expanded(
                child: Text(
                  activityHighlight(l10n, entry),
                  style: AonwTextStyles.bodyStrong,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

final class _TimelinePlot extends StatelessWidget {
  const _TimelinePlot({
    required this.points,
    required this.currentTurn,
    this.height = 100,
  });

  final List<ActivityTimelinePointView> points;
  final int currentTurn;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(painter: _TimelinePainter(points, currentTurn)),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(
              l10n.activityTurn(points.first.turn),
              style: AonwTextStyles.bodySmall,
            ),
            if (currentTurn > points.first.turn)
              Text(
                l10n.activityTurn(currentTurn),
                style: AonwTextStyles.bodySmall,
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
    final width = (extent - 1).clamp(.5, 24.0);
    final paint = Paint()..color = AonwColorTokens.brand.withAlpha(96);
    canvas.drawLine(
      size.bottomLeft(Offset.zero),
      size.bottomRight(Offset.zero),
      paint,
    );
    for (var index = 0; index < points.length; index++) {
      var bottom = size.height;
      for (final entry in points[index].counts.entries) {
        final height = entry.value / maximum * (size.height - 8);
        paint.color = _activityColors[entry.key]!;
        canvas.drawRect(
          Rect.fromLTWH(
            (points[index].turn - points.first.turn) * extent +
                (extent - width) / 2,
            bottom - height,
            width,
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
