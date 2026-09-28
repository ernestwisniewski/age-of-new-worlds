import 'package:flutter/material.dart';

import 'aonw_tokens.dart';

/// One interaction language for native controls and feature-level wrappers.
abstract final class AonwButtonStyles {
  static ButtonStyle action(
    ColorScheme colors, {
    bool outlined = false,
    bool destructive = false,
  }) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size.square(AonwSizes.minimumInteractive),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(
        horizontal: AonwSpacing.lg,
        vertical: AonwSpacing.sm,
      ),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AonwTypography.bodyFamily,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        fontFeatures: AonwTypography.tabularFigures,
      ),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AonwRadii.button)),
      ),
    ),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: colors.onSurface, width: 2);
      }
      if (!outlined) return BorderSide.none;
      return BorderSide(
        color: states.contains(WidgetState.disabled)
            ? colors.onSurface.withValues(alpha: 0.25)
            : colors.primary,
      );
    }),
    backgroundColor: destructive
        ? WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return null;
            return colors.error;
          })
        : null,
    foregroundColor: destructive
        ? WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return null;
            return colors.onError;
          })
        : null,
  );

  static ButtonStyle icon(ColorScheme colors) =>
      action(colors, outlined: true).copyWith(
        padding: const WidgetStatePropertyAll(EdgeInsets.all(AonwSpacing.sm)),
        iconSize: const WidgetStatePropertyAll(20),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primaryContainer;
          }
          return colors.surfaceContainerLow;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.onSurface.withValues(alpha: 0.38);
          }
          return states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.primary;
        }),
      );
}
