import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/combat_view.dart';
import 'combat_health_ring.dart';

typedef _Participant = ({
  String name,
  String? owner,
  int? currentHp,
  MapHexCoordinate? position,
});

/// Displays the current health and the disclosed ranges, without resolving a roll.
final class CombatForecastCard extends StatelessWidget {
  const CombatForecastCard({
    required this.preview,
    required this.player,
    this.map,
    super.key,
  });

  final CombatPreviewView preview;
  final PlayerMapView player;
  final MapView? map;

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
    final ownerId = unit?.ownerPlayerId ?? city?.ownerPlayerId;
    final owner = player.participants
        .where((value) => value.id == ownerId)
        .firstOrNull;
    return (
      name: unit == null
          ? city?.name ?? l10n.turnText('combatTarget')
          : l10n.presentationName(unit.kind.name),
      owner: owner == null ? null : l10n.countryName(owner.country.name),
      currentHp: unit?.hitPoints ?? city?.hitPoints,
      position: unit?.coordinate ?? city?.center,
    );
  }

  Widget? _location(
    AonwLocalizations l10n,
    MapHexCoordinate? hex,
    bool attacker,
    TextAlign align,
  ) {
    if (hex == null ||
        player.fog.visibilityAt(hex) != MapFogVisibilityView.visible) {
      return null;
    }
    final label = l10n.hexLabel(hex.col, hex.row);
    final tile = map?.contentHash == preview.stamp.mapHash
        ? map?.tileAt(hex)
        : null;
    return Text(
      tile == null
          ? label
          : '$label · ${l10n.hexInspectionTerrain(tile.displayTerrain.name)}',
      key: ValueKey(
        attacker ? 'combat-attacker-location' : 'combat-defender-location',
      ),
      textAlign: align,
      style: AonwTextStyles.bodySmall,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 360;
      final stacked =
          constraints.maxWidth < MediaQuery.textScalerOf(context).scale(240);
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
            if (stacked) ...[
              _side(context, true, size, stacked: true),
              const Divider(height: 1, color: AonwColorTokens.chipSurfaceDim),
              _side(context, false, size, stacked: true),
            ] else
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

  Widget _side(
    BuildContext context,
    bool attacker,
    double size, {
    bool stacked = false,
  }) {
    final l10n = context.aonwL10n;
    final side = _participant(context, attacker);
    final damage = attacker ? _retaliation : _outgoing;
    final align = stacked ? TextAlign.start : TextAlign.center;
    final ring = _healthRing(attacker, size, side.currentHp);
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          _role(l10n, side, attacker, stacked),
          textAlign: TextAlign.start,
          style: AonwTextStyles.labelSmall.copyWith(
            color: AonwColorTokens.brandLight.withAlpha(230),
          ),
        ),
        if (!stacked) ...[const SizedBox(height: 5), ring],
        SizedBox(height: stacked ? 2 : 7),
        Text(
          side.name,
          textAlign: align,
          style: AonwTextStyles.bodyStrong.copyWith(
            color: AonwColorTokens.textBright,
          ),
        ),
        ?_location(l10n, side.position, attacker, align),
        const SizedBox(height: 3),
        Text(
          damage == null
              ? l10n.turnText('combatNone')
              : '−($damage) ${l10n.eventCombatStatHp}',
          textAlign: align,
          style: _damageStyle(damage),
        ),
      ],
    );
    if (!stacked) return details;
    return Row(
      spacing: 10,
      children: [
        ring,
        Expanded(child: details),
      ],
    );
  }

  String _role(
    AonwLocalizations l10n,
    _Participant side,
    bool attacker,
    bool stacked,
  ) {
    final role = attacker ? l10n.combatAttackerLabel : l10n.combatDefenderLabel;
    final owner = side.owner;
    if (owner == null) return role;
    return stacked ? '$role · $owner' : owner;
  }

  Widget _healthRing(bool attacker, double size, int? current) =>
      CombatHealthRing(
        key: ValueKey(
          attacker ? 'combat-attacker-ring' : 'combat-defender-ring',
        ),
        attacker: attacker,
        size: size,
        hitPoints: current,
        maximum: (attacker ? preview.attacker : preview.defender).hitPoints,
      );

  TextStyle _damageStyle(String? damage) => AonwTextStyles.chipLabel.copyWith(
    color: damage == null
        ? AonwColorTokens.textSecondary
        : Color.lerp(AonwColorTokens.danger, AonwColorTokens.textBright, .35),
    fontWeight: FontWeight.w700,
  );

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
