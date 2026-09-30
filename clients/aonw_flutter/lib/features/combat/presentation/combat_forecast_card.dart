import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/combat_view.dart';

/// Displays engine-provided statistics without predicting a roll or outcome.
final class CombatForecastCard extends StatelessWidget {
  const CombatForecastCard({
    required this.preview,
    required this.player,
    super.key,
  });

  final CombatPreviewView preview;
  final PlayerMapView player;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const ValueKey('combat-forecast-card'),
    decoration: BoxDecoration(
      color: AonwColorTokens.surface.withAlpha(182),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(85)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            context.aonwL10n.combatForecastTitle,
            style: AonwTextStyles.sectionHeader.copyWith(
              color: AonwColorTokens.brandLight,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _participant(context, true)),
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 34, 8, 0),
                child: AonwToolbarIcon(
                  AonwToolbarIconData.arrowRight,
                  size: 20,
                  color: AonwColorTokens.brand,
                ),
              ),
              Expanded(child: _participant(context, false)),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _participant(BuildContext context, bool attacker) {
    final l10n = context.aonwL10n;
    final stats = attacker ? preview.attacker : preview.defender;
    final names = _participantNames(context, attacker);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 6,
      children: [
        Text(
          attacker ? l10n.combatAttackerLabel : l10n.combatDefenderLabel,
          textAlign: TextAlign.center,
          style: AonwTextStyles.labelSmall.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
        Text(
          names.name,
          textAlign: TextAlign.center,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.textBright,
          ),
        ),
        if (names.owner case final owner?)
          Text(
            owner,
            textAlign: TextAlign.center,
            style: AonwTextStyles.bodySmall,
          ),
        Text(
          '${stats.hitPoints} HP',
          textAlign: TextAlign.center,
          style: AonwTextStyles.cardTitle.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: [
            _stat(AonwToolbarIconData.attack, stats.attack),
            _stat(AonwToolbarIconData.defense, stats.defense),
          ],
        ),
      ],
    );
  }

  ({String name, String? owner}) _participantNames(
    BuildContext context,
    bool attacker,
  ) {
    final l10n = context.aonwL10n;
    final unit = attacker
        ? player.controlledUnitById(preview.attackerUnitId)
        : preview.target.kind == CombatTargetKindView.unit
        ? player.visibleUnitById(preview.target.id)
        : null;
    final city = attacker || preview.target.kind != CombatTargetKindView.city
        ? null
        : player.cityById(preview.target.id);
    final name = unit == null
        ? city?.name ?? l10n.turnText('combatTarget')
        : unit.name.isEmpty
        ? l10n.presentationName(unit.kind.name)
        : unit.name;
    final ownerId = unit?.ownerPlayerId ?? city?.ownerPlayerId;
    return (
      name: name,
      owner: player.participants
          .where((value) => value.id == ownerId)
          .firstOrNull
          ?.name,
    );
  }

  Widget _stat(AonwToolbarIconData icon, int value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwToolbarIcon(icon, size: 16, color: AonwColorTokens.brand),
      const SizedBox(width: 4),
      Text('$value', style: AonwTextStyles.bodySmall),
    ],
  );
}
