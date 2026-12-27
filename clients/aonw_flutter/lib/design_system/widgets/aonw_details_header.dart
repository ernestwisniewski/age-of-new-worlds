import 'package:flutter/material.dart';

import '../aonw_tokens.dart';
import 'aonw_modal_heading.dart';
import 'aonw_toolbar_icon.dart';

/// Illustrated header for technology, building, unit and wonder details.
final class AonwDetailsHeader extends StatelessWidget {
  const AonwDetailsHeader({
    required this.title,
    required this.subtitle,
    required this.artwork,
    required this.onClose,
    required this.closeKey,
    required this.stacked,
    this.leading,
    this.accent = AonwColorTokens.brand,
    this.artworkSize = 56,
    this.artworkAlpha = 24,
    this.autofocus = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget artwork;
  final VoidCallback onClose;
  final Key closeKey;
  final bool stacked;
  final Widget? leading;
  final Color accent;
  final double artworkSize;
  final int artworkAlpha;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
      decoration: BoxDecoration(
        color: AonwColorTokens.chipSurface.withAlpha(225),
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(110)),
        ),
      ),
      child: _layout(context),
    );
  }

  // Build the close button in reading order, before the research action.
  // A nested LayoutBuilder would register its focus node after the footer.
  Widget _layout(BuildContext context) {
    final close = _close(context);
    final name = _caption();
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ?leading,
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _artwork(),
                ),
              ),
              close,
            ],
          ),
          const SizedBox(height: 8),
          name,
        ],
      );
    }
    return Row(
      children: [
        ?leading,
        _artwork(),
        const SizedBox(width: 12),
        Expanded(child: name),
        close,
      ],
    );
  }

  Widget _close(BuildContext context) => IconButton(
    key: closeKey,
    autofocus: autofocus,
    onPressed: onClose,
    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
    ),
    icon: const AonwToolbarIcon(
      AonwToolbarIconData.close,
      color: AonwColorTokens.textMuted,
      size: 20,
    ),
  );

  Widget _caption() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwModalHeading(label: title, accent: accent),
      const SizedBox(height: 2),
      Text(
        subtitle.toUpperCase(),
        style: AonwTextStyles.toolbarLabel.copyWith(
          color: AonwColorTokens.textMuted,
        ),
      ),
    ],
  );

  Widget _artwork() => Container(
    width: artworkSize,
    height: artworkSize,
    decoration: BoxDecoration(
      color: accent.withAlpha(artworkAlpha),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: accent.withAlpha(110)),
    ),
    child: Center(child: artwork),
  );
}
