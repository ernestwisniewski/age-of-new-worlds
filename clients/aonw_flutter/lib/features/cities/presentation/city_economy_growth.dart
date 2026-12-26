import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/city_economy_view.dart';
import 'city_economy_copy.dart';
import 'city_economy_widgets.dart';

final class CityEconomyGrowth extends StatelessWidget {
  const CityEconomyGrowth({required this.growth, super.key});

  final CityGrowthDetailsView growth;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final stalled = growth.growthHalted || growth.estimatedTurns == null;
    return CityEconomySection(
      title: copy.text(CityEconomyText.growth),
      children: [
        Text(
          copy.growthStatus(growth),
          style: AonwTextStyles.commandLabel.copyWith(
            color: stalled
                ? AonwColorTokens.warning
                : AonwColorTokens.successLight,
          ),
        ),
        if (growth.growthCost > 0) _progress(stalled),
        for (final entry in [
          (CityEconomyText.storedFood, growth.storedFood),
          (CityEconomyText.growthCost, growth.growthCost),
        ])
          CityEconomyMetric(
            label: copy.text(entry.$1),
            value: copy.number(entry.$2),
          ),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.foodDeposit),
          value: copy.number(growth.foodDeposit),
          emphasized: true,
        ),
        const Divider(),
        for (final entry in [
          (CityEconomyText.populationUpkeep, growth.populationUpkeep),
          (CityEconomyText.netFood, growth.netFood),
          (CityEconomyText.foodAfterBuildings, growth.foodAfterBuildings),
          (CityEconomyText.stabilityFoodBonus, growth.stabilityFoodBonus),
        ])
          CityEconomyMetric(
            label: copy.text(entry.$1),
            value: copy.number(entry.$2),
          ),
        if (!stalled) ...[
          const SizedBox(height: AonwSpacing.sm),
          Text(
            copy.text(CityEconomyText.estimateHint),
            style: AonwTextStyles.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _progress(bool stalled) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AonwSpacing.sm),
    child: ExcludeSemantics(
      child: LinearProgressIndicator(
        value: (growth.storedFood / growth.growthCost).clamp(0, 1),
        color: stalled ? AonwColorTokens.warning : AonwColorTokens.success,
        backgroundColor: AonwColorTokens.chipSurfaceDim,
        borderRadius: BorderRadius.circular(3),
        minHeight: 5,
      ),
    ),
  );
}

final class CityEconomyScience extends StatelessWidget {
  const CityEconomyScience({required this.science, super.key});

  final CityScienceDetailsView science;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    return CityEconomySection(
      title: copy.text(CityEconomyText.science),
      children: [
        CityEconomyMetric(
          label: copy.text(CityEconomyText.total),
          value: copy.number(science.total),
          emphasized: true,
        ),
        const Divider(),
        for (final (label, amount) in copy.scienceSources(science))
          if (amount != 0)
            CityEconomyMetric(
              label: label,
              value: copy.signed(amount),
              deduction: amount < 0,
            ),
      ],
    );
  }
}
