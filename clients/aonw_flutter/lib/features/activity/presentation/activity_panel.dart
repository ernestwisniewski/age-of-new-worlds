import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_modal_surface.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../application/activity_state.dart';
import '../read_model/activity_history_view.dart';
import 'activity_entry_card.dart';
import 'activity_panel_header.dart';
import 'activity_timeline_chart.dart';

final class ActivityPanel extends StatelessWidget {
  const ActivityPanel({
    required this.state,
    required this.playerNames,
    required this.onClose,
    required this.onCategory,
    required this.onEarlier,
    required this.onRetry,
    required this.onFocus,
    super.key,
  });
  final ActivityState? state;
  final Map<String, String> playerNames;
  final VoidCallback onClose;
  final ValueChanged<ActivityCategoryView?> onCategory;
  final VoidCallback onEarlier;
  final VoidCallback onRetry;
  final ValueChanged<MapHexCoordinate> onFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final compact = MediaQuery.sizeOf(context).width < 480;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.activityText('title'),
      child: AonwModalSurface(
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(10, 8, 10, 10)
              : const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(l10n),
              SizedBox(height: compact ? 6 : 8),
              Expanded(child: _body(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AonwLocalizations l10n) => Row(
    children: [
      Expanded(
        child: AonwModalHeading(
          label: l10n.activityText('title').toUpperCase(),
          wrap: true,
          accent: AonwColorTokens.brand,
        ),
      ),
      IconButton(
        key: const ValueKey('close-activity'),
        tooltip: l10n.activityText('close'),
        onPressed: onClose,
        style: IconButton.styleFrom(
          side: BorderSide.none,
          backgroundColor: Colors.transparent,
          minimumSize: const Size.square(44),
        ),
        icon: const AonwToolbarIcon(
          AonwToolbarIconData.close,
          size: 16,
          color: AonwColorTokens.brand,
        ),
      ),
    ],
  );

  Widget _body(BuildContext context) {
    final entries = state?.history?.entries ?? const <ActivityEntryView>[];
    return CustomScrollView(
      key: ValueKey(('activity-scroll', state?.category)),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AonwSpacing.sm,
            children: [
              ActivityFilters(
                category: state?.category,
                onCategory: onCategory,
              ),
              if (state?.timeline case final timeline?)
                ActivityTimelineChart(
                  view: timeline,
                  category: state?.category,
                ),
              ActivityRecordingStatus(state: state, onRetry: onRetry),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) => ActivityEntryCard(
            key: ValueKey(entries[index].sequence),
            entry: entries[index],
            playerNames: playerNames,
            onFocus: onFocus,
          ),
        ),
        if (state?.history?.nextBeforeSequence != null)
          SliverToBoxAdapter(
            child: TextButton.icon(
              key: const ValueKey('activity-earlier'),
              onPressed: state!.loading ? null : onEarlier,
              icon: const Icon(Icons.history),
              label: Text(context.aonwL10n.activityText('earlier')),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AonwSpacing.sm)),
      ],
    );
  }
}
