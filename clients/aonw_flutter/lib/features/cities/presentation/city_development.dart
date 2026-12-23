import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../production/presentation/production_copy.dart';
import '../../production/presentation/production_target_artwork.dart';
import '../../production/read_model/production_view.dart';
import '../read_model/city_economy_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';
import 'city_output_chart.dart';

/// Current settlement forecasts belong to the selected city and snapshot.
final class CityDevelopment extends StatefulWidget {
  const CityDevelopment({
    required this.economy,
    required this.options,
    super.key,
  });

  final CityEconomyView economy;
  final ProductionOptionsView? options;

  @override
  State<CityDevelopment> createState() => _CityDevelopmentState();
}

final class _CityDevelopmentState extends State<CityDevelopment> {
  bool _expanded = false;

  ProductionOptionView? get _current {
    final options = widget.options;
    final economy = widget.economy;
    if (options == null || options.cityId != economy.cityId) return null;
    final stamp = economy.stamp;
    final quote = options.stamp;
    if (quote.revision != stamp.revision ||
        quote.stateDigest != stamp.stateDigest ||
        quote.mapHash != stamp.mapHash ||
        quote.rulesetHash != stamp.rulesetHash) {
      return null;
    }
    return options.currentOption;
  }

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final growth = widget.economy.growth;
    final color = growth.growthHalted || growth.estimatedTurns == null
        ? AonwColorTokens.warning
        : AonwColorTokens.success;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _ProgressRow(
            leading: AonwToolbarIcon(
              AonwToolbarIconData.growth,
              color: color,
              size: 22,
            ),
            label: copy.growthStatus(growth),
            caption:
                '${CityCopy.of(context).text(CityText.food)} '
                '${copy.number(growth.storedFood)} / ${copy.number(growth.growthCost)}',
            color: color,
            current: growth.storedFood,
            goal: growth.growthCost,
          ),
          if (_current case final current?) _production(context, current),
          _toggle(context, copy),
          if (_expanded) _charts(context, copy),
        ],
      ),
    );
  }

  Widget _production(BuildContext context, ProductionOptionView order) {
    final copy = ProductionCopy.of(context);
    final target = order.target;
    final forecast = order.forecast;
    final project = target is ProjectProductionTargetView;
    final output = forecast.projectOutput;
    return _ProgressRow(
      leading: ProductionTargetArtwork(target: target, size: 32),
      label: '${copy.target(target)} · ${copy.estimate(forecast)}',
      caption: switch (target) {
        ProjectProductionTargetView() =>
          output == null
              ? copy.text(ProductionText.noEstimate)
              : copy.output(target, output),
        _ => copy.progress(forecast.investedProduction, order.cost),
      },
      current: forecast.investedProduction,
      goal: project ? 0 : order.cost,
      color: AonwColorTokens.brand,
    );
  }

  Widget _toggle(BuildContext context, CityEconomyCopy copy) {
    return Semantics(
      expanded: _expanded,
      button: true,
      child: Material(
        color: AonwColorTokens.chipSurface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AonwColorTokens.brand.withAlpha(100)),
          borderRadius: BorderRadius.circular(7),
        ),
        child: InkWell(
          key: const ValueKey('toggle-city-yield-charts'),
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(7),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AonwSizes.minimumInteractive,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              spacing: 8,
              children: [
                Expanded(child: _totals(context, copy)),
                AonwToolbarIcon(
                  _expanded
                      ? AonwToolbarIconData.chevronUp
                      : AonwToolbarIconData.chevronDown,
                  size: 16,
                  color: AonwColorTokens.brandLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _totals(BuildContext context, CityEconomyCopy copy) {
    final economy = widget.economy;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 10,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          copy.text(CityEconomyText.sources),
          style: AonwTextStyles.brandSubtitle,
        ),
        Wrap(
          spacing: 12,
          children: [
            _total(
              CityCopy.of(context).text(CityText.production),
              copy.number(economy.netYield.production),
              AonwToolbarIconData.production,
              AonwColorTokens.brand,
            ),
            _total(
              copy.text(CityEconomyText.science),
              copy.number(economy.science.total),
              AonwToolbarIconData.science,
              AonwColorTokens.scienceAccent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _total(
    String title,
    String value,
    AonwToolbarIconData icon,
    Color color,
  ) => Tooltip(
    message: title,
    excludeFromSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        AonwToolbarIcon(icon, color: color, size: 16),
        Flexible(
          child: Text(
            value,
            semanticsLabel: '$title $value',
            style: AonwTextStyles.bodyStrong,
          ),
        ),
      ],
    ),
  );

  Widget _charts(BuildContext context, CityEconomyCopy copy) {
    final economy = widget.economy;
    final production = CityOutputChart(
      title: CityCopy.of(context).text(CityText.production),
      total: economy.netYield.production,
      contributions: [
        for (final source in economy.sources)
          (copy.source(source.kind), source.value.production),
      ],
    );
    final science = CityOutputChart(
      title: copy.text(CityEconomyText.science),
      total: economy.science.total,
      contributions: copy.scienceSources(economy.science),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < MediaQuery.textScalerOf(context).scale(600)) {
          return Column(spacing: 8, children: [production, science]);
        }
        return Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: production),
            Expanded(child: science),
          ],
        );
      },
    );
  }
}

final class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.leading,
    required this.label,
    required this.caption,
    required this.current,
    required this.goal,
    required this.color,
  });

  final Widget leading;
  final String label;
  final String caption;
  final int current;
  final int goal;
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: 8,
      children: [
        SizedBox.square(dimension: 32, child: Center(child: leading)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 3,
                children: [
                  Text(label, style: AonwTextStyles.bodyStrong),
                  Text(
                    caption,
                    style: AonwTextStyles.bodySmall.copyWith(color: color),
                  ),
                ],
              ),
              if (goal > 0)
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: (current / goal).clamp(0, 1),
                    color: color,
                    backgroundColor: AonwColorTokens.chipSurfaceDim,
                    borderRadius: BorderRadius.circular(3),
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
