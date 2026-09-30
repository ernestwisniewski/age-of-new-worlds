import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../game/map/map_sprite_catalog.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_statistics.dart';

final class EmpireEntityGroups extends StatelessWidget {
  const EmpireEntityGroups({
    required this.view,
    required this.player,
    required this.onUnit,
    required this.onCity,
    super.key,
  });
  final EmpireOverviewView view;
  final PlayerMapView player;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final groups = <VisibleUnitKind, List<EmpireUnitSummaryView>>{};
    for (final unit in view.units) {
      groups.putIfAbsent(unit.kind, () => []).add(unit);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.unitsSection, style: AonwTextStyles.cardTitle),
        const SizedBox(height: AonwSpacing.sm),
        if (groups.isEmpty) Text(l10n.empireUnitsEmptyBody),
        for (final group in groups.entries)
          ExpansionTile(
            key: ValueKey(('empire-unit-group', group.key)),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: AonwSpacing.sm),
            leading: AonwSpriteThumbnail(
              frame: SpriteFrameId('unit.${group.key.name}.idle.0'),
              size: 40,
            ),
            title: Text(
              '${l10n.presentationName(group.key.name)} · ${group.value.length}',
            ),
            children: [for (final unit in group.value) _unit(context, unit)],
          ),
        const SizedBox(height: AonwSpacing.md),
        Text(l10n.commonCities, style: AonwTextStyles.cardTitle),
        const SizedBox(height: AonwSpacing.sm),
        if (view.cities.isEmpty) Text(l10n.empireCitiesEmptyBody),
        for (final city in view.cities) _city(context, city),
      ],
    );
  }

  Widget _unit(BuildContext context, EmpireUnitSummaryView summary) {
    final unit = player.controlledUnitById(summary.unitId)!;
    final l10n = context.aonwL10n;
    final work = switch (summary.work) {
      UnitWorkStateView.ready => l10n.empireText('ready'),
      UnitWorkStateView.ordered => l10n.empireStatsOrders,
      UnitWorkStateView.waiting => l10n.empireStatsNoMovement,
    };
    return ListTile(
      key: ValueKey(('empire-unit', unit.id)),
      title: Text(unit.name),
      subtitle: Text(work),
      trailing: IconButton(
        tooltip: l10n.empireShowUnitTooltip,
        onPressed: () => onUnit(unit.id),
        icon: const Icon(Icons.my_location),
      ),
      onTap: () => onUnit(unit.id),
    );
  }

  Widget _city(BuildContext context, EmpireCitySummaryView summary) {
    final city = player.controlledCityById(summary.cityId)!;
    final l10n = context.aonwL10n;
    return ExpansionTile(
      key: ValueKey(('empire-city', city.id)),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.all(AonwSpacing.sm),
      leading: AonwSpriteThumbnail(
        frame: MapSpriteCatalog.city(city),
        size: 48,
      ),
      title: Text(city.name),
      subtitle: Text(
        '${l10n.empireText('population')}: ${summary.population} · '
        '${l10n.empireStatsTotalBuildings}: ${summary.buildings} · '
        '${l10n.empireStatsTerritory}: ${summary.territoryHexes} · '
        '${l10n.empireStatsStoredArtifacts}: ${summary.storedArtifacts}',
      ),
      children: [
        Text(l10n.empireText(summary.producing ? 'producing' : 'idle')),
        const SizedBox(height: AonwSpacing.sm),
        TextButton.icon(
          onPressed: () => onCity(city.id),
          icon: const Icon(Icons.my_location),
          label: Text(l10n.empireShowCityTooltip),
        ),
      ],
    );
  }
}

final class EmpireCityComparison extends StatelessWidget {
  const EmpireCityComparison({
    required this.view,
    required this.player,
    required this.onCity,
    super.key,
  });
  final EmpireOverviewView view;
  final PlayerMapView player;
  final ValueChanged<String> onCity;

  List<(String, int)> _metrics(
    BuildContext context,
    EmpireCitySummaryView city,
  ) {
    final l10n = context.aonwL10n;
    return [
      (l10n.empireText('population'), city.population),
      (l10n.empireStatsMetricProduction, city.production),
      (l10n.empireStatsMetricFood, city.food),
      (l10n.empireStatsMetricGold, city.gold),
      (l10n.empireText('science'), city.science),
      (l10n.empireText('defense'), city.defense),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final maxima = <String, int>{};
    for (final city in view.cities.take(6)) {
      for (final (label, value) in _metrics(context, city)) {
        final maximum = maxima[label] ?? 0;
        if (value.abs() > maximum) maxima[label] = value.abs();
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.empireStatsCityComparisonTitle,
          style: AonwTextStyles.cardTitle,
        ),
        if (view.cities.isEmpty) Text(l10n.empireStatsEmptyCities),
        for (final city in view.cities.take(6)) ...[
          const SizedBox(height: AonwSpacing.sm),
          TextButton(
            onPressed: () => onCity(city.cityId),
            child: Text(player.controlledCityById(city.cityId)!.name),
          ),
          EmpireChart(
            title: l10n.empireStatsCityComparisonTitle,
            empty: l10n.empireStatsEmptyCities,
            rows: _metrics(context, city),
            maxima: maxima,
          ),
        ],
      ],
    );
  }
}
