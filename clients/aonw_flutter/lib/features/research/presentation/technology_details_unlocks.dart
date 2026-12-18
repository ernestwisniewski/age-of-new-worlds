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
        padding: const EdgeInsets.all(8),
        child: option.unlocks.isEmpty
            ? Text(
                copy.text(ResearchText.none),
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
                      Divider(
                        height: 10,
                        color: AonwColorTokens.brand.withAlpha(95),
                      ),
                    _button(copy, inspection, unlock),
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              AonwSpriteThumbnail(
                frame: researchUnlockArtwork(unlock),
                size: 38,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Expanded(child: _caption(copy, unlock)),
              const SizedBox(width: 8),
              const AonwToolbarIcon(
                AonwToolbarIconData.info,
                color: AonwColorTokens.textMuted,
                size: 18,
              ),
            ],
          ),
        ),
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
