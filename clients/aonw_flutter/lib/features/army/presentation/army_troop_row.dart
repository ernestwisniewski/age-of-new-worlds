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
    final target = detachment?.destination;
    final destination = target == null
        ? null
        : l10n.hexLabel(target.col, target.row);
    return Container(
      margin: EdgeInsets.symmetric(vertical: compact ? 0 : AonwSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: AonwSpacing.xs),
      decoration: BoxDecoration(
        color: destination == null
            ? AonwColorTokens.card
            : AonwColorTokens.cardAccent,
        borderRadius: BorderRadius.circular(AonwRadii.panel),
      ),
      child: Row(
        children: [
          _artwork(kind),
          const SizedBox(width: AonwSpacing.sm),
          Expanded(child: _details(l10n, name, count, destination)),
          const SizedBox(width: AonwSpacing.sm),
          _detachButton(l10n, name, destination),
        ],
      ),
    );
  }

  // The split button announces the destination. Read the troop and count once.
  Widget _details(
    AonwLocalizations l10n,
    String name,
    String count,
    String? destination,
  ) => Semantics(
    container: true,
    label: l10n.armyTroopCount(name, count),
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AonwSpacing.sm,
          children: [
            Text(name, style: AonwTextStyles.bodyStrong),
            if (detachment?.destination case final target? when compact)
              _targetLabel('→ ${target.col}, ${target.row}'),
            Text(
              count,
              key: ValueKey(('army-troop-count', troop.kind)),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: AonwColorTokens.brandLight,
                fontSize: 15,
              ),
            ),
          ],
        ),
        if (!compact && destination != null)
          _targetLabel('${l10n.unitActionLabel('detachTroop')} → $destination'),
      ],
    ),
  );

  Widget _targetLabel(String text) => Text(
    text,
    key: ValueKey(('army-detachment-target', troop.kind)),
    style: AonwTextStyles.cardMeta.copyWith(
      color: AonwColorTokens.scienceAccent,
    ),
  );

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

  Widget _detachButton(
    AonwLocalizations l10n,
    String name,
    String? destination,
  ) {
    final label = l10n.armyDetachTroop(name);
    final tooltip = destination == null ? label : '$label · $destination';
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
