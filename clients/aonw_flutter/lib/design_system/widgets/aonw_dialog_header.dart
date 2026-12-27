import 'package:flutter/material.dart';

import '../aonw_tokens.dart';
import 'aonw_modal_heading.dart';
import 'aonw_toolbar_icon.dart';

/// Use the frame on edge-to-edge panels and the plain row inside a padded card.
final class AonwDialogHeader extends StatelessWidget {
  const AonwDialogHeader({
    required this.title,
    required this.closeKey,
    required this.closeTooltip,
    required this.onClose,
    this.leading,
    this.subtitle,
    this.accent = AonwColorTokens.brand,
    this.autofocus = false,
    this.compact = false,
    this.framed = false,
    this.alignTop = false,
    this.maxTitleLines,
    super.key,
  });

  final String title;
  final Key closeKey;
  final String closeTooltip;
  final VoidCallback? onClose;
  final Widget? leading;
  final Widget? subtitle;
  final Color accent;
  final bool autofocus;
  final bool compact;
  final bool framed;
  final bool alignTop;
  final int? maxTitleLines;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: alignTop
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (leading case final icon?) ...[
          icon,
          const SizedBox(width: AonwSpacing.sm),
        ],
        Expanded(child: _caption()),
        AonwDialogCloseButton(
          buttonKey: closeKey,
          tooltip: closeTooltip,
          onPressed: onClose,
          autofocus: autofocus,
        ),
      ],
    );
    if (!framed) return row;
    final contrast = MediaQuery.highContrastOf(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AonwSpacing.md,
        AonwSpacing.xs,
        AonwSpacing.xs,
        AonwSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: contrast ? Theme.of(context).colorScheme.surface : null,
        gradient: contrast
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AonwColorTokens.surfaceDeep, AonwColorTokens.surface],
              ),
        border: Border(
          bottom: BorderSide(color: accent.withAlpha(contrast ? 230 : 84)),
        ),
      ),
      child: row,
    );
  }

  Widget _caption() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      AonwModalHeading(
        label: title,
        accent: accent,
        compact: compact,
        wrap: true,
        maxLines: maxTitleLines,
      ),
      if (subtitle case final detail?)
        DefaultTextStyle.merge(style: AonwTextStyles.bodySmall, child: detail),
    ],
  );
}

/// Illustrated dialogs can position the same close action beside their artwork.
final class AonwDialogCloseButton extends StatelessWidget {
  const AonwDialogCloseButton({
    required this.buttonKey,
    required this.tooltip,
    required this.onPressed,
    this.autofocus = false,
    super.key,
  });

  final Key buttonKey;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => IconButton(
    key: buttonKey,
    tooltip: tooltip,
    autofocus: autofocus,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AonwSizes.minimumInteractive),
      visualDensity: VisualDensity.standard,
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
      hoverColor: AonwColorTokens.brand.withAlpha(32),
      focusColor: AonwColorTokens.brand.withAlpha(64),
    ),
    icon: AonwToolbarIcon(
      AonwToolbarIconData.close,
      size: 20,
      color: onPressed == null
          ? AonwColorTokens.textTertiary
          : AonwColorTokens.textMuted,
    ),
  );
}
