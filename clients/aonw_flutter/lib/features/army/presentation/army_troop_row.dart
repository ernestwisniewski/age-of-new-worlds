import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../logistics/read_model/unit_logistics_view.dart';
import '../../map/read_model/player_map_view.dart';

/// A disclosed troop count and its native detachment choice.
final class ArmyTroopRow extends StatelessWidget {
  const ArmyTroopRow({
    required this.troop,
    required this.detachment,
    required this.onDetach,
    this.compact = false,
    super.key,
  });

  final VisibleArmyTroopView troop;
  final DetachmentOptionView? detachment;
  final VoidCallback? onDetach;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final kind = VisibleUnitKind.values
        .where((kind) => kind.name == troop.kind)
        .firstOrNull;
    final name = kind == null
        ? l10n.armyUnknownTroop
        : l10n.presentationName(kind.name);
    final count = NumberFormat.decimalPattern(
      l10n.localeName,
    ).format(troop.count);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 0 : AonwSpacing.xs),
      child: Row(
        children: [
          _artwork(kind),
          const SizedBox(width: AonwSpacing.sm),
          Expanded(child: Text(name, style: AonwTextStyles.bodyStrong)),
          const SizedBox(width: AonwSpacing.sm),
          Semantics(
            label: l10n.armyTroopCount(name, count),
            child: ExcludeSemantics(
              child: Text(
                count,
                key: ValueKey(('army-troop-count', troop.kind)),
                style: AonwTextStyles.bodySmall,
                textAlign: TextAlign.end,
              ),
            ),
          ),
          const SizedBox(width: AonwSpacing.sm),
          _detachButton(l10n, name),
        ],
      ),
    );
  }

  Widget _artwork(VisibleUnitKind? kind) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: 42,
      child: kind == null
          ? const AonwToolbarIcon(
              AonwToolbarIconData.army,
              color: AonwColorTokens.textSecondary,
            )
          : AonwSpriteThumbnail(
              frame: MapSpriteCatalog.idleUnitSequence(kind).frame(0),
              size: 42,
            ),
    ),
  );

  Widget _detachButton(AonwLocalizations l10n, String name) {
    final destination = detachment?.destination;
    final label = l10n.armyDetachTroop(name);
    final tooltip = destination == null
        ? label
        : '$label · ${l10n.hexLabel(destination.col, destination.row)}';
    final troopKind = LogisticsTroopKindView.values
        .where((kind) => kind.name == troop.kind)
        .firstOrNull;
    return AonwToolbarButton(
      key: ValueKey(('unit-logistics', 'detachTroop', troopKind ?? troop.kind)),
      tooltip: tooltip,
      icon: AonwToolbarIconData.split,
      information: true,
      onPressed: onDetach,
    );
  }
}
