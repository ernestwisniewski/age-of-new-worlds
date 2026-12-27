import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/assets/sprite_frame_id.dart';
import '../../../design_system/widgets/aonw_sprite_thumbnail.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_entity_rows.dart';
import 'empire_statistics.dart';

final class EmpireEntityGroups extends StatelessWidget {
  const EmpireEntityGroups({
    required this.view,
    required this.cities,
    required this.player,
    required this.onUnit,
    required this.onCity,
    super.key,
  });
  final EmpireOverviewView view;
  final List<EmpireCitySummaryView> cities;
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
          KeyedSubtree(
            key: PageStorageKey(('empire-unit-section', group.key)),
            child: ExpansionTile(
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
              // A single unit's readiness is already shown in the overview.
              subtitle: view.units.length < 2
                  ? null
                  : Text(
                      '${l10n.empireText('ready')}: ${group.value.where((unit) => unit.work == UnitWorkStateView.ready).length}',
                      style: AonwTextStyles.bodySmall,
                    ),
              children: [
                for (final unit in group.value)
                  EmpireUnitRow(
                    summary: unit,
                    player: player,
                    movementUnitsPerPoint: view.movementUnitsPerPoint,
                    onUnit: onUnit,
                  ),
              ],
            ),
          ),
        const SizedBox(height: AonwSpacing.md),
        Text(l10n.commonCities, style: AonwTextStyles.cardTitle),
        const SizedBox(height: AonwSpacing.sm),
        if (cities.isEmpty) Text(l10n.empireCitiesEmptyBody),
        for (final city in cities)
          KeyedSubtree(
            key: PageStorageKey(('empire-city-section', city.cityId)),
            child: EmpireCityRow(
              key: ValueKey(city.cityId),
              summary: city,
              player: player,
              onCity: onCity,
            ),
          ),
      ],
    );
  }
}

final class EmpireCityComparison extends StatelessWidget {
  static const _limit = 6;

  const EmpireCityComparison({
    required this.cities,
    required this.player,
    required this.onCity,
    super.key,
  });
  final List<EmpireCitySummaryView> cities;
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
    final leaders = cities.take(_limit);
    for (final city in leaders) {
      for (final (label, value) in _metrics(context, city)) {
        final maximum = maxima[label] ?? 0;
        if (value.abs() > maximum) maxima[label] = value.abs();
      }
    }
    return EmpireChart(
      title: cities.length > _limit
          ? '${l10n.empireStatsCityComparisonTitle} · $_limit / ${cities.length}'
          : l10n.empireStatsCityComparisonTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cities.isEmpty) Text(l10n.empireStatsEmptyCities),
          for (final city in leaders) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: ValueKey(('empire-compare', city.cityId)),
                onPressed: () => onCity(city.cityId),
                icon: const Icon(Icons.my_location, size: 16),
                label: Text(player.controlledCityById(city.cityId)!.name),
              ),
            ),
            EmpireBars(rows: _metrics(context, city), maxima: maxima),
          ],
        ],
      ),
    );
  }
}
