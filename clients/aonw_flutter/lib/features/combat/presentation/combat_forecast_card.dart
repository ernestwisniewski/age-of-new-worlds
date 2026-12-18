import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/combat_view.dart';
import 'combat_health_ring.dart';

typedef _Participant = ({String name, String? owner, int? currentHp});

/// Displays the current health and the disclosed ranges, without resolving a roll.
final class CombatForecastCard extends StatelessWidget {
  const CombatForecastCard({
    required this.preview,
    required this.player,
    super.key,
  });

  final CombatPreviewView preview;
  final PlayerMapView player;

  String subtitle(BuildContext context) {
    String label(_Participant side) =>
        side.owner == null ? side.name : '${side.owner}: ${side.name}';
    return '${label(_participant(context, true))} → '
        '${label(_participant(context, false))}';
  }

  _Participant _participant(BuildContext context, bool attacker) {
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
      currentHp: unit?.hitPoints ?? city?.hitPoints,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 360;
      final size = constraints.maxWidth - 22 < 310
          ? 88.0
          : compact
          ? 98.0
          : 112.0;
      return Container(
        key: const ValueKey('combat-forecast-card'),
        padding: EdgeInsets.fromLTRB(10, compact ? 9 : 10, 10, 10),
        decoration: BoxDecoration(
          color: AonwColorTokens.surface.withAlpha(182),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AonwColorTokens.brand.withAlpha(85)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: compact ? 8 : 10,
          children: [
            CombatSectionTitle(
              icon: AonwToolbarIconData.stats,
              title: context.aonwL10n.combatForecastTitle,
            ),
            _banner(context, compact),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _side(context, true, size)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10),
                  child: _divider(size),
                ),
                Expanded(child: _side(context, false, size)),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _banner(BuildContext context, bool compact) {
    final l10n = context.aonwL10n;
    const accent = AonwColorTokens.info;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 7 : 8,
      ),
      decoration: BoxDecoration(
        color: accent.withAlpha(22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accent.withAlpha(175)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AonwToolbarIcon(
            AonwToolbarIconData.info,
            size: 16,
            color: accent,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${l10n.turnText('combatOutgoing')}: $_outgoing',
                  style: AonwTextStyles.bodySmall.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${l10n.turnText('combatRetaliation')}: '
                  '${_retaliation ?? l10n.turnText('combatNone')}',
                  style: AonwTextStyles.bodySmall.copyWith(
                    fontSize: compact ? 10 : 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _outgoing =>
      '${preview.outgoingDamageMin}–${preview.outgoingDamageMax}';

  String? get _retaliation {
    final min = preview.retaliationDamageMin;
    final max = preview.retaliationDamageMax;
    return min == null || max == null ? null : '$min–$max';
  }

  Widget _side(BuildContext context, bool attacker, double size) {
    final l10n = context.aonwL10n;
    final side = _participant(context, attacker);
    final damage = attacker ? _retaliation : _outgoing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          side.owner ??
              (attacker ? l10n.combatAttackerLabel : l10n.combatDefenderLabel),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AonwTextStyles.labelSmall.copyWith(
            color: AonwColorTokens.brandLight.withAlpha(230),
          ),
        ),
        const SizedBox(height: 5),
        CombatHealthRing(
          key: ValueKey(
            attacker ? 'combat-attacker-ring' : 'combat-defender-ring',
          ),
          attacker: attacker,
          size: size,
          hitPoints: side.currentHp,
          maximum: (attacker ? preview.attacker : preview.defender).hitPoints,
        ),
        const SizedBox(height: 7),
        Text(
          side.name,
          textAlign: TextAlign.center,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.textBright,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          damage == null
              ? l10n.turnText('combatNone')
              : '−($damage) ${l10n.eventCombatStatHp}',
          textAlign: TextAlign.center,
          style: AonwTextStyles.chipLabel.copyWith(
            color: damage == null
                ? AonwColorTokens.textSecondary
                : Color.lerp(
                    AonwColorTokens.danger,
                    AonwColorTokens.textBright,
                    .35,
                  ),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _divider(double size) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(height: size * .34),
      Text(
        'VS',
        style: AonwTextStyles.labelSmall.copyWith(
          color: AonwColorTokens.brandLight,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 3),
      AonwToolbarIcon(
        AonwToolbarIconData.arrowRight,
        size: 18,
        color: AonwColorTokens.brand.withAlpha(190),
      ),
    ],
  );
}

final class CombatSectionTitle extends StatelessWidget {
  const CombatSectionTitle({
    required this.icon,
    required this.title,
    super.key,
  });
  final AonwToolbarIconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AonwToolbarIcon(
        icon,
        size: 15,
        color: AonwColorTokens.brandLight.withAlpha(220),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          title,
          style: AonwTextStyles.sectionHeader.copyWith(
            color: AonwColorTokens.brandLight,
          ),
        ),
      ),
    ],
  );
}
