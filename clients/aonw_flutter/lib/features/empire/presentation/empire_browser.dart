import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_dialog_tab.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/map_supply.dart' show visibleSupplyReturnStop;
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_commitment_list.dart';
import 'empire_commitments.dart';
import 'empire_comparison_bar.dart';
import 'empire_economy.dart';
import 'empire_entity_groups.dart';
import 'empire_entity_rows.dart';
import 'empire_exposure.dart';
import 'empire_stability.dart';
import 'empire_stability_links.dart';
import 'empire_statistics.dart';

part 'empire_browser_memory.dart';
part 'empire_priorities.dart';
part 'empire_priority_card.dart';
part 'empire_shortcuts.dart';
part 'empire_supply.dart';

enum _UnitFilter {
  all(null),
  ready(UnitWorkStateView.ready),
  ordered(UnitWorkStateView.ordered),
  waiting(UnitWorkStateView.waiting);

  const _UnitFilter(this.work);
  final UnitWorkStateView? work;

  String label(AonwLocalizations l10n) => switch (this) {
    all => l10n.empireAllUnits,
    ready => l10n.empireText('readyUnits'),
    ordered => l10n.empireStatsOrders,
    waiting => l10n.empireStatsNoMovement,
  };
}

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
    this.memory,
    this.onProduction,
    this.onRoad,
    this.onPlanRepairs,
    this.onResearch,
    this.onContact,
    this.stabilityActions,
    super.key,
  });

  final EmpireOverviewView view;
  final EmpireBrowserMemory? memory;
  final PlayerMapView player;
  final EdgeInsets padding;
  final ValueChanged<String> onUnit;
  final ValueChanged<String> onCity;
  final ValueChanged<String>? onProduction;
  final ValueChanged<MapHexCoordinate>? onRoad;
  final VoidCallback? onPlanRepairs;
  final VoidCallback? onResearch;
  final ValueChanged<String>? onContact;
  final EmpireStabilityActions? stabilityActions;

  @override
  State<EmpireBrowser> createState() => _EmpireBrowserState();
}

final class _EmpireBrowserState extends State<EmpireBrowser> {
  late final EmpireBrowserMemory _memory;
  late final TextEditingController _search;
  late final ScrollController _scroll;
  late EmpireCommitments _commitments;
  late List<_SupplyIssue> _supply;

  @override
  void initState() {
    super.initState();
    _memory = widget.memory ?? EmpireBrowserMemory();
    _commitments = EmpireCommitments.forPlayer(widget.player, widget.view);
    _supply = _supplyIssues(widget.view, widget.player);
    _memory._revalidate(widget.view, widget.player, _commitments, _supply);
    _search = TextEditingController(text: _memory._query)
      ..addListener(() => _memory._query = _search.text);
    _scroll =
        ScrollController(
          initialScrollOffset: _memory._offset,
          keepScrollOffset: false,
        )..addListener(
          () => _memory._offset = _scroll.offset > 0 ? _scroll.offset : 0,
        );
  }

