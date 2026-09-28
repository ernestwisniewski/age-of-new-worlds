import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// A non-interactive metric; values include their unit or an explicit label.
final class AonwStatChip extends StatelessWidget {
  const AonwStatChip({required this.value, this.label, this.icon, super.key});

  final String? label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label == null ? value : '$label: $value',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(AonwRadii.frame + 2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AonwSpacing.sm,
            vertical: AonwSpacing.xs,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                if (icon case final glyph?)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AonwSpacing.xs,
                      ),
                      child: Icon(glyph, size: 16, color: colors.primary),
                    ),
                  ),
                if (label != null) TextSpan(text: '$label '),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: AonwTextStyles.bodySmall.copyWith(color: colors.onSurface),
          ),
        ),
      ),
    );
  }
}
