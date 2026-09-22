import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';
import '../../../l10n/l10n.dart';
import '../read_model/empire_overview_view.dart';
import 'empire_metric_grid.dart';

final class EmpireStatistics extends StatelessWidget {
  const EmpireStatistics({required this.view, super.key});
  final EmpireOverviewView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final totals = view.statistics;
    final number = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.empireStatsTitle, style: AonwTextStyles.cardTitle),
        Text(l10n.empireStatsSubtitle, style: AonwTextStyles.body),
        const SizedBox(height: AonwSpacing.md),
        EmpireMetricGrid(
          title: l10n.unitsSection,
          icon: Icons.shield,
          metrics: [
            (l10n.unitsSection, Icons.shield, number.format(totals.units)),
            (
              l10n.empireText('ready'),
              Icons.north_east,
              number.format(totals.readyUnits),
            ),
            (
              l10n.empireStatsOrders,
              Icons.check_circle_outline,
              number.format(totals.orderedUnits),
            ),
          ],
        ),
        const SizedBox(height: AonwSpacing.sm),
        _charts(context),
        const SizedBox(height: AonwSpacing.md),
        _cityMetrics(context, number),
      ],
    );
  }

  Widget _cityMetrics(BuildContext context, NumberFormat number) {
    final l10n = context.aonwL10n;
    final totals = view.statistics;
    return EmpireMetricGrid(
      title: l10n.commonCities,
      icon: Icons.home,
      metrics: [
        (l10n.commonCities, Icons.home, number.format(totals.cities)),
        (
          l10n.empireText('population'),
          Icons.people_outline,
          number.format(totals.population),
        ),
        (
          l10n.empireStatsAveragePopulation,
          Icons.functions,
          number.format(
            totals.cities == 0 ? 0 : totals.population / totals.cities,
          ),
        ),
        (
          l10n.empireStatsTotalBuildings,
          Icons.location_city,
          number.format(totals.buildings),
        ),
        (
          l10n.empireStatsStoredArtifacts,
          Icons.token_outlined,
          number.format(totals.storedArtifacts),
        ),
        (
          l10n.empireStatsTerritory,
          Icons.hexagon_outlined,
          number.format(totals.territoryHexes),
        ),
        (
          l10n.empireStatsCitiesProducing,
          Icons.construction,
          '${number.format(totals.producingCities)}/${number.format(totals.cities)}',
        ),
      ],
    );
  }

  Widget _charts(BuildContext context) {
    final l10n = context.aonwL10n;
    final totals = view.statistics;
    final readiness = EmpireChart(
      title: l10n.empireStatsReadinessTitle,
      empty: l10n.empireStatsEmptyUnits,
      maximum: totals.units,
      rows: [
        (l10n.empireText('ready'), totals.readyUnits),
        (l10n.empireStatsOrders, totals.orderedUnits),
        (l10n.empireStatsNoMovement, totals.waitingUnits),
      ],
    );
    final composition = EmpireChart(
      title: l10n.empireStatsUnitCompositionTitle,
      empty: l10n.empireStatsEmptyUnits,
      rows: _composition(context),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 600
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 260, child: readiness),
                const SizedBox(width: 12),
                Expanded(child: composition),
              ],
            )
          : Column(
              children: [readiness, const SizedBox(height: 10), composition],
            ),
    );
  }

  List<(String, int)> _composition(BuildContext context) {
    final groups = <String, int>{};
    for (final unit in view.units) {
      final label = context.aonwL10n.presentationName(unit.kind.name);
      groups.update(label, (count) => count + 1, ifAbsent: () => 1);
    }
    final rows = groups.entries.toList()
      ..sort((a, b) {
        final count = b.value.compareTo(a.value);
        return count == 0 ? a.key.compareTo(b.key) : count;
      });
    return [
      for (final row in rows.take(5)) (row.key, row.value),
      if (rows.length > 5)
        (
          context.aonwL10n.empireStatsOther,
          rows.skip(5).fold(0, (count, row) => count + row.value),
        ),
    ];
  }
}

final class EmpireChart extends StatelessWidget {
  const EmpireChart({
    required this.title,
    required this.empty,
    required this.rows,
    this.maximum,
    this.maxima = const {},
    super.key,
  });
  final String title;
  final String empty;
  final List<(String, int)> rows;
  final int? maximum;
  final Map<String, int> maxima;

  @override
  Widget build(BuildContext context) {
    final limit =
        maximum ??
        rows.fold<int>(
          0,
          (max, row) => row.$2.abs() > max ? row.$2.abs() : max,
        );
    final number = NumberFormat.decimalPattern(context.aonwL10n.localeName);
    return AonwHudSurface(
      elevation: AonwHudElevation.flat,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AonwTextStyles.bodyStrong),
          const SizedBox(height: 8),
          if (rows.isEmpty || (maximum != null && limit == 0))
            Text(empty)
          else
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$label · ${number.format(value)}',
                      style: AonwTextStyles.body,
                    ),
                    const SizedBox(height: 3),
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: _fraction(value, maxima[label] ?? limit),
                        color: value < 0
                            ? AonwColorTokens.danger
                            : AonwColorTokens.brand,
                        backgroundColor: AonwColorTokens.chipSurface,
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

double _fraction(int value, int maximum) =>
    maximum == 0 ? 0 : (value.abs() / maximum).clamp(0, 1);
