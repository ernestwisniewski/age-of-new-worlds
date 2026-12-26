part of 'research_overlay.dart';

final class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.rank,
    required this.alignActions,
    required this.reasons,
    required this.option,
    required this.enabled,
    required this.onInspect,
    required this.onSelect,
  });

  final int rank;
  final bool alignActions;
  final List<ResearchRecommendationReasonView> reasons;
  final ResearchOptionView option;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onInspect;
  final ValueChanged<TechnologyIdView> onSelect;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final compact = MediaQuery.sizeOf(context).width < 620;
    return Semantics(
      container: true,
      label: copy.recommendationRank(rank),
      child: Card(
        key: ValueKey(('research-option', option.technology.name)),
        margin: EdgeInsets.zero,
        elevation: 0,
        color: const Color(0xF51D2630),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: rank == 1
                ? _science.withAlpha(210)
                : const Color(0x96788EA7),
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 10 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TechnologyCardHeading(option: option, onInspect: onInspect),
              const SizedBox(height: 10),
              _facts(copy),
              if (reasons.isNotEmpty) ...[
                const SizedBox(height: 10),
                _section(copy.reasonHeading),
                for (final reason in reasons)
                  _line(copy.recommendationReason(reason)),
              ],
              const SizedBox(height: 8),
              if (option.unlocks.isNotEmpty) ...[
                _section(copy.unlocks),
                ResearchUnlockList(option: option, compact: true),
              ] else if (option.effects.isNotEmpty) ...[
                _section(copy.effects),
                for (final effect in copy.effectLines(option)) _line(effect),
              ] else
                _line(copy.noUnlocks),
              if (alignActions) const Spacer(),
              const SizedBox(height: 11),
              _ResearchAction(
                option: option,
                enabled: enabled,
                onSelect: onSelect,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _facts(ResearchCopy copy) => Wrap(
    spacing: 14,
    runSpacing: 6,
    children: [
      _fact(
        AonwToolbarIconData.hourglass,
        copy.turnsLabel(option) ?? copy.noProgress,
        _science,
      ),
      _fact(
        AonwToolbarIconData.stats,
        '${option.progress}/${option.effectiveCost}',
        AonwColorTokens.info,
      ),
      if (option.boostDiscountBasisPoints > 0)
        _fact(
          AonwToolbarIconData.science,
          '${copy.text(ResearchText.boost)} · ${copy.discount(option.boostDiscountBasisPoints)}',
          AonwColorTokens.brand,
        ),
    ],
  );

  Widget _fact(AonwToolbarIconData icon, String label, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AonwToolbarIcon(icon, color: color, size: 18),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          style: AonwTextStyles.commandLabel.copyWith(
            color: AonwColorTokens.textPrimary,
          ),
        ),
      ),
    ],
  );

  Widget _section(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text(
      label,
      style: AonwTextStyles.commandLabel.copyWith(color: _science),
    ),
  );

  Widget _line(String text) => Text(
    text,
    style: AonwTextStyles.body.copyWith(
      color: AonwColorTokens.textPrimary,
      fontSize: 14,
      height: 1.25,
    ),
  );
}
