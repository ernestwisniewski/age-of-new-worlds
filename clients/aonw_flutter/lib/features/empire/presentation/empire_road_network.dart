import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../workers/read_model/worker_view.dart';

/// Uses only the recipient projection. A blockade can coexist with a detour.
final class EmpireRoadNetwork extends StatelessWidget {
  const EmpireRoadNetwork({
    required this.player,
    required this.onCity,
    required this.onRoad,
    this.onPlanRepairs,
    this.onUnit,
    super.key,
  });

  final PlayerMapView player;
  final ValueChanged<String> onCity;
  final ValueChanged<MapHexCoordinate>? onRoad;
  final VoidCallback? onPlanRepairs;
  final ValueChanged<String>? onUnit;

  @override
  Widget build(BuildContext context) {
    final cities = [
      for (final city in player.cities)
        if (city.ownerPlayerId == player.actorPlayerId &&
            city.ownedDetails != null)
          city,
    ];
    final blocks = _visibleBlockades();
    final l10n = context.aonwL10n;
    return Material(
      key: PageStorageKey(('empire-roads', player.actorPlayerId)),
      color: AonwColorTokens.card,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AonwRadii.panel)),
        side: BorderSide(color: AonwMapStyle.line),
      ),
      child: ExpansionTile(
        key: const ValueKey('empire-road-network'),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: AonwSpacing.md),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        iconColor: AonwColorTokens.brand,
        collapsedIconColor: AonwColorTokens.brand,
        title: _summary(l10n, cities, blocks.length),
        children: [
          if (onPlanRepairs != null)
            TextButton.icon(
              key: const ValueKey('empire-road-repairs'),
              icon: const Icon(Icons.build_outlined),
              label: Text(l10n.roadRepairFind),
              onPressed: onPlanRepairs,
            ),
          for (final hex in player.damagedRoads) ...[
            _road(l10n, hex, damaged: true),
            ?_repairWorker(l10n, hex),
          ],
          for (final hex in blocks) _road(l10n, hex, damaged: false),
          for (final city in cities) _city(l10n, city),
          const SizedBox(height: AonwSpacing.sm),
          Text(l10n.empireRoadLegend, style: AonwTextStyles.body),
          if (player.damagedRoads.isNotEmpty)
            Text(l10n.roadDamageHint, style: AonwTextStyles.body),
        ],
      ),
    );
  }

  List<MapHexCoordinate> _visibleBlockades() => [
    for (final road in player.roads)
      if (road.network == RoadNetworkStatusView.blockaded &&
          player.fog.visibilityAt(road.coordinate) ==
              MapFogVisibilityView.visible)
        road.coordinate,
  ];

  Widget _summary(AonwLocalizations l10n, List<CityView> cities, int blocks) {
    var count = 0;
    var gold = 0;
    var supply = 0;
    for (final city in cities) {
      if (city.ownedDetails?.roadConnection case final bonus?) {
        count++;
        gold += bonus.gold;
        supply += bonus.supply;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const AonwToolbarIcon(
              AonwToolbarIconData.road,
              size: 20,
              color: AonwColorTokens.brand,
            ),
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Text(
                '${l10n.empireRoadNetwork} · $count/${cities.length}',
                style: AonwTextStyles.commandLabel.copyWith(
                  color: AonwColorTokens.brandLight,
                ),
              ),
            ),
          ],
        ),
        if (count > 0)
          Text(
            l10n.empireRoadBenefit(gold, supply),
            style: AonwTextStyles.body,
          ),
        if (player.damagedRoads.isNotEmpty)
          _warning(l10n.roadDamageCount(player.damagedRoads.length)),
        if (blocks > 0) _warning(l10n.empireRoadBlockades(blocks)),
      ],
    );
  }

  Widget _warning(String message) => Text(
    message,
    style: AonwTextStyles.bodyStrong.copyWith(color: AonwColorTokens.warning),
  );

  Widget _road(
    AonwLocalizations l10n,
    MapHexCoordinate hex, {
    required bool damaged,
  }) {
    final focus = onRoad;
    return _row(
      key: ValueKey((
        damaged ? 'empire-road-damage' : 'empire-road-blockade',
        hex,
      )),
      onTap: focus == null ? null : () => focus(hex),
      icon: AonwToolbarIconData.warning,
      color: AonwColorTokens.warning,
      title: damaged
          ? l10n.roadDamageFocus(hex.col, hex.row)
          : l10n.empireRoadFocus(hex.col, hex.row),
    );
  }

  Widget? _repairWorker(AonwLocalizations l10n, MapHexCoordinate hex) {
    final unit = player.repairWorkers[hex] ?? player.stoppedRepairWorkers[hex];
    if (unit == null) return null;
    final site = unit.coordinate;
    final job = unit.workerJob;
    final visit = onUnit;
    final status = job == null ? l10n.roadRepairStopped : l10n.roadRepairActive;
    return Padding(
      padding: const EdgeInsets.only(left: AonwSpacing.md),
      child: _row(
        key: ValueKey(('empire-repair-worker', hex)),
        onTap: visit == null ? null : () => visit(unit.id),
        icon: AonwToolbarIconData.road,
        color: job == null
            ? AonwColorTokens.warning
            : AonwColorTokens.brandLight,
        title: '$status · (${site.col}, ${site.row})',
        detail: job == null
            ? l10n.workerBypassStopReason(unit.repairStop!.reason.name)
            : l10n.turnCountLabel(job.remainingTurns),
      ),
    );
  }

  Widget _city(AonwLocalizations l10n, CityView city) {
    final bonus = city.ownedDetails?.roadConnection;
    return _row(
      key: ValueKey(('empire-road-city', city.id)),
      onTap: () => onCity(city.id),
      icon: AonwToolbarIconData.cityFilled,
      color: bonus == null
          ? AonwColorTokens.textSecondary
          : AonwColorTokens.brandLight,
      title: city.name,
      detail: bonus == null
          ? l10n.empireRoadIsolated
          : l10n.empireRoadBenefit(bonus.gold, bonus.supply),
    );
  }

  Widget _row({
    required Key key,
    required VoidCallback? onTap,
    required AonwToolbarIconData icon,
    required Color color,
    required String title,
    String? detail,
  }) => Semantics(
    key: key,
    button: onTap != null,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
        child: Row(
          children: [
            AonwToolbarIcon(icon, size: 18, color: color),
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AonwTextStyles.bodyStrong.copyWith(color: color),
                  ),
                  if (detail != null) Text(detail, style: AonwTextStyles.body),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AonwColorTokens.textSecondary,
              ),
          ],
        ),
      ),
    ),
  );
}
