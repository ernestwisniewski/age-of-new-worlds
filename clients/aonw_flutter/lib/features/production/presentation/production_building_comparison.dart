import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../read_model/production_details_view.dart';
import '../read_model/production_view.dart';
import 'production_building_details.dart';
import 'production_copy.dart';
import 'production_detail_copy.dart';
import 'production_detail_widgets.dart';

final class ProductionBuildingComparison extends StatelessWidget {
  const ProductionBuildingComparison({
    required this.reference,
    required this.candidate,
    super.key,
  });

  final ProductionDetailsView reference;
  final ProductionDetailsView candidate;

  bool get _comparable =>
      reference.cityId == candidate.cityId &&
      reference.stamp.matches(candidate.stamp) &&
      reference.option.target is BuildingProductionTargetView &&
      candidate.option.target is BuildingProductionTargetView &&
      !sameProductionTarget(reference.option.target, candidate.option.target);

  @override
  Widget build(BuildContext context) {
    final a = reference.effects;
    final b = candidate.effects;
    if (!_comparable ||
        a is! BuildingProductionDetailsView ||
        b is! BuildingProductionDetailsView) {
      return const SizedBox.shrink();
    }

    final copy = ProductionDetailCopy.of(context);
    final left = productionBuildingMetrics(copy, a);
    final right = productionBuildingMetrics(copy, b);
    final changed = [
      for (var i = 0; i < left.length; i++)
        if (_delta(left[i]) != 0 || _delta(right[i]) != 0) i,
    ];
    final production = ProductionCopy.of(context);
    final first = _choice(
      copy,
      production,
      copy.l10n.productionComparisonReference,
      reference.option,
      [for (final i in changed) left[i]],
    );
    final second = _choice(
      copy,
      production,
      copy.l10n.productionComparisonCandidate,
      candidate.option,
      [for (final i in changed) right[i]],
    );
    return ProductionDetailSection(
      title: copy.l10n.productionComparisonTitle,
      framed: true,
      children: [
        _comparisonLayout(first, second),
        if (changed.isEmpty)
          ProductionDetailLine(copy.l10n.buildingDetailsNoYieldChange),
      ],
    );
  }
}

int _delta(ProductionMetric row) => row.$3 - row.$2;

Widget _comparisonLayout(List<Widget> first, List<Widget> second) =>
    LayoutBuilder(
      builder: (context, constraints) {
        final font = MediaQuery.textScalerOf(context).scale(12);
        if (constraints.maxWidth < 24 * font) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [...first, const Divider(), ...second],
          );
        }
        return _columns(first, second);
      },
    );

// Each pair shares a row so a wrapped name or blocker never shifts one
// building's output against a different metric in the other column.
Widget _columns(List<Widget> left, List<Widget> right) => Table(
  border: const TableBorder(
    verticalInside: BorderSide(color: AonwColorTokens.chipSurfaceDim),
  ),
  children: [
    for (var i = 0; i < left.length; i++)
      TableRow(
        children: [
          Padding(padding: const EdgeInsets.only(right: 8), child: left[i]),
          Padding(padding: const EdgeInsets.only(left: 8), child: right[i]),
        ],
      ),
  ],
);

List<Widget> _choice(
  ProductionDetailCopy copy,
  ProductionCopy production,
  String role,
  ProductionOptionView option,
  List<ProductionMetric> metrics,
) {
  final name = production.target(option.target);
  final completed = option.availability.completedInCity;
  final blocked =
      production.technologyRequirement(option.availability) ??
      production.rejection(option.blocker);
  return [
    Text(role, style: AonwTextStyles.bodySmall),
    Text(
      name,
      style: AonwTextStyles.commandLabel.copyWith(
        color: AonwColorTokens.brandLight,
      ),
    ),
    Wrap(
      spacing: 8,
      children: [
        Text(
          copy.l10n.cityProductionCostShort(option.cost),
          style: AonwTextStyles.bodyStrong,
        ),
        Text(
          completed
              ? production.text(ProductionText.completed)
              : production.estimate(option.forecast),
          style: AonwTextStyles.bodySmall,
        ),
      ],
    ),
    if (!completed && blocked != null)
      Text(
        blocked,
        style: AonwTextStyles.bodySmall.copyWith(
          color: AonwColorTokens.warning,
        ),
      )
    else
      const SizedBox.shrink(),
    const SizedBox(height: 6),
    for (final row in metrics) _metric(name, row, copy),
  ];
}

Widget _metric(String name, ProductionMetric row, ProductionDetailCopy copy) {
  final delta = _delta(row);
  final value = copy.signed(delta);
  final color = switch (delta) {
    > 0 => AonwColorTokens.successLight,
    < 0 => AonwColorTokens.warning,
    _ => AonwColorTokens.textSecondary,
  };
  return Semantics(
    container: true,
    excludeSemantics: true,
    label: '$name, ${row.$1}, $value',
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, bounds) => Row(
          children: [
            AonwToolbarIcon(row.$5, color: row.$4, size: 15),
            const SizedBox(width: 4),
            Expanded(child: Text(row.$1, style: AonwTextStyles.bodySmall)),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bounds.maxWidth * 0.45),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AonwTextStyles.bodyStrong.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
