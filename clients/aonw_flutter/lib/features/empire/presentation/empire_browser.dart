import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_button.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_entity_groups.dart';
import 'empire_entity_rows.dart';
import 'empire_statistics.dart';

enum _Filter { readyUnits, idleCities }

enum _CitySort {
  population,
  production,
  science,
  gold;

  String label(AonwLocalizations l10n) => switch (this) {
    population => l10n.empireText('population'),
    production => l10n.empireStatsCitiesProducing,
    science => l10n.empireText('science'),
    gold => l10n.empireStatsMetricGold,
  };

  int _value(EmpireCitySummaryView city) => switch (this) {
    population => city.population,
    production => city.production,
    science => city.science,
    gold => city.gold,
  };

  // Preserve the overview's population, production and name order on ties.
  List<EmpireCitySummaryView> order(List<EmpireCitySummaryView> cities) {
    final rows = cities.indexed.toList()
      ..sort((a, b) {
        final result = _value(b.$2).compareTo(_value(a.$2));
        return result == 0 ? a.$1.compareTo(b.$1) : result;
      });
    return [for (final (_, city) in rows) city];
  }
}

/// Browsing and sorting never request a new projection or select a map object.
final class EmpireBrowser extends StatefulWidget {
  const EmpireBrowser({
    required this.view,
    required this.player,
    required this.padding,
    required this.onUnit,
    required this.onCity,
    super.key,
  });

  final EmpireOverviewView view;
  final PlayerMapView player;
  final EdgeInsets padding;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;

  @override
  State<EmpireBrowser> createState() => _EmpireBrowserState();
}

final class _EmpireBrowserState extends State<EmpireBrowser> {
  _Filter? _filter;
  var _sort = _CitySort.population;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final ready = view.units.where((u) => u.work == UnitWorkStateView.ready);
    final cities = _sort.order(view.cities);
    final idle = cities.where((city) => !city.producing);
    final shortcuts =
        view.units.length > 1 || cities.length > 1 || idle.isNotEmpty;
    return ListView(
      key: const ValueKey('empire-overview-scroll'),
      padding: widget.padding,
      children: [
        if (shortcuts) ...[
          _filters(context, ready.length, idle.length),
          const SizedBox(height: AonwSpacing.md),
        ],
        if (_filter == _Filter.readyUnits)
          for (final unit in ready)
            EmpireUnitRow(
              summary: unit,
              player: widget.player,
              movementUnitsPerPoint: view.movementUnitsPerPoint,
              onUnit: widget.onUnit,
              showSprite: true,
            )
        else if (_filter == _Filter.idleCities) ...[
          if (idle.length > 1) _sortControl(context),
          for (final city in idle)
            EmpireCityRow(
              summary: city,
              player: widget.player,
              onCity: widget.onCity,
              shortcut: true,
            ),
        ] else ...[
          EmpireStatistics(view: view),
          const SizedBox(height: AonwSpacing.lg),
          if (cities.length > 1) _sortControl(context),
          EmpireCityComparison(
            cities: cities,
            player: widget.player,
            onCity: widget.onCity,
          ),
          const SizedBox(height: AonwSpacing.lg),
          EmpireEntityGroups(
            view: view,
            cities: cities,
            player: widget.player,
            onUnit: widget.onUnit,
            onCity: widget.onCity,
          ),
        ],
      ],
    );
  }

  Widget _filters(BuildContext context, int ready, int idle) => Wrap(
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.sm,
    children: [
      if (widget.view.units.isNotEmpty)
        _shortcut(context, _Filter.readyUnits, ready, AonwToolbarIconData.move),
      if (widget.view.cities.isNotEmpty)
        _shortcut(
          context,
          _Filter.idleCities,
          idle,
          AonwToolbarIconData.production,
        ),
    ],
  );

  Widget _shortcut(
    BuildContext context,
    _Filter option,
    int count,
    AonwToolbarIconData icon,
  ) {
    final l10n = context.aonwL10n;
    final selected = _filter == option;
    final number = NumberFormat.decimalPattern(l10n.localeName).format(count);
    return Semantics(
      selected: selected,
      child: AonwButton(
        key: ValueKey(('empire-filter', option.name)),
        variant: selected
            ? AonwButtonVariant.primary
            : AonwButtonVariant.secondary,
        icon: AonwToolbarIcon(
          selected ? AonwToolbarIconData.close : icon,
          color: selected
              ? AonwColorTokens.background
              : count == 0
              ? AonwColorTokens.textMuted
              : AonwColorTokens.brand,
          size: 16,
        ),
        label: '${l10n.empireText(option.name)} · $number',
        onPressed: count == 0
            ? null
            : () => setState(() => _filter = selected ? null : option),
      ),
    );
  }

  Widget _sortControl(BuildContext context) {
    final l10n = context.aonwL10n;
    return Row(
      children: [
        Tooltip(
          message: l10n.cityProductionSortLabel,
          child: const Icon(Icons.sort, size: 20, color: AonwColorTokens.brand),
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<_CitySort>(
              key: const ValueKey('empire-city-sort'),
              value: _sort,
              isExpanded: true,
              itemHeight: null,
              menuMaxHeight: MediaQuery.sizeOf(context).height * .7,
              dropdownColor: AonwColorTokens.surface,
              borderRadius: BorderRadius.circular(AonwRadii.button),
              iconEnabledColor: AonwColorTokens.brand,
              style: AonwTextStyles.bodyStrong,
              items: [
                for (final sort in _CitySort.values)
                  DropdownMenuItem(value: sort, child: Text(sort.label(l10n))),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _sort = value);
              },
            ),
          ),
        ),
      ],
    );
  }
}
