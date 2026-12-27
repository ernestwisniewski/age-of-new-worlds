part of 'research_browser.dart';

const _accent = AonwColorTokens.scienceAccent;

final class _ResearchModeBar extends StatelessWidget {
  const _ResearchModeBar({
    required this.tree,
    required this.compact,
    required this.embedded,
    required this.catalog,
    required this.count,
    required this.onToggle,
    required this.onCatalog,
    required this.onActive,
    required this.onSelection,
  });

  final bool tree;
  final bool compact;
  final bool embedded;
  final bool catalog;
  final int count;
  final VoidCallback onToggle;
  final VoidCallback? onCatalog;
  final VoidCallback? onActive;
  final VoidCallback? onSelection;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final title = _title(copy);
    final actions = _actions(copy);
    final inset = compact ? AonwSpacing.md : AonwSpacing.lg;
    return Container(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(126),
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(65)),
        ),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(
        inset,
        compact || !embedded ? AonwSpacing.sm : 0,
        inset,
        embedded ? 0 : AonwSpacing.sm,
      ),
      child: compact
          ? Column(
              spacing: embedded ? 0 : AonwSpacing.sm,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [title, actions],
            )
          : Row(
              spacing: AonwSpacing.md,
              children: [
                Expanded(child: title),
                Flexible(
                  flex: 2,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: actions,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _title(ResearchCopy copy) {
    final (label, icon) = tree
        ? (copy.fullTree, Icons.layers_outlined)
        : catalog
        ? (copy.text(ResearchText.catalog), Icons.view_list_outlined)
        : (copy.recommendedResearch, Icons.auto_awesome_outlined);
    return Semantics(
      key: const ValueKey('research-current-view'),
      container: true,
      header: true,
      liveRegion: true,
      child: Row(
        spacing: AonwSpacing.sm,
        children: [
          if (embedded && !tree)
            const AonwToolbarIcon(
              AonwToolbarIconData.science,
              color: _accent,
              size: 16,
            )
          else
            Icon(icon, color: _accent, size: embedded ? 16 : 18),
          Expanded(
            child: Text(
              label,
              style: embedded
                  ? AonwTextStyles.bodyStrong
                  : AonwTextStyles.bodyStrong.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  // These actions name the destination. Leaving the tree returns to the
  // list the player opened it from, without changing the research order.
  Widget _actions(ResearchCopy copy) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AonwSpacing.sm,
    runSpacing: AonwSpacing.sm,
    children: [
      if (!tree && onCatalog != null) _switchList(copy),
      if (tree && onActive != null)
        AonwIconButton(
          key: const ValueKey('research-locate-active'),
          tooltip: copy.locateActive,
          icon: Icons.my_location,
          onPressed: onActive,
        ),
      if (tree && onSelection != null)
        AonwIconButton(
          key: const ValueKey('research-locate-selection'),
          tooltip: copy.locateSelection,
          icon: Icons.center_focus_strong,
          onPressed: onSelection,
        ),
      _toggle(copy),
    ],
  );

  Widget _toggle(ResearchCopy copy) {
    const key = ValueKey('research-view-mode');
    final icon = tree ? Icons.arrow_back : Icons.layers_outlined;
    final label = tree
        ? (catalog
              ? copy.text(ResearchText.catalog)
              : copy.backToRecommendations)
        : copy.showTree(count);
    // An embedded browser uses the inline science summary and a lighter
    // text action. The framed overlay has room for a full outlined button.
    if (embedded) {
      return TextButton.icon(
        key: key,
        onPressed: onToggle,
        style: TextButton.styleFrom(
          foregroundColor: _accent,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          textStyle: AonwTextStyles.actionLabel.copyWith(
            fontSize: compact ? 10 : 11,
          ),
        ),
        icon: Icon(icon, size: 14),
        label: Text(label),
      );
    }
    return AonwButton(
      key: key,
      onPressed: onToggle,
      variant: AonwButtonVariant.secondary,
      icon: Icon(icon, size: 18),
      label: label,
    );
  }

  Widget _switchList(ResearchCopy copy) {
    const key = ValueKey('research-recommendations-mode');
    final label = catalog
        ? copy.backToRecommendations
        : copy.text(ResearchText.catalog);
    final icon = catalog
        ? Icons.auto_awesome_outlined
        : Icons.view_list_outlined;
    if (compact) {
      return AonwIconButton(
        key: key,
        tooltip: label,
        icon: icon,
        onPressed: onCatalog,
      );
    }
    return AonwButton(
      key: key,
      label: label,
      variant: AonwButtonVariant.quiet,
      icon: Icon(icon, size: 18),
      onPressed: onCatalog,
    );
  }
}
