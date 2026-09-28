part of 'research_tree.dart';

final class _ResearchTreeNode extends StatelessWidget {
  const _ResearchTreeNode({
    required this.option,
    required this.onInspect,
    required this.onSelect,
    required this.enabled,
    required this.turnsRemaining,
    required this.path,
  });

  final ResearchOptionView option;
  final ValueChanged<TechnologyIdView> onInspect;
  final ValueChanged<TechnologyIdView> onSelect;
  final bool enabled;
  final int? turnsRemaining;
  final ResearchTreePath path;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = path.target == option.technology;
    final related = path.contains(option.technology);
    final border = switch (option.availability) {
      TechnologyAvailabilityView.active => colors.secondary,
      TechnologyAvailabilityView.available => colors.primary,
      TechnologyAvailabilityView.unlocked => colors.tertiary,
      TechnologyAvailabilityView.lockedByTechnology => colors.error,
      _ => colors.outline,
    };
    return Material(
      color: related ? colors.surfaceContainerHigh : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? colors.onSurface : border,
          width: selected ? 3 : 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Semantics(
              selected: selected,
              button: true,
              child: InkWell(
                key: ValueKey(('research-tree-node', option.technology.name)),
                onTap: () => onInspect(option.technology),
                child: Padding(
                  padding: _treeContentPadding,
                  child: TechnologyCardContent(
                    option: option,
                    compact: true,
                    turnsRemaining: turnsRemaining,
                  ),
                ),
              ),
            ),
          ),
          _action(context),
        ],
      ),
    );
  }

  Widget _action(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final available =
        option.availability == TechnologyAvailabilityView.available;
    return Padding(
      padding: _treeActionPadding,
      child: AonwButton(
        key: ValueKey(('research-tree-select', option.technology.name)),
        label: copy.text(ResearchText.choose),
        semanticLabel:
            '${copy.text(ResearchText.choose)}: ${copy.technology(option.technology)}',
        onPressed: enabled && available
            ? () => onSelect(option.technology)
            : null,
        disabledReason: available
            ? null
            : copy.availability(option.availability),
      ),
    );
  }
}
