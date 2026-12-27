import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/presentation/stability_contributions.dart';
import '../../map/read_model/player_map_view.dart';
import 'empire_comparison_bar.dart';
import 'empire_stability_advice.dart';
import 'empire_stability_links.dart';
import 'empire_statistics.dart';

typedef _Factor = ({String labelKey, int amount});

final class EmpireStability extends StatelessWidget {
  const EmpireStability({
    required this.player,
    required this.onIdleCities,
    this.actions,
    super.key,
  });

  final PlayerMapView player;
  final VoidCallback? onIdleCities;
  final EmpireStabilityActions? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final stability = player.economy.forecast.stability;
    final costs = _ranked(stability.stabilityCosts);
    final sources = _ranked(stability.stabilitySources);
    final limit = [
      ...costs,
      ...sources,
    ].fold<int>(1, (max, row) => math.max(max, row.amount.abs()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.md,
      children: [
        _Forecast(
          value: stability,
          applied: player.economy.stabilityNet,
          number: number,
        ),
        _columns(
          _breakdown(l10n, number, 'costs', costs, limit),
          _breakdown(l10n, number, 'sources', sources, limit),
        ),
        EmpireStabilityAdvice(
          key: const ValueKey('empire-stability-advice'),
          player: player,
          pressure: _pressure(costs, stability.relativeStandingAdjustment),
          onIdleCities: onIdleCities,
        ),
        if (actions case final links?)
          EmpireStabilityLinks(player: player, actions: links),
      ],
    );
  }

  // War weariness gets separate advice because it can persist after a truce.
  String? _pressure(List<_Factor> costs, int adjustment) {
    final largest = costs
        .where((row) => row.labelKey != 'warWeariness' && row.amount < 0)
        .firstOrNull;
    if (adjustment < (largest?.amount ?? 0)) return 'relativeStanding';
    return largest?.labelKey;
  }

  // Keep the HUD order for equal contributions.
  List<_Factor> _ranked(List<_Factor> factors) {
    final rows = factors.indexed.toList()
      ..sort((a, b) {
        final order = b.$2.amount.abs().compareTo(a.$2.amount.abs());
        return order == 0 ? a.$1.compareTo(b.$1) : order;
      });
    return [for (final row in rows) row.$2];
  }

  Widget _breakdown(
    AonwLocalizations l10n,
    NumberFormat number,
    String title,
    List<_Factor> rows,
    int limit,
  ) => EmpireChart(
    title: l10n.resourceText(title),
    child: Column(
      spacing: AonwSpacing.sm,
      children: [
        for (final row in rows)
          EmpireComparisonBar(
            label: l10n.resourceText(row.labelKey),
            value: empireSigned(number, row.amount),
            valueKey: ValueKey(('empire-stability-factor', row.labelKey)),
            ratio: row.amount.abs() / limit,
            color: _amountColor(row.amount),
          ),
      ],
    ),
  );
}

Color _amountColor(int amount) => switch (amount) {
  > 0 => AonwColorTokens.successLight,
  < 0 => AonwColorTokens.warning,
  _ => AonwColorTokens.textSecondary,
};

Widget _columns(Widget first, Widget second) => LayoutBuilder(
  builder: (context, bounds) {
    final stack = bounds.maxWidth < MediaQuery.textScalerOf(context).scale(540);
    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.md,
        children: [first, second],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.md,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  },
);

final class _Forecast extends StatelessWidget {
  const _Forecast({
    required this.value,
    required this.applied,
    required this.number,
  });

  final PlayerStabilityBreakdownView value;
  final int applied;
  final NumberFormat number;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return EmpireChart(
      title: l10n.empireStabilityForecast,
      child: _columns(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.sm,
          children: [
            _status(l10n),
            Text(
              l10n.empireStabilityEffect(value.band.name),
              style: AonwTextStyles.body,
            ),
            // City yields may still use the score from the last settlement.
            if (applied != value.effectiveNet)
              Text(
                '${l10n.empireStabilityApplied} · ${empireSigned(number, applied)}',
                key: const ValueKey('empire-stability-applied'),
                style: AonwTextStyles.bodySmall,
              ),
          ],
        ),
        Column(
          spacing: AonwSpacing.sm,
          children: [
            _total(l10n, 'totalSources', value.sourceTotal),
            _total(l10n, 'totalCosts', -value.costTotal),
            if (value.relativeStandingAdjustment != 0)
              _total(
                l10n,
                'relativeStanding',
                value.relativeStandingAdjustment,
              ),
          ],
        ),
      ),
    );
  }

  Widget _status(AonwLocalizations l10n) {
    final color = switch (value.band) {
      PlayerStabilityBandView.content => AonwColorTokens.successLight,
      PlayerStabilityBandView.stable => AonwColorTokens.brandLight,
      PlayerStabilityBandView.strained => AonwColorTokens.warning,
      PlayerStabilityBandView.unrest => AonwMapStyle.dangerText,
    };
    return MergeSemantics(
      child: Wrap(
        spacing: AonwSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AonwToolbarIcon(AonwToolbarIconData.defense, color: color, size: 22),
          Text(
            empireSigned(number, value.effectiveNet),
            key: const ValueKey('empire-stability-net'),
            style: AonwTextStyles.bodyStrong.copyWith(
              fontSize: 24,
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            l10n.resourceText(value.band.name),
            style: AonwTextStyles.cardTitle.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _total(AonwLocalizations l10n, String label, int score) =>
      EmpireAmountRow(
        label: l10n.resourceText(label),
        value: empireSigned(number, score),
        valueKey: ValueKey(('empire-stability-total', label)),
        color: _amountColor(score),
      );
}
