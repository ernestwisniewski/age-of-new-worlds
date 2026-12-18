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
      _title(context),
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

  Widget _title(BuildContext context) {
    final name = ResearchCopy.of(context).technology(technology);
    const accent = AonwColorTokens.scienceAccent;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 10;
    return Semantics(
      header: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 30),
        child: Row(
          children: [
            Flexible(
              flex: 4,
              child: Tooltip(
                message: name,
                child: Text(
                  name,
                  maxLines: largeText ? null : 1,
                  overflow: largeText ? null : TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color.lerp(accent, AonwColorTokens.brandLight, 0.35),
                    fontFamily: AonwTypography.headingFamily,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                    height: 1.05,
                    fontFeatures: AonwTypography.tabularFigures,
                    shadows: [
                      Shadow(
                        color: AonwColorTokens.background.withAlpha(235),
                        offset: const Offset(0, 1),
                      ),
                      Shadow(
                        color: AonwColorTokens.background.withAlpha(210),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                      Shadow(color: accent.withAlpha(120), blurRadius: 18),
                    ],
                  ),
                ),
              ),
            ),
            if (!largeText) ...[
              const SizedBox(width: 7),
              Flexible(flex: 2, child: _rule()),
            ],
          ],
        ),
      ),
    );
  }

  Widget _rule() {
    const accent = AonwColorTokens.scienceAccent;
    return Row(
      children: [
        Transform.rotate(
          angle: 0.7853981634,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AonwColorTokens.brandLight.withAlpha(190),
              boxShadow: [
                BoxShadow(color: accent.withAlpha(85), blurRadius: 8),
              ],
            ),
            child: const SizedBox.square(dimension: 4),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent.withAlpha(150), accent.withAlpha(0)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AonwColorTokens.background.withAlpha(190),
                  blurRadius: 5,
                ),
              ],
            ),
            child: const SizedBox(height: 1.2),
          ),
        ),
      ],
    );
  }
}
