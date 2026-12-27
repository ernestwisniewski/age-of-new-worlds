part of 'map_selection_section.dart';

final class _SelectionCompactCollapsed extends StatelessWidget {
  const _SelectionCompactCollapsed({
    required this.command,
    required this.onToggle,
  });

  final Widget command;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 1,
    heightFactor: 1,
    child: DecoratedBox(
      key: const ValueKey('map-compact-deck-collapsed'),
      decoration: AonwHudFrame.reservesMenu(context)
          ? MapBottomDockLayout.cardDecoration(context)
          : BoxDecoration(
              color: AonwColorTokens.background.withAlpha(224),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AonwColorTokens.brand.withAlpha(130)),
            ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SelectionCompactToggle(collapsed: true, onToggle: onToggle),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 186),
              child: command,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Keep the same touch target in both expanded and collapsed landscape views.
final class _SelectionCompactToggle extends StatelessWidget {
  const _SelectionCompactToggle({
    required this.collapsed,
    required this.onToggle,
  });

  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final live = AonwHudFrame.reservesMenu(context);
    final glyph = AonwToolbarIcon(
      collapsed
          ? AonwToolbarIconData.chevronUp
          : AonwToolbarIconData.chevronDown,
      color: live ? AonwMapStyle.muted : AonwColorTokens.brandLight,
      size: 22,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(live ? AonwRadii.panel : 8),
      side: live ? const BorderSide(color: AonwMapStyle.line) : BorderSide.none,
    );
    return Tooltip(
      message: collapsed
          ? MaterialLocalizations.of(context).collapsedIconTapHint
          : MaterialLocalizations.of(context).expandedIconTapHint,
      child: Material(
        color: live ? AonwMapStyle.subtle : Colors.transparent,
        shape: shape,
        child: InkWell(
          key: const ValueKey('map-compact-deck-toggle'),
          onTap: onToggle,
          customBorder: shape,
          child: SizedBox.square(
            dimension: AonwSizes.minimumInteractive,
            child: Center(
              child: live
                  ? glyph
                  : Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AonwColorTokens.surface.withAlpha(215),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AonwColorTokens.brand.withAlpha(115),
                        ),
                      ),
                      child: glyph,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
