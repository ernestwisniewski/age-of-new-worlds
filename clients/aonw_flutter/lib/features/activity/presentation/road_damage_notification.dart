import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';

final class RoadDamageNotification extends StatefulWidget {
  const RoadDamageNotification({
    required this.roads,
    required this.onFocus,
    required this.onDismiss,
    super.key,
  });

  final List<MapHexCoordinate> roads;
  final ValueChanged<MapHexCoordinate> onFocus;
  final VoidCallback onDismiss;

  @override
  State<RoadDamageNotification> createState() => _RoadDamageNotificationState();
}

final class _RoadDamageNotificationState extends State<RoadDamageNotification> {
  static const _limit = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final material = MaterialLocalizations.of(context);
    final roads = widget.roads;
    return Semantics(
      liveRegion: true,
      child: AonwHudSurface(
        opaque: true,
        elevation: AonwHudElevation.floating,
        accent: AonwColorTokens.warning,
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.roadDamageCount(roads.length),
                    style: AonwTextStyles.bodyStrong,
                  ),
                ),
                AonwIconButton(
                  key: const ValueKey('road-damage-dismiss'),
                  tooltip: material.closeButtonTooltip,
                  icon: Icons.close,
                  onPressed: widget.onDismiss,
                ),
              ],
            ),
            _actions(l10n, material),
          ],
        ),
      ),
    );
  }

  Widget _actions(AonwLocalizations l10n, MaterialLocalizations material) {
    final roads = widget.roads;
    return Wrap(
      spacing: AonwSpacing.xs,
      children: [
        for (final hex in _expanded ? roads : roads.take(_limit))
          AonwButton(
            key: ValueKey(('road-damage-focus', hex)),
            label: '(${hex.col}, ${hex.row})',
            semanticLabel: l10n.roadDamageFocus(hex.col, hex.row),
            icon: const Icon(Icons.my_location, size: 16),
            variant: AonwButtonVariant.quiet,
            onPressed: () => widget.onFocus(hex),
          ),
        if (!_expanded && roads.length > _limit)
          AonwButton(
            key: const ValueKey('road-damage-more'),
            label: '+${roads.length - _limit}',
            semanticLabel: material.moreButtonTooltip,
            variant: AonwButtonVariant.quiet,
            onPressed: () => setState(() => _expanded = true),
          ),
      ],
    );
  }
}
