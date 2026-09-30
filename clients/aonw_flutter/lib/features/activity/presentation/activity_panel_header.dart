import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/activity_state.dart';
import '../read_model/activity_history_view.dart';
import 'activity_timeline_chart.dart';

final class ActivityFilters extends StatelessWidget {
  const ActivityFilters({
    required this.category,
    required this.onCategory,
    super.key,
  });
  final ActivityCategoryView? category;
  final ValueChanged<ActivityCategoryView?> onCategory;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.sm,
    children: [
      for (final option in [null, ...ActivityCategoryView.values])
        ChoiceChip(
          key: ValueKey('activity-filter-${option?.name ?? 'all'}'),
          selected: category == option,
          label: Text(context.aonwL10n.activityText(option?.name ?? 'all')),
          avatar: option == null
              ? null
              : Icon(Icons.circle, size: 10, color: activityColors[option]),
          onSelected: (_) => onCategory(option),
        ),
    ],
  );
}

final class ActivityRecordingStatus extends StatelessWidget {
  const ActivityRecordingStatus({
    required this.state,
    required this.onRetry,
    super.key,
  });
  final ActivityState? state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final history = state?.history;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.sm,
      children: [
        if (history?.truncated ?? false) Text(l10n.activityText('truncated')),
        if ((history?.startedAtRevision ?? 0) > 0)
          Text(l10n.activityText('partial')),
        if (state == null || state!.loading)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.all(AonwSpacing.md),
              child: Text(l10n.activityText('loading')),
            ),
          ),
        if (state?.failure != null)
          Column(
            spacing: AonwSpacing.sm,
            children: [
              Text(l10n.activityText('failed')),
              TextButton(onPressed: onRetry, child: Text(l10n.retry)),
            ],
          ),
        if (history != null && history.entries.isEmpty && !state!.loading)
          Padding(
            padding: const EdgeInsets.all(AonwSpacing.md),
            child: Text(l10n.activityText('empty')),
          ),
      ],
    );
  }
}
