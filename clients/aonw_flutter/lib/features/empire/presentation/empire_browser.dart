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

enum _Filter { cities, idleCities, noFood, readyUnits }

enum _CitySort {
  population,
  production,
  growth,
  science,
  gold;

  String label(AonwLocalizations l10n) => switch (this) {
    population => l10n.empireText('population'),
    production => l10n.empireStatsCitiesProducing,
    growth => l10n.empireCityGrowth,
    science => l10n.empireText('science'),
    gold => l10n.empireStatsMetricGold,
  };

  int _value(EmpireCitySummaryView city) => switch (this) {
    population => city.population,
    production => city.production,
    growth => city.food,
    science => city.science,
    gold => city.gold,
  };

  // Preserve the overview's population, production and name order on ties.
  List<EmpireCitySummaryView> order(
    List<EmpireCitySummaryView> cities, {
    required bool ascending,
  }) {
    final rows = cities.indexed.toList()
      ..sort((a, b) {
        final result = _value(b.$2).compareTo(_value(a.$2));
        if (result == 0) return a.$1.compareTo(b.$1);
        return ascending ? -result : result;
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
    this.onProduction,
    super.key,
  });

  final EmpireOverviewView view;
  final PlayerMapView player;
  final EdgeInsets padding;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;
  final ValueChanged<String>? onProduction;

  @override
  State<EmpireBrowser> createState() => _EmpireBrowserState();
}

final class _EmpireBrowserState extends State<EmpireBrowser> {
  _Filter? _filter;
  var _sort = _CitySort.population;

  var _ascending = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final ready = view.units.where((u) => u.work == UnitWorkStateView.ready);
    final cities = _sort.order(view.cities, ascending: _ascending);
    final idle = cities.where((city) => !city.producing);
    final noFood = cities.where((city) => city.food <= 0);
    final filtered = switch (_filter) {
      _Filter.idleCities => idle,
      _Filter.noFood => noFood,
      _ => cities,
    };
    return ListView(
      key: const ValueKey('empire-overview-scroll'),
      padding: widget.padding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (cities.isNotEmpty || ready.isNotEmpty) ...[
          _filters(context, ready.length, idle.length, noFood.length),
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
        else if (_filter != null)
          ..._cityList(context, filtered)
        else ...[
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

  List<Widget> _cityList(
    BuildContext context,
    Iterable<EmpireCitySummaryView> rows,
  ) {
    final query = _search.text.trim().toLowerCase();
    final matches = query.isEmpty
        ? rows
        : rows.where((row) {
            final city = widget.player.controlledCityById(row.cityId)!;
            return city.name.toLowerCase().contains(query);
          });
    return [
      if (rows.length > 1) _cityControls(context),
      const SizedBox(height: AonwSpacing.sm),
      if (matches.isEmpty)
        Semantics(
          liveRegion: true,
          child: Text(
            context.aonwL10n.empireNoMatchingCities,
            textAlign: TextAlign.center,
          ),
        ),
      for (final city in matches)
        EmpireCityRow(
          key: ValueKey(city.cityId),
          summary: city,
          player: widget.player,
          onCity: widget.onCity,
          onProduction: widget.onProduction,
          shortcut: true,
        ),
    ];
  }

  Widget _filters(BuildContext context, int ready, int idle, int noFood) {
    final buttons = [
      if (widget.view.cities.isNotEmpty)
        _shortcut(
          context,
          _Filter.cities,
          widget.view.cities.length,
          AonwToolbarIconData.cityFilled,
        ),
      if (idle > 0)
        _shortcut(
          context,
          _Filter.idleCities,
          idle,
          AonwToolbarIconData.production,
        ),
      if (noFood > 0)
        _shortcut(context, _Filter.noFood, noFood, AonwToolbarIconData.growth),
      if (ready > 0)
        _shortcut(context, _Filter.readyUnits, ready, AonwToolbarIconData.move),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final paired =
            buttons.length > 1 &&
            width < 550 &&
            width >= MediaQuery.textScalerOf(context).scale(300);
        return Wrap(
          spacing: AonwSpacing.sm,
          runSpacing: AonwSpacing.sm,
          children: [
            for (final button in buttons)
              SizedBox(
                width: paired ? (width - AonwSpacing.sm) / 2 : null,
                child: button,
              ),
          ],
        );
      },
    );
  }

  Widget _shortcut(
    BuildContext context,
    _Filter option,
    int count,
    AonwToolbarIconData icon,
  ) {
    final l10n = context.aonwL10n;
    final selected = _filter == option;
    final title = switch (option) {
      _Filter.cities => l10n.commonCities,
      _Filter.noFood => l10n.empireNoFoodDeposit,
      _ => l10n.empireText(option.name),
    };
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
          color: selected ? AonwColorTokens.background : AonwColorTokens.brand,
          size: 16,
        ),
        label: '$title\u00a0·\u00a0$number',
        onPressed: () => setState(() {
          _search.clear();
          _filter = selected ? null : option;
        }),
      ),
    );
  }

  Widget _cityControls(BuildContext context) {
    final search = TextField(
      key: const ValueKey('empire-city-search'),
      controller: _search,
      textInputAction: TextInputAction.search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: context.aonwL10n.empireSearchCities,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                key: const ValueKey('empire-clear-search'),
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                onPressed: () => setState(_search.clear),
                icon: const Icon(Icons.close),
              ),
      ),
    );
    final sort = _sortControl(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            MediaQuery.textScalerOf(context).scale(540)) {
          return Column(spacing: AonwSpacing.sm, children: [search, sort]);
        }
        return Row(
          spacing: AonwSpacing.md,
          children: [
            Expanded(child: search),
            Expanded(child: sort),
          ],
        );
      },
    );
  }

  Widget _sortControl(BuildContext context) {
    final l10n = context.aonwL10n;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('empire-sort-direction'),
          tooltip: _ascending
              ? l10n.empireSortDescending
              : l10n.empireSortAscending,
          onPressed: () => setState(() => _ascending = !_ascending),
          icon: Icon(
            _ascending ? Icons.arrow_upward : Icons.arrow_downward,
            size: 20,
            color: AonwColorTokens.brand,
          ),
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: Semantics(
            label: l10n.cityProductionSortLabel,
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
                    DropdownMenuItem(
                      value: sort,
                      child: Text(sort.label(l10n)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sort = value);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
