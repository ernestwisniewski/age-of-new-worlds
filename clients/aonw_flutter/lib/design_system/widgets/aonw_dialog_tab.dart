import 'package:flutter/material.dart';

import '../aonw_tokens.dart';

/// A panel chooses how many filters fit each row. The button owns the
/// interaction states so a keyboard focus ring is distinct from selection.
final class AonwDialogTab extends StatelessWidget {
  const AonwDialogTab({
    required this.selected,
    required this.onPressed,
    required this.child,
    this.accent = AonwColorTokens.brand,
    this.buttonKey,
    this.autofocus = false,
    this.expanded,
    super.key,
  });

  final bool selected;
  final bool? expanded;
  final Color accent;
  final Key? buttonKey;
  final bool autofocus;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.highContrastOf(context);
    final color = selected
        ? AonwColorTokens.textBright
        : AonwColorTokens.textPrimary;
    return OutlinedButton(
      key: buttonKey,
      autofocus: autofocus,
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.square(AonwSizes.minimumInteractive),
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: AonwSpacing.xs,
          vertical: AonwSpacing.sm,
        ),
        backgroundColor: selected
            ? Color.alphaBlend(accent.withAlpha(50), AonwColorTokens.surface)
            : AonwColorTokens.chipSurface.withAlpha(150),
        foregroundColor: color,
        textStyle: AonwTextStyles.bodyStrong,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ).copyWith(side: _border(contrast)),
      child: Semantics(selected: selected, expanded: expanded, child: child),
    );
  }

  WidgetStateProperty<BorderSide> _border(bool contrast) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: AonwColorTokens.textSecondary.withAlpha(64));
        }
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AonwColorTokens.textBright, width: 2);
        }
        if (selected) return BorderSide(color: accent, width: 2);
        final hover = states.contains(WidgetState.hovered);
        return BorderSide(
          color: accent.withAlpha(hover || contrast ? 190 : 80),
        );
      });
}
