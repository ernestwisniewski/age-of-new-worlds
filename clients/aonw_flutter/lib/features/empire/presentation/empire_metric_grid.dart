import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';

final class EmpireMetricGrid extends StatelessWidget {
  const EmpireMetricGrid({
    required this.title,
    required this.icon,
    required this.metrics,
    this.accent = AonwColorTokens.brand,
    super.key,
  });
  final String title;
  final AonwToolbarIconData icon;
  final Color accent;
  final List<(String, AonwToolbarIconData, String, Color)> metrics;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          AonwToolbarIcon(icon, size: 16, color: accent),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              title.toUpperCase(),
              style: AonwTextStyles.sectionHeader.copyWith(
                fontSize: 10.5,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent.withAlpha(130), accent.withAlpha(0)],
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 9),
      LayoutBuilder(
        builder: (context, constraints) {
          final scaledWidth =
              constraints.maxWidth / MediaQuery.textScalerOf(context).scale(10);
          final columns = scaledWidth >= 64
              ? 4
              : scaledWidth >= 30
              ? 2
              : 1;
          final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, glyph, value, color) in metrics)
                SizedBox(
                  width: width,
                  child: _metric(label, glyph, value, color),
                ),
            ],
          );
        },
      ),
    ],
  );

  Widget _metric(
    String label,
    AonwToolbarIconData glyph,
    String value,
    Color color,
  ) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      color: AonwColorTokens.background.withAlpha(126),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(60)),
    ),
    child: Row(
      children: [
        AonwToolbarIcon(glyph, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: AonwTextStyles.toolbarLabel.copyWith(
              color: AonwColorTokens.textSecondary,
              fontSize: 8.5,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: AonwTextStyles.toolbarLabel.copyWith(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
