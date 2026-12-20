import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_modal_heading.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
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
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
    decoration: BoxDecoration(
      color: AonwColorTokens.surface.withAlpha(150),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(48)),
      borderRadius: BorderRadius.circular(AonwRadii.panel),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AonwModalHeading(
          label: title,
          accent: AonwColorTokens.brand,
          wrap: true,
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
      spacing: signed ? 3 : 5,
      runSpacing: signed ? 3 : 5,
      children: [
        for (final (label, amount, icon, color) in [
          (
            CityText.food,
            value.food,
            AonwToolbarIconData.growth,
            const Color(0xFF87C96A),
          ),
          (
            CityText.production,
            value.production,
            AonwToolbarIconData.production,
            const Color(0xFFC9A95F),
          ),
          (
            CityText.gold,
            value.gold,
            AonwToolbarIconData.commerce,
            const Color(0xFFE0C35C),
          ),
          (
            CityText.defense,
            value.defense,
            AonwToolbarIconData.defense,
            const Color(0xFF8DA8E8),
          ),
        ])
          _chip(
            '${cityCopy.text(label)} ${signed ? copy.signed(amount) : copy.number(amount)}',
            icon,
            color,
            empty: amount == 0,
          ),
      ],
    );
  }

  Widget _chip(
    String label,
    AonwToolbarIconData icon,
    Color color, {
    required bool empty,
  }) => Container(
    constraints: BoxConstraints(minHeight: signed ? 22 : 26),
    padding: EdgeInsets.symmetric(horizontal: signed ? 5 : 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withAlpha(empty ? 12 : 28),
      border: Border.all(color: color.withAlpha(empty ? 44 : 105)),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AonwToolbarIcon(icon, size: signed ? 12 : 14, color: color),
        SizedBox(width: signed ? 3 : 4),
        Flexible(
          child: Text(
            label,
            style: AonwTextStyles.bodyStrong.copyWith(
              color: empty
                  ? AonwColorTokens.textSecondary
                  : AonwColorTokens.textBright,
              fontSize: signed ? 11 : 12,
            ),
          ),
        ),
      ],
    ),
  );
}
