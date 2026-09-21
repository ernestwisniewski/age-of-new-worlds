import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../read_model/city_view.dart';
import 'city_copy.dart';
import 'city_economy_copy.dart';

final class CityEconomySection extends StatelessWidget {
  const CityEconomySection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AonwSpacing.md),
    decoration: BoxDecoration(
      color: AonwColorTokens.surface,
      border: Border.all(color: AonwColorTokens.brand.withAlpha(48)),
      borderRadius: BorderRadius.circular(AonwRadii.panel),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AonwTextStyles.cardTitle),
        ),
        const SizedBox(height: AonwSpacing.sm),
        ...children,
      ],
    ),
  );
}

final class CityEconomyMetric extends StatelessWidget {
  const CityEconomyMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
    super.key,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AonwSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AonwSpacing.sm,
        runSpacing: AonwSpacing.xs,
        children: [
          Text(label, style: AonwTextStyles.body),
          Text(
            value,
            style: emphasized
                ? AonwTextStyles.bodyStrong.copyWith(
                    color: AonwColorTokens.brandLight,
                  )
                : AonwTextStyles.bodyStrong,
          ),
        ],
      ),
    ),
  );
}

final class CityYieldValues extends StatelessWidget {
  const CityYieldValues({required this.value, this.signed = false, super.key});

  final YieldValueView value;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final cityCopy = CityCopy.of(context);
    return Wrap(
      spacing: AonwSpacing.sm,
      runSpacing: AonwSpacing.xs,
      children: [
        for (final entry in [
          (CityText.food, value.food, AonwColorTokens.successLight),
          (CityText.production, value.production, AonwColorTokens.brandLight),
          (CityText.gold, value.gold, AonwColorTokens.warning),
          (CityText.defense, value.defense, AonwColorTokens.info),
        ])
          Text(
            '${cityCopy.text(entry.$1)} '
            '${signed ? copy.signed(entry.$2) : copy.number(entry.$2)}',
            style: AonwTextStyles.bodyStrong.copyWith(color: entry.$3),
          ),
      ],
    );
  }
}
