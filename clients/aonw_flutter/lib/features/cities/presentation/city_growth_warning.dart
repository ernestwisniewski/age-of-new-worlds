import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../read_model/city_economy_view.dart';
import 'city_economy_copy.dart';

extension CityGrowthColors on CityGrowthDetailsView {
  Color get progressColor {
    if (estimatedTurns != null) return AonwColorTokens.success;
    return issue == null
        ? AonwColorTokens.textSecondary
        : AonwColorTokens.warning;
  }
}

/// One explanation shared by the income strip and city inspections.
final class CityGrowthWarning extends StatelessWidget {
  const CityGrowthWarning({
    required this.issue,
    this.compact = false,
    super.key,
  });

  final CityGrowthIssue issue;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final copy = CityEconomyCopy.of(context);
    final hint = copy.text(issue.hint);
    final line = Row(
      key: const ValueKey('city-growth-warning'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AonwSpacing.xs,
      children: [
        const AonwToolbarIcon(
          AonwToolbarIconData.warning,
          size: 16,
          color: AonwColorTokens.warning,
        ),
        Flexible(
          child: Text(
            compact ? copy.text(issue.short) : hint,
            semanticsLabel: hint,
            style: AonwTextStyles.bodyStrong.copyWith(
              height: compact ? 1.15 : null,
              color: compact
                  ? AonwColorTokens.warning
                  : AonwColorTokens.brandLight,
            ),
          ),
        ),
      ],
    );
    if (compact) {
      return Tooltip(message: hint, excludeFromSemantics: true, child: line);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AonwSpacing.xs),
      child: line,
    );
  }
}
