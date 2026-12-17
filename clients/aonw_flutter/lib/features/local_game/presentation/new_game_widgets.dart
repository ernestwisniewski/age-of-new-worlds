import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_panel.dart';

final class NewGameSection extends StatelessWidget {
  const NewGameSection({
    required this.title,
    required this.icon,
    required this.child,
    this.keyName,
    super.key,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? keyName;

  @override
  Widget build(BuildContext context) => AonwPanel(
    key: keyName == null ? null : ValueKey(keyName),
    semanticLabel: title,
    padding: const EdgeInsets.all(AonwSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, color: AonwColorTokens.brand),
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AonwSpacing.md),
        child,
      ],
    ),
  );
}

final class NewGameFact extends StatelessWidget {
  const NewGameFact({
    required this.title,
    required this.body,
    required this.icon,
    super.key,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.surfaceDeep.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      border: Border.all(
        color: AonwColorTokens.brandDark.withValues(alpha: 0.7),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AonwSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AonwColorTokens.brandLight),
          const SizedBox(width: AonwSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AonwSpacing.xs),
                Text(
                  body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AonwColorTokens.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

final class NewGameSummaryRow extends StatelessWidget {
  const NewGameSummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final name = Text(
      label,
      style: AonwTextStyles.toolbarLabel.copyWith(
        color: AonwColorTokens.textSecondary,
      ),
    );
    final detail = Text(
      value,
      style: AonwTextStyles.bodyStrong.copyWith(
        color: AonwColorTokens.brandLight,
      ),
    );
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AonwColorTokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AonwColorTokens.brandDark.withAlpha(115)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AonwColorTokens.brand),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, bounds) {
                if (bounds.maxWidth <
                    MediaQuery.textScalerOf(context).scale(240)) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, const SizedBox(height: 4), detail],
                  );
                }
                return Row(
                  children: [
                    SizedBox(
                      width: (bounds.maxWidth * 0.35).clamp(90, 170),
                      child: name,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: detail),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One map tile for both the selected entry and the keyboard-accessible menu.
final class NewGameMapCard extends StatelessWidget {
  const NewGameMapCard({
    required this.name,
    required this.dimensions,
    required this.selected,
    super.key,
  });

  final String name;
  final String dimensions;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 4),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: selected
          ? AonwColorTokens.brand.withAlpha(38)
          : AonwColorTokens.card,
      borderRadius: BorderRadius.circular(AonwRadii.panel),
      border: Border.all(
        color: selected
            ? AonwColorTokens.brandLight
            : AonwColorTokens.brandDark,
      ),
    ),
    child: Row(
      children: [
        const Icon(Icons.public, color: AonwColorTokens.brand, size: 19),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AonwTextStyles.cardTitle),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  text: dimensions,
                  style: AonwTextStyles.cardMeta,
                ),
                textScaler: MediaQuery.textScalerOf(context),
              ),
            ],
          ),
        ),
        if (selected)
          const Icon(
            Icons.check_circle_outline,
            color: AonwColorTokens.brandLight,
            size: 18,
          ),
      ],
    ),
  );
}
