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
    this.deduction = false,
    super.key,
  });

  final String label;
  final String value;
  final bool emphasized;
  final bool deduction;

  TextStyle get _valueStyle {
    if (deduction) {
      return AonwTextStyles.bodyStrong.copyWith(color: AonwMapStyle.dangerText);
    }
    return emphasized
        ? AonwTextStyles.bodyStrong.copyWith(color: AonwColorTokens.brandLight)
        : AonwTextStyles.bodyStrong;
  }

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
          Text(value, style: _valueStyle),
        ],
      ),
    ),
  );
}

enum CityYieldKind {
  food(CityText.food, AonwToolbarIconData.growth, Color(0xFF87C96A)),
  production(
    CityText.production,
    AonwToolbarIconData.production,
    Color(0xFFC9A95F),
  ),
  gold(CityText.gold, AonwToolbarIconData.commerce, Color(0xFFE0C35C)),
  defense(CityText.defense, AonwToolbarIconData.defense, Color(0xFF8DA8E8));

  const CityYieldKind(this.label, this.icon, this.color);

  final CityText label;
  final AonwToolbarIconData icon;
  final Color color;

  int amount(YieldValueView value) => switch (this) {
    food => value.food,
    production => value.production,
    gold => value.gold,
    defense => value.defense,
  };
}

final class CityYieldValues extends StatelessWidget {
  const CityYieldValues({
    required this.value,
    this.signed = false,
    this.omitZero = false,
    super.key,
  });

  final YieldValueView value;
  final bool signed;
  final bool omitZero;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final cityCopy = CityCopy.of(context);
    return Wrap(
      spacing: signed ? 3 : 5,
      runSpacing: signed ? 3 : 5,
      children: [
        for (final kind in CityYieldKind.values)
          if (!omitZero || kind.amount(value) != 0)
            _chip(cityCopy.text(kind.label), kind, kind.amount(value), copy),
      ],
    );
  }

  Widget _chip(
    String label,
    CityYieldKind kind,
    int amount,
    CityEconomyCopy copy,
  ) {
    final empty = amount == 0;
    final color = amount < 0 ? AonwMapStyle.dangerText : kind.color;
    return Container(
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
          AonwToolbarIcon(kind.icon, size: signed ? 12 : 14, color: color),
          SizedBox(width: signed ? 3 : 4),
          Flexible(
            child: Text(
              '$label ${signed ? copy.signed(amount) : copy.number(amount)}',
              style: _amountStyle(amount),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _amountStyle(int amount) => AonwTextStyles.bodyStrong.copyWith(
    color: switch (amount) {
      < 0 => AonwMapStyle.dangerText,
      0 => AonwColorTokens.textSecondary,
      _ => AonwColorTokens.textBright,
    },
    fontSize: signed ? 11 : 12,
  );
}
