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
    final subject = entry.subjects.firstOrNull;
    final coordinate = entry.coordinate ?? subject?.coordinate;
    final details = activityEntryDetails(l10n, entry, playerNames);
    return Card(
      key: ValueKey(('activity-entry', entry.sequence)),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AonwSpacing.sm,
          children: [
            _heading(context, coordinate),
            for (final detail in details.take(2)) Text(detail),
            if (details.length > 2)
              ExpansionTile(
                key: ValueKey(('activity-entry-details', entry.sequence)),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AonwSpacing.sm),
                title: Text(l10n.activityText('details')),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AonwSpacing.sm,
                    children: [
                      for (final detail in details.skip(2)) Text(detail),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, MapHexCoordinate? coordinate) {
    final l10n = context.aonwL10n;
    final subject = entry.subjects.firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subject?.unitKind case final kind?)
          Padding(
            padding: const EdgeInsets.only(right: AonwSpacing.md),
            child: AonwSpriteThumbnail(
              frame: SpriteFrameId('unit.${kind.name}.idle.0'),
              size: 40,
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AonwSpacing.xs,
            children: [
              Text(
                l10n.activityText(entry.kind.name),
                style: AonwTextStyles.cardTitle,
              ),
              Text(l10n.activityTurn(entry.turn)),
            ],
          ),
        ),
        if (coordinate != null)
          IconButton(
            key: ValueKey(('activity-focus', entry.sequence)),
            tooltip: l10n.activityText('focus'),
            onPressed: () => onFocus(coordinate),
            icon: const Icon(Icons.my_location),
          ),
      ],
    );
  }
}
