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
      decoration: BoxDecoration(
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

/// The visible 38-pixel source control keeps a 48-pixel touch target.
final class _SelectionCompactToggle extends StatelessWidget {
  const _SelectionCompactToggle({
    required this.collapsed,
    required this.onToggle,
  });

  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: collapsed
        ? MaterialLocalizations.of(context).collapsedIconTapHint
        : MaterialLocalizations.of(context).expandedIconTapHint,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: const ValueKey('map-compact-deck-toggle'),
        onTap: onToggle,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AonwColorTokens.surface.withAlpha(215),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AonwColorTokens.brand.withAlpha(115)),
              ),
              child: AonwToolbarIcon(
                collapsed
                    ? AonwToolbarIconData.chevronUp
                    : AonwToolbarIconData.chevronDown,
                color: AonwColorTokens.brandLight,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
