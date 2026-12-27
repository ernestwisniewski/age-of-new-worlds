import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../l10n/l10n.dart';
import '../application/activity_notification_inbox.dart';
import 'activity_entry_copy.dart';

final class ActivityNotificationCard extends StatefulWidget {
  const ActivityNotificationCard({
    required this.notification,
    required this.playerNames,
    required this.onDismiss,
    required this.onHistory,
    required this.onInteraction,
    this.onFocus,
    super.key,
  });
  final ActivityNotification notification;
  final Map<String, String> playerNames;
  final VoidCallback onDismiss;
  final VoidCallback onHistory;
  final VoidCallback? onFocus;
  final ValueChanged<bool> onInteraction;

  @override
  State<ActivityNotificationCard> createState() =>
      _ActivityNotificationCardState();
}

final class _ActivityNotificationCardState
    extends State<ActivityNotificationCard> {
  var _hovered = false;
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final item = widget.notification;
    final title = item.grouped
        ? l10n.activityNotificationGroup(item.count)
        : l10n.activityText(item.entry.kind.name);
    final details = item.grouped
        ? _summary(l10n)
        : activityEntryDetails(
            l10n,
            item.entry,
            widget.playerNames,
          ).take(2).join(' · ');
    return MouseRegion(
      onEnter: (_) => _interact(hovered: true),
      onExit: (_) => _interact(hovered: false),
      child: Focus(
        onFocusChange: (value) => _interact(focused: value),
        child: Semantics(
          liveRegion: true,
          child: AonwHudSurface(
            opaque: true,
            elevation: AonwHudElevation.floating,
            accent:
                widget.notification.priority ==
                    ActivityNotificationPriority.important
                ? AonwColorTokens.warning
                : AonwColorTokens.brand,
            padding: const EdgeInsets.all(AonwSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(context, title),
                if (details.isNotEmpty) Text(details),
                _actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _summary(AonwLocalizations l10n) {
    final counts = widget.notification.counts.entries;
    final remaining = counts.skip(2).fold(0, (sum, entry) => sum + entry.value);
    return [
      for (final entry in counts.take(2))
        '${l10n.activityText(entry.key.name)} ×${entry.value}',
      if (remaining > 0) '+$remaining',
    ].join(' · ');
  }

  Widget _heading(BuildContext context, String title) => Row(
    children: [
      Expanded(child: Text(title, style: AonwTextStyles.bodyStrong)),
      AonwIconButton(
        key: ValueKey((
          'dismiss-activity-notification',
          widget.notification.entry.sequence,
        )),
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        icon: Icons.close,
        onPressed: widget.onDismiss,
      ),
    ],
  );

  Widget _actions(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: AonwSpacing.xs,
    children: [
      AonwButton(
        key: ValueKey((
          'activity-notification-history',
          widget.notification.entry.sequence,
        )),
        variant: AonwButtonVariant.quiet,
        label: context.aonwL10n.activityText('title'),
        onPressed: widget.onHistory,
      ),
      if (widget.onFocus case final focus?)
        AonwIconButton(
          key: ValueKey((
            'activity-notification-focus',
            widget.notification.entry.sequence,
          )),
          tooltip: context.aonwL10n.activityText('focus'),
          icon: Icons.my_location,
          onPressed: focus,
        ),
    ],
  );

  void _interact({bool? hovered, bool? focused}) {
    _hovered = hovered ?? _hovered;
    _focused = focused ?? _focused;
    widget.onInteraction(_hovered || _focused);
  }
}
