import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_dialog_tab.dart';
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
        spacing: AonwSpacing.xs,
        children: [
          for (var start = 0; start < options.length; start += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AonwSpacing.xs,
                children: [
                  for (final option in options.skip(start).take(columns))
                    Expanded(child: _tab(context.aonwL10n, option)),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _tab(AonwLocalizations l10n, ActivityCategoryView? option) {
    final name = option?.name ?? 'all';
    return AonwDialogTab(
      buttonKey: ValueKey('activity-filter-$name'),
      selected: category == option,
      onPressed: () {
        if (option != category) onCategory(option);
      },
      child: Text(l10n.activityText(name), textAlign: TextAlign.center),
    );
  }
}

final class ActivityRecordingStatus extends StatelessWidget {
  const ActivityRecordingStatus({
    required this.state,
    required this.onRetry,
    this.showEmpty = true,
    super.key,
  });
  final ActivityState? state;
  final VoidCallback onRetry;
  final bool showEmpty;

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
        if (showEmpty &&
            history != null &&
            history.entries.isEmpty &&
            !state!.loading)
          Padding(
            padding: const EdgeInsets.all(AonwSpacing.md),
            child: Text(l10n.activityText('empty')),
          ),
      ],
    );
  }
}
