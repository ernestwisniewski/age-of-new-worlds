import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import 'city_economy_copy.dart';

/// Rings compare positive sources. Deductions remain signed in the legend
/// and the center always shows the net total supplied by the engine.
final class CityOutputChart extends StatelessWidget {
  const CityOutputChart({
    required this.title,
    required this.total,
    required this.contributions,
    super.key,
  });

  final String title;
  final int total;
  final List<(String, int)> contributions;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final rows = contributions.where((row) => row.$2 != 0).toList();
    final ring = SizedBox.square(
      dimension: 82,
      child: CustomPaint(
        painter: _SourceRing([for (final row in rows) row.$2]),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                copy.number(total),
                style: AonwTextStyles.cardTitle.copyWith(fontSize: 20),
              ),
            ),
          ),
        ),
      ),
    );
    final legend = Column(
      spacing: 5,
      children: [
        for (final (index, row) in rows.indexed)
          _entry(row.$1, copy.signed(row.$2), _sourceColor(index, row.$2)),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AonwColorTokens.brand.withAlpha(72)),
        color: AonwColorTokens.background.withAlpha(125),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: AonwTextStyles.brandSubtitle),
          ),
          _layout(ring, rows.isEmpty ? null : legend),
        ],
      ),
    );
  }

  Widget _layout(Widget ring, Widget? legend) => LayoutBuilder(
    builder: (context, bounds) {
      if (legend == null) return Center(child: ring);
      if (bounds.maxWidth < 96 + MediaQuery.textScalerOf(context).scale(170)) {
        return Column(spacing: 8, children: [ring, legend]);
      }
      return Row(
        spacing: 12,
        children: [
          ring,
          Expanded(child: legend),
        ],
      );
    },
  );

  Widget _entry(String label, String value, Color color) => MergeSemantics(
    child: Row(
      spacing: 7,
      children: [
        Icon(Icons.circle, size: 8, color: color),
        Expanded(child: Text(label, style: AonwTextStyles.bodySmall)),
        Text(value, style: AonwTextStyles.bodyStrong.copyWith(color: color)),
      ],
    ),
  );
}

Color _sourceColor(int index, int amount) {
  if (amount < 0) return const Color(0xFFFF9C8D);
  const palette = [
    AonwColorTokens.scienceAccent,
    AonwColorTokens.brand,
    AonwColorTokens.info,
    AonwColorTokens.success,
    AonwColorTokens.resourcesAccent,
    AonwColorTokens.textMuted,
    Color(0xFFBDA5E8),
    Color(0xFFEC9DBD),
    Color(0xFF87D6E4),
    Color(0xFFBBC669),
    Color(0xFFEDB075),
    Color(0xFF94A2E8),
  ];
  return palette[index % palette.length];
}

final class _SourceRing extends CustomPainter {
  const _SourceRing(this.values);
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = AonwColorTokens.chipSurfaceDim;
    canvas.drawOval(rect, paint);
    final gross = values.fold<int>(
      0,
      (sum, value) => value > 0 ? sum + value : sum,
    );
    if (gross == 0) return;
    var start = -math.pi / 2;
    for (final (index, amount) in values.indexed) {
      if (amount <= 0) continue;
      final sweep = 2 * math.pi * amount / gross;
      final gap = amount == gross ? 0.0 : math.min(.045, sweep * .15);
      canvas.drawArc(
        rect,
        start,
        sweep - gap,
        false,
        paint..color = _sourceColor(index, amount),
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_SourceRing oldDelegate) =>
      !listEquals(values, oldDelegate.values);
}
