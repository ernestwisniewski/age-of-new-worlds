import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import 'resource_details.dart';

final class ResourceBreakdownCard extends StatelessWidget {
  const ResourceBreakdownCard({
    required this.section,
    required this.accent,
    required this.onCity,
    super.key,
  });

  final ResourceSection section;
  final Color accent;
  final ValueChanged<String>? onCity;

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    final largest = section.lines.fold<double>(
      0,
      (prior, row) => math.max(prior, row.amount?.toDouble().abs() ?? 0),
    );
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(contrast ? 255 : 132),
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        border: Border.all(color: accent.withAlpha(contrast ? 255 : 70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (section.title.isNotEmpty) ...[
            Text(
              section.title,
              style: AonwTextStyles.sectionHeader.copyWith(color: accent),
            ),
            const SizedBox(height: 6),
          ],
          if (section.lines.isEmpty)
            Text(
              context.aonwL10n.resourceText('empty'),
              style: AonwTextStyles.bodySmall,
            ),
          for (final (index, line) in section.lines.indexed) ...[
            if (index > 0) const SizedBox(height: 5),
            _row(context, line, largest),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ResourceLine line, double largest) {
    final amount = line.amount;
    final valueColor = _color(context, line);
    final stacked = MediaQuery.textScalerOf(context).scale(12) > 18;
    final label = Text(line.detail.label, style: AonwTextStyles.bodySmall);
    final value = Text(
      line.detail.value,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      style: AonwTextStyles.bodyStrong.copyWith(color: valueColor),
    );
    final contents = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (stacked) ...[
            label,
            value,
          ] else
            Row(
              spacing: 10,
              children: [
                Expanded(child: label),
                Expanded(child: value),
              ],
            ),
          if (amount != null && amount != 0 && largest > 0) ...[
            const SizedBox(height: 4),
            _bar(amount.toDouble().abs() / largest, valueColor),
          ],
        ],
      ),
    );
    final cityId = line.cityId;
    if (cityId == null || onCity == null) return contents;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => onCity!(cityId),
        borderRadius: BorderRadius.circular(AonwRadii.panel),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: contents,
        ),
      ),
    );
  }

  Color _color(BuildContext context, ResourceLine line) =>
      switch (line.amount ?? 0) {
        _ when line.detail.warning => AonwColorTokens.warning,
        _ when MediaQuery.highContrastOf(context) => Theme.of(
          context,
        ).colorScheme.onSurface,
        < 0 => AonwColorTokens.dangerLight,
        > 0 => AonwColorTokens.brandLight,
        _ => AonwColorTokens.textPrimary,
      };

  Widget _bar(double fraction, Color valueColor) => ClipRRect(
    borderRadius: BorderRadius.circular(AonwRadii.pill),
    child: ColoredBox(
      color: AonwColorTokens.surfaceDeep.withAlpha(160),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: fraction,
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            color: valueColor.withAlpha(210),
            borderRadius: BorderRadius.circular(AonwRadii.pill),
          ),
        ),
      ),
    ),
  );
}
