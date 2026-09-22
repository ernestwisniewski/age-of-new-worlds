import 'package:flutter/material.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_hud_surface.dart';

final class EmpireMetricGrid extends StatelessWidget {
  const EmpireMetricGrid({
    required this.title,
    required this.icon,
    required this.metrics,
    super.key,
  });
  final String title;
  final IconData icon;
  final List<(String, IconData, String)> metrics;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Icon(icon, size: 16, color: AonwColorTokens.brand),
          const SizedBox(width: 8),
          Flexible(child: Text(title, style: AonwTextStyles.sectionHeader)),
          const SizedBox(width: 8),
          const Expanded(child: Divider()),
        ],
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 420 ? 2 : 4;
          final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, icon, value) in metrics)
                SizedBox(
                  width: width,
                  child: AonwHudSurface(
                    elevation: AonwHudElevation.flat,
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Icon(icon, size: 16, color: AonwColorTokens.brand),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(label, style: AonwTextStyles.body),
                        ),
                        const SizedBox(width: 6),
                        Text(value, style: AonwTextStyles.bodyStrong),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}
