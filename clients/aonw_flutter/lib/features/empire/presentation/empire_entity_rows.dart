import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../artifacts/read_model/artifact_view.dart';
import '../../cities/presentation/city_turn_overview.dart' show CityQueueLabel;
import '../../cities/read_model/city_view.dart';
import '../../map/presentation/location_direction.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

part 'empire_city_card.dart';
part 'empire_unit_card.dart';

final class EmpireUnitRow extends StatelessWidget {
  const EmpireUnitRow({
    required this.summary,
    required this.player,
    required this.movementUnitsPerPoint,
    required this.onUnit,
    this.showSprite = false,
    this.warning,
    super.key,
  });

  final EmpireUnitSummaryView summary;
  final PlayerMapView player;
  final int? movementUnitsPerPoint;
  final ValueChanged<String> onUnit;
  final bool showSprite;
  final String? warning;

  static String displayName(AonwLocalizations l10n, VisibleUnitView unit) {
    final name = unit.name.trim();
    final generic =
        name.replaceAll(' ', '').toLowerCase() == unit.kind.name.toLowerCase();
    return name.isEmpty || generic
        ? l10n.presentationName(unit.kind.name)
        : name;
  }

  @override
  Widget build(BuildContext context) {
    final unit = player.controlledUnitById(summary.unitId);
    if (unit == null || unit.kind != summary.kind) {
      return const SizedBox.shrink();
    }
    final l10n = context.aonwL10n;
    final name = displayName(l10n, unit);
    final work = switch (summary.work) {
      UnitWorkStateView.ready => l10n.empireText('ready'),
      UnitWorkStateView.ordered => l10n.empireStatsOrders,
      UnitWorkStateView.waiting => l10n.empireStatsNoMovement,
    };
    final orders = _orders(l10n, unit);
    final stats = _stats(l10n, unit);
    if (showSprite) {
      return _unitCard(context, unit, name, work, orders, stats);
    }
    return ListTile(
      key: ValueKey(('empire-unit', unit.id)),
      contentPadding: EdgeInsets.zero,
      title: Text(name, style: AonwTextStyles.bodyStrong),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text([work, ...orders].join(' · '), style: AonwTextStyles.bodySmall),
          if (stats.isNotEmpty)
            Text(
              stats.map((stat) => stat.$2).join(' · '),
              style: AonwTextStyles.bodySmall.copyWith(
                color: AonwColorTokens.brandLight,
              ),
            ),
        ],
      ),
      trailing: Tooltip(
        message: l10n.empireShowUnitTooltip,
        child: const Icon(Icons.my_location),
      ),
      onTap: () => onUnit(unit.id),
    );
  }

  List<(AonwToolbarIconData, String)> _stats(
    AonwLocalizations l10n,
    VisibleUnitView unit,
  ) {
    final factor = movementUnitsPerPoint;
    return [
      if (factor != null && factor > 0)
        (
          AonwToolbarIconData.move,
          l10n.unitSelectionMovementSubtitle(
            NumberFormat(
              '0.#',
              l10n.localeName,
            ).format(unit.movementUnits / factor),
          ),
        ),
      if (unit.hitPoints != null && unit.maximumHitPoints != null)
        (
          AonwToolbarIconData.heartPlus,
          '${l10n.eventCombatStatHp} ${unit.hitPoints}/${unit.maximumHitPoints}',
        ),
    ];
  }

  List<String> _orders(AonwLocalizations l10n, VisibleUnitView unit) => [
    if (unit.posture != VisibleUnitPosture.active)
      l10n.empireText(unit.posture.name),
    if (unit.workerJob != null) l10n.empireText('building'),
    if (unit.workerAssignment != null) l10n.empireText('working'),
    if (unit.excavatingArtifactId != null) l10n.empireText('excavating'),
    if (unit.cityFoundingRemainingTurns != null) l10n.empireText('founding'),
    if (unit.merchantRouteDestinationCityId case final destination?)
      [
        l10n.merchantText('routeTitle'),
        ?_merchantDestination(l10n, unit, destination),
      ].join(' → ')
    else if (unit.queuedTarget case final hex?)
      [
        l10n.empireText('enRoute'),
        _destination(l10n, unit.coordinate, hex),
      ].join(' → '),
  ];

  String? _merchantDestination(
    AonwLocalizations l10n,
    VisibleUnitView unit,
    String destination,
  ) {
    final city = player.cityById(destination);
    if (city != null &&
        player.fog.visibilityAt(city.center) == MapFogVisibilityView.visible) {
      return city.name;
    }
    // Only the unit's own itinerary discloses a destination through fog.
    final target = unit.merchantRoute?.target;
    return target == null
        ? null
        : locationDirection(l10n, unit.coordinate, target);
  }

  String _destination(
    AonwLocalizations l10n,
    MapHexCoordinate origin,
    MapHexCoordinate target,
  ) {
    final city = player.fog.visibilityAt(target) == MapFogVisibilityView.visible
        ? player.cityAt(target)
        : null;
    return city?.name ?? locationDirection(l10n, origin, target);
  }
}

extension EmpireCityReview on EmpireCitySummaryView {
  bool get orderWithoutOutput => producing && production == 0;
  bool get noFoodDeposit => food <= 0;
}

final class EmpireCityRow extends StatelessWidget {
  const EmpireCityRow({
    required this.summary,
    required this.player,
    required this.onCity,
    this.onProduction,
    this.shortcut = false,
    super.key,
  });

  final EmpireCitySummaryView summary;
  final PlayerMapView player;
  final ValueChanged<String> onCity;
  final ValueChanged<String>? onProduction;
  final bool shortcut;

  @override
  Widget build(BuildContext context) {
    final city = player.controlledCityById(summary.cityId);
    if (city == null) return const SizedBox.shrink();
    final l10n = context.aonwL10n;
    final leading = AonwSpriteThumbnail(
      frame: MapSpriteCatalog.city(city),
      size: 48,
    );
    final key = ValueKey(('empire-city', city.id));
    if (shortcut) return _cityCard(context, city, leading, key);
    return ExpansionTile(
      key: key,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.all(AonwSpacing.sm),
      leading: leading,
      title: Text(city.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _production(l10n, city),
            style: AonwTextStyles.bodyStrong.copyWith(
              color: summary.producing
                  ? AonwColorTokens.brandLight
                  : AonwColorTokens.warning,
            ),
          ),
          Text(
            '${l10n.empireText('population')}: ${summary.population} · '
            '${l10n.empireStatsTotalBuildings}: ${summary.buildings} · '
            '${l10n.empireStatsTerritory}: ${summary.territoryHexes} · '
            '${l10n.empireStatsStoredArtifacts}: ${summary.storedArtifacts}',
            style: AonwTextStyles.bodySmall,
          ),
          for (final artifact in player.artifactsAt(city.center))
            if (artifact.location case StoredArtifactLocationView(
              :final cityId,
            ) when cityId == city.id)
              Text(
                l10n.artifactName(artifact.kind.name),
                style: AonwTextStyles.bodyStrong,
              ),
        ],
      ),
      children: [
        TextButton.icon(
          onPressed: () => onCity(city.id),
          icon: const Icon(Icons.my_location),
          label: Text(l10n.empireShowCityTooltip),
        ),
      ],
    );
  }

  String _production(AonwLocalizations l10n, CityView city) {
    if (!summary.producing) return l10n.empireText('idle');
    final queue = city.ownedDetails?.productionQueue;
    if (queue == null) return l10n.empireText('producing');
    final name = queue.localizedName(l10n);
    return '${l10n.productionText('current')}: $name';
  }
}
