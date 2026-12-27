import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import 'empire_statistics.dart';

final class EmpireGoldBalance extends StatelessWidget {
  const EmpireGoldBalance({required this.player, super.key});

  final PlayerMapView player;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final economy = player.economy;
    final forecast = economy.forecast;
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final warning = forecast.treasuryWarning;
    final shortages = economy.strategicResourceShortages;
    return EmpireChart(
      title: l10n.empireGoldBalance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AonwSpacing.md,
        children: [
          _balance(l10n, number, forecast),
          if (warning != TreasuryWarningView.none)
            _warning(l10n.resourceText(warning.name)),
          const Divider(height: 1, color: AonwMapStyle.line),
          _indicators(l10n, number),
          if (shortages.isNotEmpty)
            _warning(
              [
                l10n.resourceText('shortage'),
                shortages
                    .map((resource) => l10n.presentationName(resource.name))
                    .join(', '),
              ].join(' · '),
            ),
        ],
      ),
    );
  }

  Widget _balance(
    AonwLocalizations l10n,
    NumberFormat number,
    PlayerEconomyForecastView forecast,
  ) {
    final income = forecast.grossIncome;
    final expense = forecast.upkeep.total;
    final limit = math.max(1, math.max(income, expense));
    final net = forecast.netPerTurn;
    final totals = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.sm,
      children: [
        Expanded(
          child: _total(
            'treasury',
            l10n.resourceText('treasury'),
            number.format(forecast.treasury),
            AonwColorTokens.brandLight,
          ),
        ),
        Expanded(
          child: _total(
            'net',
            l10n.empireGoldNet,
            _signed(number, net),
            net < 0
                ? AonwColorTokens.warning
                : net > 0
                ? AonwColorTokens.successLight
                : AonwColorTokens.textPrimary,
          ),
        ),
      ],
    );
    final flows = Column(
      spacing: AonwSpacing.sm,
      children: [
        _flow(
          'income',
          l10n.resourceText('income'),
          _signed(number, income),
          income / limit,
          AonwColorTokens.successLight,
        ),
        _flow(
          'upkeep',
          l10n.resourceText('upkeep'),
          _signed(number, -expense),
          expense / limit,
          AonwColorTokens.warning,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final scale = MediaQuery.textScalerOf(context).scale(12);
        if (bounds.maxWidth < scale * 48) {
          return Column(spacing: AonwSpacing.md, children: [totals, flows]);
        }
        return Row(
          spacing: AonwSpacing.lg,
          children: [
            Expanded(flex: 4, child: totals),
            Expanded(flex: 5, child: flows),
          ],
        );
      },
    );
  }

  String _signed(NumberFormat number, int value) =>
      value > 0 ? '+${number.format(value)}' : number.format(value);

  Widget _total(String id, String label, String value, Color color) =>
      MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.xs,
          children: [
            Text(label, style: AonwTextStyles.bodySmall),
            Text(
              value,
              key: ValueKey('empire-gold-$id'),
              style: AonwTextStyles.bodyStrong.copyWith(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );

  Widget _flow(
    String id,
    String label,
    String value,
    double ratio,
    Color color,
  ) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AonwSpacing.xs,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: AonwSpacing.sm,
          children: [
            Flexible(child: Text(label, style: AonwTextStyles.bodyStrong)),
            Flexible(
              child: Text(
                value,
                key: ValueKey('empire-gold-$id'),
                textAlign: TextAlign.end,
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: ColoredBox(
            color: AonwColorTokens.background,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: ratio,
                child: Container(height: 5, color: color),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _indicators(AonwLocalizations l10n, NumberFormat number) {
    final inventory = player.economy.strategicResourceInventory;
    final stability = player.economy.forecast.stability;
    final bandColor = switch (stability.band) {
      PlayerStabilityBandView.content => AonwColorTokens.successLight,
      PlayerStabilityBandView.stable => AonwColorTokens.brandLight,
      PlayerStabilityBandView.strained ||
      PlayerStabilityBandView.unrest => AonwColorTokens.warning,
    };
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AonwSpacing.md,
      runSpacing: AonwSpacing.sm,
      children: [
        _indicator(
          AonwToolbarIconData.science,
          l10n.resourceText('scienceRate'),
          _signed(number, player.research.sciencePerTurn),
          AonwColorTokens.scienceAccent,
        ),
        _indicator(
          AonwToolbarIconData.defense,
          l10n.resourceText('stability'),
          '${_signed(number, stability.effectiveNet)} · ${l10n.resourceText(stability.band.name)}',
          bandColor,
        ),
        if (inventory.balances.isNotEmpty)
          _indicator(
            AonwToolbarIconData.resources,
            l10n.resourceText('resources'),
            '${inventory.availableTypeCount}/${inventory.balances.length}',
            AonwColorTokens.resourcesAccent,
          ),
      ],
    );
  }

  Widget _indicator(
    AonwToolbarIconData icon,
    String label,
    String value,
    Color color,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AonwSpacing.xs,
    children: [
      AonwToolbarIcon(icon, size: 16, color: color),
      Flexible(
        child: Text.rich(
          TextSpan(
            style: AonwTextStyles.bodySmall,
            children: [
              TextSpan(text: '$label '),
              TextSpan(
                text: value,
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _warning(String message) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AonwSpacing.sm,
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.warning,
          size: 16,
          color: AonwColorTokens.warning,
        ),
        Expanded(
          child: Text(
            message,
            style: AonwTextStyles.bodyStrong.copyWith(
              color: AonwColorTokens.warning,
            ),
          ),
        ),
      ],
    ),
  );
}
