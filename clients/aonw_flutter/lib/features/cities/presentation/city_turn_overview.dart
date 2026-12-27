import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../production/presentation/production_copy.dart';
import '../../production/read_model/production_view.dart';
import '../read_model/city_economy_view.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_growth_warning.dart';

/// The collapsed city card uses the same forecast as the production catalog.
/// A queue can be known before the current turn's forecast has arrived.
final class CityTurnOverview extends StatelessWidget {
  const CityTurnOverview({
    required this.queue,
    required this.current,
    required this.economy,
    super.key,
  });

  final CityProductionQueueView? queue;
  final ProductionOptionView? current;
  final CityEconomyView? economy;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final issue = economy?.growth.issue;
      // Reserve space for the order and any warning before a wrapped income row.
      final lines = issue == null ? 5 : 7;
      // Include the line height, especially when enlarged text wraps on
      // narrow phones. The production progress must precede extra income rows.
      final lineHeight = MediaQuery.textScalerOf(context).scale(14) * 1.25;
      final compact = queue != null && bounds.maxHeight < lineHeight * lines;
      final income = economy == null
          ? null
          : CityTurnIncome(economy: economy!, compact: compact);
      return SingleChildScrollView(
        key: const ValueKey('city-turn-overview'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: compact ? 0 : AonwSpacing.sm,
          children: [
            if (!compact) ?income,
            if (queue case final order?)
              _ProductionLine(
                queue: order,
                current: current,
                compact: compact,
                dense: compact && issue != null,
              ),
            if (issue != null) CityGrowthWarning(issue: issue, compact: true),
            if (compact) ?income,
          ],
        ),
      );
    },
  );
}

final class CityTurnIncome extends StatelessWidget {
  const CityTurnIncome({
    required this.economy,
    this.compact = false,
    super.key,
  });
  final bool compact;
  final CityEconomyView economy;

  @override
  Widget build(BuildContext context) {
    final copy = CityCopy.of(context);
    final numbers = CityEconomyCopy.of(context);
    final net = economy.netYield;
    return Semantics(
      label: compact ? copy.text(CityText.perTurn) : null,
      child: Wrap(
        key: const ValueKey('city-turn-income'),
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 4,
        children: [
          if (!compact)
            Text(copy.text(CityText.perTurn), style: AonwTextStyles.bodySmall),
          for (final (label, amount, icon, color) in [
            (
              copy.text(CityText.food),
              net.food,
              AonwToolbarIconData.growth,
              AonwColorTokens.successLight,
            ),
            (
              copy.text(CityText.production),
              net.production,
              AonwToolbarIconData.production,
              AonwColorTokens.brandLight,
            ),
            (
              copy.text(CityText.gold),
              net.gold,
              AonwToolbarIconData.commerce,
              AonwMapStyle.gold,
            ),
            (
              context.aonwL10n.empireText('science'),
              economy.science.total,
              AonwToolbarIconData.science,
              AonwColorTokens.scienceAccent,
            ),
          ])
            _amount(
              label,
              numbers.signed(amount),
              icon,
              amount < 0 ? AonwMapStyle.dangerText : color,
              negative: amount < 0,
            ),
        ],
      ),
    );
  }

  Widget _amount(
    String label,
    String value,
    AonwToolbarIconData icon,
    Color color, {
    required bool negative,
  }) => Tooltip(
    message: '$label · $value',
    excludeFromSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        AonwToolbarIcon(icon, color: color, size: 16),
        Flexible(
          child: Text(
            value,
            semanticsLabel: '$label $value',
            style:
                (compact
                        ? AonwTextStyles.bodySmall
                        : AonwTextStyles.commandLabel)
                    .copyWith(
                      color: negative
                          ? AonwMapStyle.dangerText
                          : AonwColorTokens.textBright,
                    ),
          ),
        ),
      ],
    ),
  );
}

final class _ProductionLine extends StatelessWidget {
  const _ProductionLine({
    required this.queue,
    required this.current,
    required this.compact,
    required this.dense,
  });
  final bool dense;
  final bool compact;
  final CityProductionQueueView queue;
  final ProductionOptionView? current;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionCopy.of(context);
    final name = queue.localizedName(context.aonwL10n);
    final option = current;
    final estimate = option == null
        ? null
        : copy.orderStatus(option, compact: compact);
    return Column(
      key: const ValueKey('city-current-production'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 2,
          children: [
            Text(
              name,
              style:
                  (dense
                          ? AonwTextStyles.bodyStrong
                          : AonwTextStyles.commandLabel)
                      .copyWith(color: AonwColorTokens.textBright),
            ),
            if (estimate != null)
              Text(
                estimate,
                semanticsLabel: compact && option != null
                    ? copy.orderStatus(option)
                    : null,
                style: AonwTextStyles.bodySmall.copyWith(
                  color: AonwMapStyle.gold,
                ),
              ),
          ],
        ),
        if (option != null &&
            option.cost > 0 &&
            option.target is! ProjectProductionTargetView)
          _progress(copy, option),
      ],
    );
  }

  Widget _progress(ProductionCopy copy, ProductionOptionView option) {
    final invested = option.forecast.investedProduction;
    final progress = copy.progress(invested, option.cost);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        spacing: 8,
        children: [
          Expanded(
            child: LinearProgressIndicator(
              key: const ValueKey('city-production-progress'),
              semanticsLabel: progress,
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
              color: AonwMapStyle.gold,
              backgroundColor: AonwColorTokens.brandDark.withAlpha(86),
              value: (invested / option.cost).clamp(0, 1),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
            child: ExcludeSemantics(
              child: Text(
                '$invested / ${option.cost}',
                style: AonwTextStyles.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension CityQueueLabel on CityProductionQueueView {
  String localizedName(AonwLocalizations l10n) => targetKind == 'unit'
      ? l10n.presentationName(target)
      : l10n.cityContentName(target);
}
