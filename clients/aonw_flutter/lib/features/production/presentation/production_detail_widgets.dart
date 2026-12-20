import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import 'production_detail_copy.dart';

final class ProductionDetailSection extends StatelessWidget {
  const ProductionDetailSection({
    required this.title,
    required this.children,
    this.framed = false,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final section = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title.toUpperCase(),
            style: AonwTextStyles.toolbarLabel.copyWith(
              color: AonwColorTokens.brand,
            ),
          ),
        ),
        SizedBox(height: framed ? 8 : 6),
        ...children,
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: framed ? 16 : 13),
      child: framed
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: AonwColorTokens.background.withAlpha(116),
                border: Border.all(color: AonwColorTokens.brand.withAlpha(64)),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                child: section,
              ),
            )
          : section,
    );
  }
}

final class ProductionDetailLine extends StatelessWidget {
  const ProductionDetailLine(this.text, {this.met, super.key});
  final String text;
  final bool? met;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: met,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (met case final checked?)
            Icon(
              checked ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 18,
              color: checked
                  ? AonwColorTokens.brandLight
                  : AonwColorTokens.danger,
            )
          else
            Text('•', style: _style),
          const SizedBox(width: 4),
          Expanded(child: Text(text, style: _style)),
        ],
      ),
    ),
  );

  static final _style = AonwTextStyles.bodySmall.copyWith(
    color: AonwColorTokens.textPrimary,
    height: 1.25,
  );
}

typedef ProductionMetric = (
  String label,
  int before,
  int after,
  Color color,
  AonwToolbarIconData icon,
);

/// Compare all bars within a card on the same scale, including negative yields.
List<Widget> productionComparisonRows(
  List<ProductionMetric> rows, {
  required String beforeLabel,
  required String afterLabel,
  bool compact = false,
}) {
  final extent = rows.fold(
    1,
    (limit, row) => math.max(limit, math.max(row.$2.abs(), row.$3.abs())),
  );
  return [
    for (final (label, before, after, color, icon) in rows)
      _ProductionDetailComparison(
        label: label,
        before: before,
        after: after,
        color: color,
        icon: icon,
        extent: extent,
        compact: compact,
        beforeLabel: beforeLabel,
        afterLabel: afterLabel,
      ),
  ];
}

final class _ProductionDetailComparison extends StatelessWidget {
  const _ProductionDetailComparison({
    required this.label,
    required this.before,
    required this.after,
    required this.color,
    required this.icon,
    required this.extent,
    required this.compact,
    required this.beforeLabel,
    required this.afterLabel,
  });
  final String label;
  final int before;
  final int after;
  final Color color;
  final AonwToolbarIconData icon;
  final int extent;
  final bool compact;
  final String beforeLabel;
  final String afterLabel;

  @override
  Widget build(BuildContext context) {
    final copy = ProductionDetailCopy.of(context);
    final a = copy.number(before);
    final b = copy.number(after);
    final resultColor = after < before ? AonwColorTokens.danger : color;
    return Semantics(
      label: '$label, $beforeLabel: $a, $afterLabel: $b',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 4 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(a, b, copy.signed(after - before), resultColor),
            if (compact) ...[
              const SizedBox(height: 4),
              _bar(after, resultColor.withAlpha(220)),
            ] else ...[
              const SizedBox(height: 6),
              _metric(
                beforeLabel,
                before,
                a,
                AonwColorTokens.textMuted,
                color.withAlpha(104),
              ),
              const SizedBox(height: 5),
              _metric(
                afterLabel,
                after,
                b,
                resultColor,
                resultColor.withAlpha(220),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _heading(String a, String b, String delta, Color resultColor) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AonwToolbarIcon(icon, color: color, size: 12),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: AonwTextStyles.bodySmall)),
        ],
      ),
      if (compact)
        Text(
          before == after ? b : '$a → $b (${delta})',
          style: AonwTextStyles.bodySmall.copyWith(color: resultColor),
        )
      else
        _comparison(a, b, delta, resultColor),
    ],
  );

  Widget _comparison(String a, String b, String delta, Color accent) => Wrap(
    spacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text('$a → $b', style: AonwTextStyles.bodyStrong),
      if (before != after)
        DecoratedBox(
          decoration: BoxDecoration(
            color: accent.withAlpha(24),
            border: Border.all(color: accent.withAlpha(115)),
            borderRadius: BorderRadius.circular(AonwRadii.pill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            child: Text(
              delta,
              style: AonwTextStyles.chipLabel.copyWith(color: accent),
            ),
          ),
        ),
    ],
  );

  Widget _metric(
    String caption,
    int value,
    String amount,
    Color labelColor,
    Color fill,
  ) => Row(
    children: [
      SizedBox(
        width: 70,
        child: Text(
          caption.toUpperCase(),
          style: AonwTextStyles.toolbarLabel.copyWith(
            fontSize: 8,
            color: labelColor,
          ),
        ),
      ),
      const SizedBox(width: 6),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 28),
        child: Text(
          amount,
          textAlign: TextAlign.right,
          style: AonwTextStyles.bodySmall.copyWith(
            color: labelColor,
            fontFeatures: AonwTypography.tabularFigures,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: _bar(value, fill)),
    ],
  );

  Widget _bar(int value, Color fill) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: ColoredBox(
      color: AonwColorTokens.surface,
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.abs() / extent,
          child: ColoredBox(
            color: fill,
            child: SizedBox(height: compact ? 4 : 5),
          ),
        ),
      ),
    ),
  );
}
