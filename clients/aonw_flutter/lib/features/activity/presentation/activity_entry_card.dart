import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../read_model/activity_history_view.dart';
import 'activity_entry_copy.dart';

final class ActivityEntryCard extends StatelessWidget {
  const ActivityEntryCard({
    required this.entry,
    required this.playerNames,
    required this.onFocus,
    super.key,
  });
  final ActivityEntryView entry;
  final Map<String, String> playerNames;
  final ValueChanged<MapHexCoordinate> onFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final compact = MediaQuery.sizeOf(context).width < 480;
    final subject = entry.subjects.firstOrNull;
    final coordinate = entry.coordinate ?? subject?.coordinate;
    final details = activityEntryDetails(l10n, entry, playerNames);
    return Card(
      key: ValueKey(('activity-entry', entry.sequence)),
      margin: EdgeInsets.only(bottom: compact ? 6 : 8),
      elevation: 0,
      color: AonwColorTokens.card.withAlpha(220),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        side: BorderSide(color: AonwColorTokens.brand.withAlpha(60)),
      ),
      child: Padding(
        padding: compact
            ? const EdgeInsets.fromLTRB(8, 7, 8, 8)
            : const EdgeInsets.fromLTRB(10, 9, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AonwSpacing.sm,
          children: [
            _heading(context, coordinate, compact),
            if (details.isNotEmpty) _pills(details.take(2), compact),
            if (details.length > 2)
              ExpansionTile(
                key: ValueKey(('activity-entry-details', entry.sequence)),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                dense: true,
                title: Text(
                  l10n.activityText('details'),
                  style: AonwTextStyles.bodyStrong,
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_pills(details.skip(2), compact)],
              ),
          ],
        ),
      ),
    );
  }

  Widget _pills(Iterable<String> details, bool compact) => Wrap(
    spacing: compact ? 5 : 6,
    runSpacing: compact ? 4 : 6,
    children: [
      for (final detail in details)
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 6 : 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: AonwColorTokens.chipSurface.withAlpha(210),
            borderRadius: BorderRadius.circular(AonwRadii.chip),
            border: Border.all(color: AonwColorTokens.brand.withAlpha(60)),
          ),
          child: Text(
            detail,
            style: AonwTextStyles.chipLabel.copyWith(
              color: AonwColorTokens.textPrimary,
            ),
          ),
        ),
    ],
  );

  Widget _heading(
    BuildContext context,
    MapHexCoordinate? coordinate,
    bool compact,
  ) {
    final l10n = context.aonwL10n;
    final subject = entry.subjects.firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subject?.unitKind case final kind?)
          Padding(
            padding: EdgeInsets.only(right: compact ? 8 : 10),
            child: AonwSpriteThumbnail(
              frame: SpriteFrameId('unit.${kind.name}.idle.0'),
              size: compact ? 34 : 40,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AonwSpacing.xs,
            children: [
              Text(
                l10n.activityText(entry.kind.name),
                style: AonwTextStyles.sectionHeader.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
              Text(
                l10n.activityTurn(entry.turn),
                style: AonwTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        if (coordinate != null)
          IconButton(
            key: ValueKey(('activity-focus', entry.sequence)),
            tooltip: l10n.activityText('focus'),
            onPressed: () => onFocus(coordinate),
            style: IconButton.styleFrom(
              side: BorderSide.none,
              backgroundColor: Colors.transparent,
              minimumSize: const Size.square(44),
            ),
            icon: const Icon(Icons.my_location, size: 18),
          ),
      ],
    );
  }
}
