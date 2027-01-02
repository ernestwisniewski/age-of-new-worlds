import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../design_system/widgets/aonw_icon_button.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'repair_worker_link.dart';

/// The HUD shows unacknowledged sites. The economy panel retains all damage.
final class ImprovementDamageLocations extends StatefulWidget {
  const ImprovementDamageLocations({
    required this.player,
    required this.sites,
    required this.onFocus,
    this.onDismiss,
    this.onPlan,
    this.onUnit,
    super.key,
  });

  final PlayerMapView player;
  final List<MapHexCoordinate> sites;
  final ValueChanged<MapHexCoordinate>? onFocus;
  final VoidCallback? onDismiss;
  final VoidCallback? onPlan;
  final ValueChanged<String>? onUnit;

  @override
  State<ImprovementDamageLocations> createState() =>
      _ImprovementDamageLocationsState();
}

final class _ImprovementDamageLocationsState
    extends State<ImprovementDamageLocations> {
  static const _limit = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final material = MaterialLocalizations.of(context);
    final sites = widget.sites;
    return Semantics(
      liveRegion: widget.onDismiss != null,
      child: AonwHudSurface(
        opaque: true,
        accent: AonwColorTokens.warning,
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(l10n, material),
            Text(l10n.improvementDamageHint, style: AonwTextStyles.bodySmall),
            if (widget.onPlan != null)
              AonwButton(
                key: const ValueKey('improvement-damage-plan'),
                label: l10n.roadRepairFind,
                icon: const Icon(Icons.build_outlined, size: 16),
                onPressed: widget.onPlan,
              ),
            for (final hex in _expanded ? sites : sites.take(_limit)) ...[
              _target(l10n, hex),
              ?repairWorkerLink(
                l10n,
                widget.player,
                hex,
                field: true,
                onUnit: widget.onUnit,
              ),
            ],
            if (!_expanded && sites.length > _limit)
              AonwButton(
                key: const ValueKey('improvement-damage-more'),
                label: '+${sites.length - _limit}',
                semanticLabel: material.moreButtonTooltip,
                variant: AonwButtonVariant.quiet,
                onPressed: () => setState(() => _expanded = true),
              ),
          ],
        ),
      ),
    );
  }

  Widget _heading(AonwLocalizations l10n, MaterialLocalizations material) =>
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.improvementDamageCount(widget.sites.length),
              style: AonwTextStyles.bodyStrong,
            ),
          ),
          if (widget.onDismiss case final dismiss?)
            AonwIconButton(
              key: const ValueKey('improvement-damage-dismiss'),
              tooltip: material.closeButtonTooltip,
              icon: Icons.close,
              onPressed: dismiss,
            ),
        ],
      );

  Widget _target(AonwLocalizations l10n, MapHexCoordinate hex) {
    final target = widget.player.damagedImprovements[hex]!;
    final name = l10n.presentationName(target.name);
    final focus = widget.onFocus;
    return AonwButton(
      key: ValueKey(('improvement-damage-focus', hex)),
      label: '$name · (${hex.col}, ${hex.row})',
      semanticLabel: '$name · ${l10n.roadDamageFocus(hex.col, hex.row)}',
      icon: const Icon(Icons.my_location, size: 16),
      variant: AonwButtonVariant.quiet,
      onPressed: focus == null ? null : () => focus(hex),
    );
  }
}