  @override
  void didUpdateWidget(EmpireBrowser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.player != oldWidget.player || widget.view != oldWidget.view) {
      _commitments = EmpireCommitments.forPlayer(widget.player, widget.view);
      _supply = _supplyIssues(widget.view, widget.player);
      if (_memory._checkReports(_commitments, _supply)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
        });
      }
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    return PageStorage(
      bucket: _memory._storage,
      child: ListView(
        key: const ValueKey('empire-overview-scroll'),
        controller: _scroll,
        padding: widget.padding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          _EmpireShortcuts(
            view: view,
            stability: widget.player.economy.forecast.stability.effectiveNet,
            commitments: _commitments.count,
            active: _memory._filter,
            onSelect: _select,
          ),
          const SizedBox(height: AonwSpacing.md),
          if (_memory._filter == _Filter.stability)
            EmpireStability(
              player: widget.player,
              actions: widget.stabilityActions,
              onIdleCities: view.cities.any((city) => !city.producing)
                  ? () => _select(_Filter.idleCities)
                  : null,
            )
          else if (_memory._filter == _Filter.economy)
            ...empireEconomyItems(
              context,
              player: widget.player,
              cities: view.cities,
              onCity: widget.onCity,
              onProduction: widget.onProduction,
              onRoad: widget.onRoad,
              onPlanRepairs: widget.onPlanRepairs,
              onUnit: widget.onUnit,
            )
          else if (_memory._filter == _Filter.units)
            ..._unitList(context)
          else if (_memory._filter == _Filter.commitments)
            ...empireCommitmentItems(
              context,
              report: _commitments,
              player: widget.player,
              movementUnitsPerPoint: view.movementUnitsPerPoint,
              onUnit: widget.onUnit,
              onContact: widget.onContact,
            )
          else if (_memory._filter == _Filter.supply)
            ..._supplyRows(context)
          else if (_memory._filter == _Filter.exposure)
            ..._exposedTargets(context)
          else
            ..._overviewOrCities(context),
        ],
      ),
    );
  }

  List<Widget> _overviewOrCities(BuildContext context) {
    final cities = _memory._sort.order(
      widget.view.cities,
      ascending: _memory._ascending,
    );
    if (_memory._filter != null) {
      return _cityList(context, _memory._cityRows(cities));
    }
    return [
      _Priorities(
        withdrawals: _commitments.withdrawals,
        supply: _supply,
        view: widget.view,
        player: widget.player,
        onResearch: widget.onResearch,
        expanded: _memory._allPriorities,
        onExpand: () =>
            setState(() => _memory._allPriorities = !_memory._allPriorities),
        onSelect: _select,
      ),
      const SizedBox(height: AonwSpacing.lg),
      EmpireStatistics(view: widget.view),
      const SizedBox(height: AonwSpacing.lg),
      if (cities.length > 1) _sortControl(context),
      EmpireCityComparison(
        cities: cities,
        player: widget.player,
        onCity: widget.onCity,
      ),
      const SizedBox(height: AonwSpacing.lg),
      EmpireEntityGroups(
        view: widget.view,
        cities: cities,
        player: widget.player,
        onUnit: widget.onUnit,
        onCity: widget.onCity,
      ),
    ];
  }

  List<Widget> _unitList(BuildContext context) {
    final l10n = context.aonwL10n;
    final query = _search.text.trim().toLowerCase();
    final matches = widget.view.units.where((summary) {
      if (_memory._unitFilter.work != null &&
          summary.work != _memory._unitFilter.work) {
        return false;
      }
      if (query.isEmpty) return true;
      final unit = widget.player.controlledUnitById(summary.unitId)!;
      final name = EmpireUnitRow.displayName(l10n, unit);
      return name.toLowerCase().contains(query) ||
          l10n.presentationName(unit.kind.name).toLowerCase().contains(query);
    });
    return [
      if (widget.view.units.length > 1)
        _controls(context, _unitStatus(context), units: true),
      const SizedBox(height: AonwSpacing.sm),
      if (matches.isEmpty) _empty(l10n.empireNoMatchingUnits),
      for (final unit in matches)
        EmpireUnitRow(
          key: ValueKey(unit.unitId),
          summary: unit,
          player: widget.player,
          movementUnitsPerPoint: widget.view.movementUnitsPerPoint,
          onUnit: widget.onUnit,
          showSprite: true,
        ),
    ];
  }

  Widget _empty(String message) => Semantics(
    liveRegion: true,
    child: Text(message, textAlign: TextAlign.center),
  );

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
      if (rows.length > 1) _controls(context, _sortControl(context)),
      const SizedBox(height: AonwSpacing.sm),
      if (matches.isEmpty) _empty(context.aonwL10n.empireNoMatchingCities),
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

  void _select(_Filter option) {
    // Advice at the foot of the stability report can open another list.
    _scroll.jumpTo(0);
    setState(() {
      _search.clear();
      _memory._select(option);
    });
  }

  Widget _controls(BuildContext context, Widget choice, {bool units = false}) {
    final l10n = context.aonwL10n;
    final search = TextField(
      key: ValueKey(units ? 'empire-unit-search' : 'empire-city-search'),
      controller: _search,
      textInputAction: TextInputAction.search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: units ? l10n.empireSearchUnits : l10n.empireSearchCities,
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
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <
            MediaQuery.textScalerOf(context).scale(540)) {
          return Column(spacing: AonwSpacing.sm, children: [search, choice]);
        }
        return Row(
          spacing: AonwSpacing.md,
          children: [
            Expanded(child: search),
            Expanded(child: choice),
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
          tooltip: _memory._ascending
              ? l10n.empireSortDescending
              : l10n.empireSortAscending,
          onPressed: () =>
              setState(() => _memory._ascending = !_memory._ascending),
          icon: Icon(
            _memory._ascending ? Icons.arrow_upward : Icons.arrow_downward,
            size: 20,
            color: AonwColorTokens.brand,
          ),
        ),
        const SizedBox(width: AonwSpacing.sm),
        Expanded(
          child: _dropdown(
            context,
            key: 'empire-city-sort',
            label: l10n.cityProductionSortLabel,
            value: _memory._sort,
            items: [
              for (final sort in _CitySort.values)
                DropdownMenuItem(value: sort, child: Text(sort.label(l10n))),
            ],
            onChanged: (value) => setState(() => _memory._sort = value),
          ),
        ),
      ],
    );
  }

  Widget _unitStatus(BuildContext context) {
    final l10n = context.aonwL10n;
    final stats = widget.view.statistics;
    final counts = <_UnitFilter, int>{
      _UnitFilter.all: stats.units,
      _UnitFilter.ready: stats.readyUnits,
      _UnitFilter.ordered: stats.orderedUnits,
      _UnitFilter.waiting: stats.waitingUnits,
    };
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    return Row(
      spacing: AonwSpacing.sm,
      children: [
        const Icon(Icons.filter_list, color: AonwColorTokens.brand, size: 20),
        Expanded(
          child: _dropdown(
            context,
            key: 'empire-unit-status',
            label: l10n.empireUnitStatus,
            value: _memory._unitFilter,
            items: [
              for (final MapEntry(key: filter, value: count) in counts.entries)
                DropdownMenuItem(
                  key: ValueKey(('empire-status', filter.name)),
                  value: filter,
                  enabled: count > 0,
                  child: Text(
                    '${filter.label(l10n)}\u00a0·\u00a0${numbers.format(count)}',
                    style: count == 0
                        ? const TextStyle(color: AonwColorTokens.textMuted)
                        : null,
                  ),
                ),
            ],
            onChanged: (value) => setState(() => _memory._unitFilter = value),
          ),
        ),
      ],
    );
  }
}

Widget _dropdown<T extends Enum>(
  BuildContext context, {
  required String key,
  required String label,
  required T value,
  required List<DropdownMenuItem<T>> items,
  required ValueChanged<T> onChanged,
}) => Semantics(
  label: label,
  child: DropdownButtonHideUnderline(
    child: DropdownButton<T>(
      key: ValueKey(key),
      value: value,
      isExpanded: true,
      itemHeight: null,
      menuMaxHeight: MediaQuery.sizeOf(context).height * .7,
      dropdownColor: AonwColorTokens.surface,
      borderRadius: BorderRadius.circular(AonwRadii.button),
      iconEnabledColor: AonwColorTokens.brand,
      style: AonwTextStyles.bodyStrong,
      items: items,
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    ),
  ),
);
