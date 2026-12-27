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
    final showEmblem =
        !compact || MediaQuery.textScalerOf(context).scale(10) <= 15;
    return AonwDialogHeader(
      title: copy.treeTitle,
      closeKey: const ValueKey('close-research'),
      closeTooltip: copy.text(ResearchText.close),
      onClose: onClose,
      framed: true,
      compact: compact,
      accent: _science,
      leading: returnButton ?? (showEmblem ? _emblem(compact) : null),
      subtitle: options == null && !selectionRequired
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AonwSpacing.xs,
              children: [
                if (options case final data?) _ResearchScience(options: data),
                if (selectionRequired)
                  Text(
                    copy.text(ResearchText.selectionRequired),
                    key: const ValueKey('research-selection-required'),
                    style: AonwTextStyles.bodyStrong.copyWith(color: _science),
                  ),
              ],
            ),
    );
  }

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
  const _ResearchScience({required this.options, this.embedded = false});

  final ResearchOptionsView options;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    return Text(
      '${copy.text(ResearchText.sciencePerTurn)}: ${options.scienceYield.total}'
      '${options.scienceOverflow == 0 ? '' : '  ·  ${copy.text(ResearchText.overflow)}: ${options.scienceOverflow}'}',
      style: embedded
          ? AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.textMuted,
              fontSize: MediaQuery.sizeOf(context).width < 620 ? 10 : 12,
            )
          : AonwTextStyles.bodySmall,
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
