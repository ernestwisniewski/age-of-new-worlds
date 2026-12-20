part of 'research_browser.dart';

const _accent = AonwColorTokens.scienceAccent;

final class _ResearchModeBar extends StatelessWidget {
  const _ResearchModeBar({
    required this.tree,
    required this.compact,
    required this.catalog,
    required this.count,
    required this.onToggle,
    required this.onCatalog,
    required this.onActive,
    required this.onSelection,
  });

  final bool tree;
  final bool compact;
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
    return Container(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(126),
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(65)),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.only(top: 8), child: title),
                actions,
              ],
            )
          : Row(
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

  Widget _title(ResearchCopy copy) => Row(
    children: [
      if (tree)
        const Icon(Icons.layers_outlined, color: _accent, size: 16)
      else
        const AonwToolbarIcon(
          AonwToolbarIconData.science,
          color: _accent,
          size: 16,
        ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          tree
              ? copy.fullTree
              : catalog
              ? copy.text(ResearchText.catalog)
              : copy.recommendedResearch,
          style: AonwTextStyles.bodyStrong,
        ),
      ),
    ],
  );

  Widget _actions(ResearchCopy copy) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (!tree && onCatalog != null)
        _shortcut(
          'research-recommendations-mode',
          catalog
              ? copy.backToRecommendations
              : copy.text(ResearchText.catalog),
          catalog ? Icons.auto_awesome_outlined : Icons.view_list_outlined,
          onCatalog!,
        ),
      if (tree && onActive != null)
        _shortcut(
          'research-locate-active',
          copy.locateActive,
          Icons.my_location,
          onActive!,
        ),
      if (tree && onSelection != null)
        _shortcut(
          'research-locate-selection',
          copy.locateSelection,
          Icons.center_focus_strong,
          onSelection!,
        ),
      _toggle(copy),
    ],
  );

  Widget _toggle(ResearchCopy copy) => TextButton.icon(
    key: const ValueKey('research-view-mode'),
    onPressed: onToggle,
    style: TextButton.styleFrom(
      foregroundColor: _accent,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      textStyle: AonwTextStyles.actionLabel.copyWith(
        fontSize: compact ? 10 : 11,
      ),
    ),
    icon: Icon(tree ? Icons.arrow_back : Icons.layers_outlined, size: 14),
    label: Text(
      tree
          ? (catalog
                ? copy.text(ResearchText.catalog)
                : copy.backToRecommendations)
          : copy.showTree(count),
    ),
  );

  Widget _shortcut(
    String key,
    String tooltip,
    IconData icon,
    VoidCallback action,
  ) => IconButton(
    key: ValueKey(key),
    onPressed: action,
    tooltip: tooltip,
    style: IconButton.styleFrom(
      foregroundColor: _accent,
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
    ),
    icon: Icon(icon, size: 18),
  );
}
