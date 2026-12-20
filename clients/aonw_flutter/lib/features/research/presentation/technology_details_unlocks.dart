part of 'technology_details.dart';

final class _DetailUnlocks extends StatelessWidget {
  const _DetailUnlocks({required this.option});

  final ResearchOptionView option;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final inspection = ResearchUnlockScope.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(116),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _accent.withAlpha(60)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 8,
          vertical: option.unlocks.isEmpty ? 8 : 0,
        ),
        child: option.unlocks.isEmpty
            ? Text(
                copy.noUnlocks,
                style: AonwTextStyles.bodySmall.copyWith(
                  color: AonwColorTokens.textPrimary,
                  height: 1.25,
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, unlock) in option.unlocks.indexed) ...[
                    if (index > 0)
                      Center(
                        heightFactor: 0,
                        child: Divider(
                          height: 10,
                          color: AonwColorTokens.brand.withAlpha(95),
                        ),
                      ),
                    _button(copy, inspection, unlock, index),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _button(
    ResearchCopy copy,
    ResearchUnlockScope scope,
    TechnologyUnlockView unlock,
    int index,
  ) {
    final location = (
      technology: option.technology,
      kind: unlock.kind,
      target: unlock.target,
      fromDetails: true,
    );
    return Semantics(
      button: true,
      label: '${copy.details} • ${copy.unlock(unlock)}',
      excludeSemantics: true,
      onTap: () => scope.onInspect(location),
      child: InkWell(
        key: ValueKey((
          'research-unlock',
          option.technology,
          unlock.kind,
          unlock.target,
        )),
        focusNode: scope.focusNodeFor(location),
        onTap: () => scope.onInspect(location),
        child: _content(copy, unlock, index),
      ),
    );
  }

  // Include the divider spacing in the hit target so text-only improvements
  // keep the original layout without losing touch or keyboard inspection.
  Widget _content(ResearchCopy copy, TechnologyUnlockView unlock, int index) {
    final compact = unlock.kind == TechnologyUnlockKindView.improvement;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: EdgeInsets.fromLTRB(
        0,
        index == 0 ? 8 : 5,
        0,
        index == option.unlocks.length - 1 ? 8 : 5,
      ),
      child: Row(
        crossAxisAlignment: compact
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          if (!compact) ...[
            ResearchUnlockPortrait(unlock: unlock, size: 38),
            const SizedBox(width: 10),
          ],
          Expanded(child: _caption(copy, unlock)),
          if (!compact) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: '${copy.details} • ${copy.unlock(unlock)}',
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(14),
                  border: Border.all(
                    color: AonwColorTokens.brand.withAlpha(110),
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: AonwToolbarIcon(
                    AonwToolbarIconData.info,
                    color: AonwColorTokens.textSecondary,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _caption(ResearchCopy copy, TechnologyUnlockView unlock) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        copy.unlockName(unlock),
        style: AonwTextStyles.bodySmall.copyWith(
          color: AonwColorTokens.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        copy.unlockCategory(unlock).toUpperCase(),
        style: AonwTextStyles.toolbarLabel.copyWith(
          color: AonwColorTokens.textMuted,
          fontSize: 8.5,
        ),
      ),
    ],
  );
}
