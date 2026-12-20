import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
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
        _heading(l10n),
        const SizedBox(height: 10),
        EmpireMetricGrid(
          title: l10n.unitsSection,
          icon: AonwToolbarIconData.army,
          metrics: [
            (
              l10n.unitsSection,
              AonwToolbarIconData.army,
              number.format(totals.units),
              AonwColorTokens.brand,
            ),
            (
              l10n.empireText('ready'),
              AonwToolbarIconData.move,
              number.format(totals.readyUnits),
              AonwColorTokens.success,
            ),
            (
              l10n.empireStatsOrders,
              AonwToolbarIconData.checkCircle,
              number.format(totals.orderedUnits),
              AonwColorTokens.info,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _charts(context),
        const SizedBox(height: 14),
        _cityMetrics(context, number),
      ],
    );
  }

  Widget _heading(AonwLocalizations l10n) => Row(
    children: [
      const AonwToolbarIcon(
        AonwToolbarIconData.stats,
        size: 16,
        color: AonwColorTokens.brand,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.empireStatsTitle.toUpperCase(),
              style: AonwTextStyles.sectionHeader.copyWith(
                color: AonwColorTokens.brandLight,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.empireStatsSubtitle,
              style: AonwTextStyles.bodySmall.copyWith(
                color: AonwColorTokens.textMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _cityMetrics(BuildContext context, NumberFormat number) {
    final l10n = context.aonwL10n;
    final totals = view.statistics;
    return EmpireMetricGrid(
      title: l10n.commonCities,
      icon: AonwToolbarIconData.cityFilled,
      accent: AonwColorTokens.resourcesAccent,
      metrics: [
        (
          l10n.commonCities,
          AonwToolbarIconData.cityFilled,
          number.format(totals.cities),
          AonwColorTokens.brandLight,
        ),
        (
          l10n.empireText('population'),
          AonwToolbarIconData.population,
          number.format(totals.population),
          AonwColorTokens.resourcesAccent,
        ),
        (
          l10n.empireStatsAveragePopulation,
          AonwToolbarIconData.growth,
          number.format(
            totals.cities == 0 ? 0 : totals.population / totals.cities,
          ),
          AonwColorTokens.resourcesAccent,
        ),
        (
          l10n.empireStatsTotalBuildings,
          AonwToolbarIconData.city,
          number.format(totals.buildings),
          AonwColorTokens.info,
        ),
        (
          l10n.empireStatsStoredArtifacts,
          AonwToolbarIconData.artifact,
          number.format(totals.storedArtifacts),
          AonwColorTokens.brand,
        ),
        (
          l10n.empireStatsTerritory,
          AonwToolbarIconData.workedHexes,
          number.format(totals.territoryHexes),
          AonwColorTokens.scienceAccent,
        ),
        (
          l10n.empireStatsCitiesProducing,
          AonwToolbarIconData.production,
          '${number.format(totals.producingCities)}/${number.format(totals.cities)}',
          AonwColorTokens.warning,
        ),
      ],
    );
  }

  Widget _charts(BuildContext context) {
    final l10n = context.aonwL10n;
    final totals = view.statistics;
    final readiness = EmpireChart(
      title: l10n.empireStatsReadinessTitle,
      child: totals.units == 0
          ? Text(l10n.empireStatsEmptyUnits)
          : _Readiness(stats: totals),
    );
    final composition = EmpireChart(
      title: l10n.empireStatsUnitCompositionTitle,
      child: view.units.isEmpty
          ? Text(l10n.empireStatsEmptyUnits)
          : EmpireBars(rows: _composition(context)),
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= 600 &&
              MediaQuery.textScalerOf(context).scale(10) <= 13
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
  const EmpireChart({required this.title, required this.child, super.key});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AonwColorTokens.surface.withAlpha(132),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: BorderSide(color: AonwColorTokens.brand.withAlpha(60)),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title.toUpperCase(), style: AonwTextStyles.sectionHeader),
          const SizedBox(height: 10),
          child,
        ],
      ),
    ),
  );
}

final class _Readiness extends StatelessWidget {
  const _Readiness({required this.stats});
  final EmpireStatisticsView stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final data = [
      (l10n.empireText('ready'), stats.readyUnits, AonwColorTokens.success),
      (l10n.empireStatsOrders, stats.orderedUnits, AonwColorTokens.info),
      (
        l10n.empireStatsNoMovement,
        stats.waitingUnits,
        AonwColorTokens.textMuted,
      ),
    ];
    final ring = _ring(data, number);
    final legend = Column(
      spacing: 6,
      children: [
        for (final (label, value, color) in data)
          Row(
            children: [
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 7),
              Expanded(child: Text(label, style: AonwTextStyles.chipLabel)),
              const SizedBox(width: 6),
              Text(number.format(value), style: AonwTextStyles.bodyStrong),
            ],
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth <
              104 + MediaQuery.textScalerOf(context).scale(110)
          ? Column(spacing: 10, children: [ring, legend])
          : Row(
              spacing: 12,
              children: [
                ring,
                Expanded(child: legend),
              ],
            ),
    );
  }

  Widget _ring(List<(String, int, Color)> data, NumberFormat number) =>
      SizedBox.square(
        dimension: 92,
        child: CustomPaint(
          painter: _ReadinessRing(data, stats.units),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  number.format(stats.units),
                  style: AonwTextStyles.brandTitle.copyWith(
                    color: AonwColorTokens.textBright,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

final class _ReadinessRing extends CustomPainter {
  const _ReadinessRing(this.data, this.total);
  final List<(String, int, Color)> data;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(7);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    var start = -math.pi / 2;
    for (final (_, count, color) in data) {
      if (count == 0) continue;
      final sweep = 2 * math.pi * count / total;
      canvas.drawArc(
        rect,
        start,
        math.max(.02, sweep - .04),
        false,
        paint..color = color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_ReadinessRing oldDelegate) =>
      oldDelegate.total != total || !listEquals(oldDelegate.data, data);
}

final class EmpireBars extends StatelessWidget {
  const EmpireBars({required this.rows, this.maxima, super.key});
  final List<(String, int)> rows;
  final Map<String, int>? maxima;

  static const _unitColors = [
    AonwColorTokens.brand,
    AonwColorTokens.info,
    AonwColorTokens.resourcesAccent,
    AonwColorTokens.scienceAccent,
    AonwColorTokens.warning,
    AonwColorTokens.textMuted,
  ];

  static const _cityColors = [
    AonwColorTokens.resourcesAccent,
    AonwColorTokens.warning,
    AonwColorTokens.success,
    AonwColorTokens.brandLight,
    AonwColorTokens.scienceAccent,
    AonwColorTokens.info,
  ];

  @override
  Widget build(BuildContext context) {
    final limit = rows.fold<int>(0, (max, row) => math.max(max, row.$2.abs()));
    final number = NumberFormat.decimalPattern(context.aonwL10n.localeName);
    final colors = maxima == null ? _unitColors : _cityColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final split =
            maxima != null &&
            constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(300);
        final width = split
            ? (constraints.maxWidth - 8) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 8,
          runSpacing: 7,
          children: [
            for (final (index, (label, value)) in rows.indexed)
              SizedBox(
                width: width,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: AonwTextStyles.chipLabel.copyWith(
                          color: AonwColorTokens.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      flex: 2,
                      child: ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: _fraction(value, maxima?[label] ?? limit),
                          color: value < 0
                              ? AonwColorTokens.danger
                              : colors[index % colors.length],
                          backgroundColor: AonwColorTokens.chipSurface,
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      number.format(value),
                      style: AonwTextStyles.bodyStrong,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

double _fraction(int value, int maximum) =>
    maximum == 0 ? 0 : (value.abs() / maximum).clamp(0, 1);
