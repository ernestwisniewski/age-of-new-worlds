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
    return CityEconomySection(
      title: copy.text(CityEconomyText.growth),
      children: [
        Text(copy.growthStatus(growth), style: AonwTextStyles.bodyStrong),
        const SizedBox(height: AonwSpacing.sm),
        for (final entry in [
          (CityEconomyText.storedFood, growth.storedFood),
          (CityEconomyText.growthCost, growth.growthCost),
          (CityEconomyText.populationUpkeep, growth.populationUpkeep),
          (CityEconomyText.netFood, growth.netFood),
          (CityEconomyText.foodAfterBuildings, growth.foodAfterBuildings),
          (CityEconomyText.stabilityFoodBonus, growth.stabilityFoodBonus),
        ])
          CityEconomyMetric(
            label: copy.text(entry.$1),
            value: copy.number(entry.$2),
          ),
        const Divider(),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.foodDeposit),
          value: copy.number(growth.foodDeposit),
          emphasized: true,
        ),
        const SizedBox(height: AonwSpacing.sm),
        Text(
          copy.text(CityEconomyText.estimateHint),
          style: AonwTextStyles.bodySmall,
        ),
      ],
    );
  }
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
        for (final entry in [
          (CityEconomyText.base, science.base),
          (CityEconomyText.buildings, science.buildings),
          (CityEconomyText.specialization, science.specialization),
          (CityEconomyText.technology, science.technology),
          (CityEconomyText.capAdjustment, science.capAdjustment),
          (CityEconomyText.artifacts, science.artifacts),
          (CityEconomyText.wonders, science.wonders),
          (CityEconomyText.project, science.project),
        ])
          CityEconomyMetric(
            label: copy.text(entry.$1),
            value: copy.signed(entry.$2),
          ),
        const Divider(),
        CityEconomyMetric(
          label: copy.text(CityEconomyText.total),
          value: copy.number(science.total),
          emphasized: true,
        ),
      ],
    );
  }
}
