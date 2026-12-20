part of 'research_overlay.dart';

final class _TechnologyCardHeading extends StatelessWidget {
  const _TechnologyCardHeading({
    required this.option,
    required this.onInspect,
    this.canRequestFocus = true,
  });

  final ResearchOptionView option;
  final ValueChanged<TechnologyIdView> onInspect;
  final bool canRequestFocus;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final compact = MediaQuery.sizeOf(context).width < 620;
    return Tooltip(
      message: copy.details,
      child: InkWell(
        key: ValueKey(('inspect-technology', option.technology.name)),
        onTap: () => onInspect(option.technology),
        canRequestFocus: canRequestFocus,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AonwSizes.minimumInteractive,
          ),
          child: Row(
            children: [
              AonwSpriteThumbnail(
                frame: SpriteFrameId('technology.${option.technology.name}'),
                size: compact ? 38 : 44,
                raised: true,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      copy.technology(option.technology),
                      style: AonwTextStyles.bodyStrong.copyWith(
                        fontSize: compact ? 12 : 13,
                        color: AonwColorTokens.textBright,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      copy.era(option.era).toUpperCase(),
                      style: AonwTextStyles.toolbarLabel.copyWith(
                        fontSize: compact ? 8.5 : 9,
                        letterSpacing: 0,
                        color: AonwColorTokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const ResearchInfoBadge(),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ResearchAction extends StatelessWidget {
  const _ResearchAction({
    required this.option,
    required this.enabled,
    required this.onSelect,
  });

  final ResearchOptionView option;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final available =
        option.availability == TechnologyAvailabilityView.available;
    return FilledButtonTheme(
      data: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AonwColorTokens.info,
          foregroundColor: AonwColorTokens.background,
        ),
      ),
      child: AonwButton(
        key: ValueKey(('select-technology', option.technology.name)),
        icon: const Icon(Icons.science_outlined, size: 16),
        label: copy.researchAction(option),
        semanticLabel:
            '${copy.researchAction(option)}: ${copy.technology(option.technology)}',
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
