part of 'research_overlay.dart';

final class _ResearchHeader extends StatelessWidget {
  const _ResearchHeader({
    required this.options,
    required this.selectionRequired,
    required this.onClose,
    required this.returnButton,
  });

  final ResearchOptionsView? options;
  final bool selectionRequired;
  final VoidCallback? onClose;
  final Widget? returnButton;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final compact = MediaQuery.sizeOf(context).width < 620;
    return Container(
      padding: compact
          ? const EdgeInsets.fromLTRB(12, 8, 6, 8)
          : const EdgeInsets.fromLTRB(16, 14, 10, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AonwColorTokens.chipSurface.withAlpha(230),
            AonwColorTokens.surfaceDeep.withAlpha(235),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AonwColorTokens.brand.withAlpha(110)),
        ),
      ),
      child: Row(
        children: [
          if (returnButton case final action?)
            action
          else if (!compact ||
              MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
            _emblem(compact),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AonwModalHeading(
                  label: copy.treeTitle,
                  compact: compact,
                  accent: _science,
                  wrap: true,
                ),
                const SizedBox(height: 2),
                if (options case final data?) _ResearchScience(options: data),
                if (selectionRequired)
                  Text(
                    copy.text(ResearchText.selectionRequired),
                    key: const ValueKey('research-selection-required'),
                    style: AonwTextStyles.bodyStrong.copyWith(color: _science),
                  ),
              ],
            ),
          ),
          _close(copy),
        ],
      ),
    );
  }

  Widget _close(ResearchCopy copy) => IconButton(
    key: const ValueKey('close-research'),
    tooltip: copy.text(ResearchText.close),
    onPressed: onClose,
    style: IconButton.styleFrom(
      backgroundColor: Colors.transparent,
      side: BorderSide.none,
    ),
    icon: AonwToolbarIcon(
      AonwToolbarIconData.close,
      color: onClose == null
          ? AonwColorTokens.textTertiary
          : AonwColorTokens.textMuted,
      size: 20,
    ),
  );

  Widget _emblem(bool compact) => Container(
    width: compact ? 32 : 38,
    height: compact ? 32 : 38,
    decoration: BoxDecoration(
      color: _science.withAlpha(38),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: _science.withAlpha(110)),
    ),
    child: const Center(
      child: AonwToolbarIcon(
        AonwToolbarIconData.science,
        color: _science,
        size: 20,
      ),
    ),
  );
}

final class _ResearchScience extends StatelessWidget {
  const _ResearchScience({required this.options});

  final ResearchOptionsView options;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Text(
      '${copy.text(ResearchText.sciencePerTurn)}: ${options.scienceYield.total}'
      '${options.scienceOverflow == 0 ? '' : '  ·  ${copy.text(ResearchText.overflow)}: ${options.scienceOverflow}'}',
      style: AonwTextStyles.bodySmall.copyWith(
        color: AonwColorTokens.textMuted,
        fontSize: MediaQuery.sizeOf(context).width < 620 ? 10 : 12,
      ),
    );
  }
}

final class _ActiveResearch extends StatelessWidget {
  const _ActiveResearch({required this.options, required this.active});
  final ResearchOptionsView options;
  final TechnologyIdView active;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final compact = MediaQuery.sizeOf(context).width < 620;
    final option = options.options
        .where((item) => item.technology == active)
        .firstOrNull;
    final turns = option?.turnsRemaining;
    return Container(
      key: const ValueKey('research-active-banner'),
      color: AonwColorTokens.background.withAlpha(132),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 9 : 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AonwSpriteThumbnail(
                frame: SpriteFrameId('technology.${active.name}'),
                size: compact ? 24 : 28,
                fit: BoxFit.contain,
                raised: true,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${copy.text(ResearchText.active)}: ${copy.technology(active)}'
                  '${turns == null ? '' : ' · ${copy.recommendationTurns(turns)}'}',
                  style: AonwTextStyles.bodyStrong.copyWith(color: _science),
                ),
              ),
            ],
          ),
          if (option != null && option.effectiveCost > 0) ...[
            const SizedBox(height: 7),
            LinearProgressIndicator(
              value: (option.progress / option.effectiveCost).clamp(0, 1),
              semanticsLabel: copy.technology(active),
              minHeight: compact ? 4 : 5,
              color: _science,
              backgroundColor: _science.withAlpha(34),
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ],
      ),
    );
  }
}
