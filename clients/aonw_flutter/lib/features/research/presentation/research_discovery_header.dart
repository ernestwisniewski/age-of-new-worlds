part of 'research_discovery_overlay.dart';

final class _DiscoveryHeader extends StatelessWidget {
  const _DiscoveryHeader({
    required this.technology,
    required this.playerName,
    required this.onMinimize,
  });

  final TechnologyIdView technology;
  final String playerName;
  final VoidCallback onMinimize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
    child: LayoutBuilder(
      builder: (context, bounds) {
        final minimize = _minimize(context);
        final title = _caption(context);
        if (bounds.maxWidth < 220 ||
            MediaQuery.textScalerOf(context).scale(10) > 15) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_thumbnail(), minimize],
              ),
              const SizedBox(height: AonwSpacing.sm),
              title,
            ],
          );
        }
        return Row(
          children: [
            _thumbnail(),
            const SizedBox(width: 14),
            Expanded(child: title),
            const SizedBox(width: 8),
            minimize,
          ],
        );
      },
    ),
  );

  Widget _thumbnail() => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.background.withAlpha(185),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(110)),
      borderRadius: BorderRadius.circular(8),
    ),
    child: SizedBox.square(
      dimension: 86,
      child: Center(
        child: AonwSpriteThumbnail(
          frame: SpriteFrameId('technology.${technology.name}'),
          fit: BoxFit.contain,
          raised: true,
        ),
      ),
    ),
  );

  Widget _caption(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.aonwL10n.researchDiscoveryTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AonwTextStyles.toolbarLabel.copyWith(
          color: AonwColorTokens.brand,
        ),
      ),
      const SizedBox(height: 5),
      AonwModalHeading(
        label: ResearchCopy.of(context).technology(technology),
        accent: AonwColorTokens.scienceAccent,
      ),
      const SizedBox(height: 4),
      Text(
        playerName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AonwTextStyles.cardMeta,
      ),
    ],
  );

  Widget _minimize(BuildContext context) => IconButton(
    key: const ValueKey('minimize-research-discovery'),
    onPressed: onMinimize,
    tooltip: context.aonwL10n.researchDiscoveryMinimize,
    visualDensity: VisualDensity.compact,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
      minimumSize: const Size.square(40),
    ),
    icon: const DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.brandLight,
        borderRadius: BorderRadius.all(Radius.circular(1)),
      ),
      child: SizedBox(width: 12, height: 1.5),
    ),
  );
}
