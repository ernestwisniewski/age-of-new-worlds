import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design_system/aonw_tokens.dart';

String empireSigned(NumberFormat number, int value) =>
    value > 0 ? '+${number.format(value)}' : number.format(value);

/// The parent supplies a common scale for all bars in a comparison.
final class EmpireComparisonBar extends StatelessWidget {
  const EmpireComparisonBar({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.ratio,
    required this.color,
    super.key,
  });

  final String label;
  final String value;
  final Key valueKey;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AonwSpacing.xs,
    children: [
      EmpireAmountRow(
        label: label,
        value: value,
        valueKey: valueKey,
        color: color,
        labelStyle: AonwTextStyles.bodyStrong,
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
  );
}

final class EmpireAmountRow extends StatelessWidget {
  const EmpireAmountRow({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.color,
    this.labelStyle = AonwTextStyles.body,
    super.key,
  });

  final String label;
  final String value;
  final Key valueKey;
  final Color color;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: LayoutBuilder(
      builder: (context, bounds) => Row(
        spacing: AonwSpacing.sm,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          // Let short amounts use their natural width even at large text sizes.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bounds.maxWidth * 0.45),
            child: Text(
              value,
              key: valueKey,
              textAlign: TextAlign.end,
              style: AonwTextStyles.bodyStrong.copyWith(color: color),
            ),
          ),
        ],
      ),
    ),
  );
}
