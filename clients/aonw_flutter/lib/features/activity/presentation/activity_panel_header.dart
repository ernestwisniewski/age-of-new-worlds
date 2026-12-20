import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/activity_state.dart';
import '../read_model/activity_history_view.dart';

final class ActivityFilters extends StatelessWidget {
  const ActivityFilters({
    required this.category,
    required this.onCategory,
    super.key,
  });
  final ActivityCategoryView? category;
  final ValueChanged<ActivityCategoryView?> onCategory;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scaledLabel = MediaQuery.textScalerOf(context).scale(10);
      final columns = switch (constraints.maxWidth / scaledLabel) {
        >= 48 => 6,
        >= 27 => 3,
        >= 18 => 2,
        _ => 1,
      };
      const options = [null, ...ActivityCategoryView.values];
      return Column(
        children: [
          for (var start = 0; start < options.length; start += columns)
            _segments(context, options.skip(start).take(columns)),
        ],
      );
    },
  );

  Widget _segments(
    BuildContext context,
    Iterable<ActivityCategoryView?> options,
  ) => SegmentedButton<ActivityCategoryView?>(
    expandedInsets: EdgeInsets.zero,
    emptySelectionAllowed: true,
    showSelectedIcon: false,
    segments: [
      for (final option in options)
        ButtonSegment(
          value: option,
          label: Text(
            context.aonwL10n.activityText(option?.name ?? 'all'),
            key: ValueKey('activity-filter-${option?.name ?? 'all'}'),
            textAlign: TextAlign.center,
          ),
        ),
    ],
    selected: {if (options.contains(category)) category},
    onSelectionChanged: (selected) {
      if (selected.isNotEmpty) onCategory(selected.first);
    },
    style: SegmentedButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      textStyle: AonwTextStyles.labelSmall,
      foregroundColor: AonwColorTokens.textSecondary,
      selectedForegroundColor: AonwColorTokens.background,
      selectedBackgroundColor: AonwColorTokens.brandLight,
      side: BorderSide(color: AonwColorTokens.brand.withAlpha(82)),
    ),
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
