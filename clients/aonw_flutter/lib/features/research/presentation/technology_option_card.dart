part of 'research_overlay.dart';

final class _TechnologyOptionCard extends StatelessWidget {
  const _TechnologyOptionCard({
    required this.option,
    required this.enabled,
    required this.onSelect,
    required this.onInspect,
  });

  final ResearchOptionView option;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final ValueChanged<TechnologyIdView> onInspect;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final available =
        option.availability == TechnologyAvailabilityView.available;
    final active = option.availability == TechnologyAvailabilityView.active;
    return Card(
      key: ValueKey(('research-option', option.technology.name)),
      margin: const EdgeInsets.all(5),
      elevation: 0,
      color: available ? const Color(0xF51D2630) : AonwColorTokens.card,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: active ? _science : const Color(0x96788EA7)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TechnologyCardHeading(
              option: option,
              onInspect: onInspect,
              // Keep the existing Tab and gamepad path to unlocks and selection.
              canRequestFocus: false,
            ),
            const SizedBox(height: 8),
            _facts(copy),
            ResearchUnlockList(option: option),
            const SizedBox(height: 10),
            _ResearchAction(
              option: option,
              enabled: enabled,
              onSelect: onSelect,
            ),
          ],
        ),
      ),
    );
  }

  Widget _facts(ResearchCopy copy) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(
        copy.availability(option.availability),
        style: AonwTextStyles.bodyStrong,
      ),
      Text('${copy.progress}: ${option.progress} / ${option.effectiveCost}'),
      LinearProgressIndicator(
        value: option.effectiveCost <= 0
            ? 0
            : (option.progress / option.effectiveCost).clamp(0, 1),
        minHeight: 4,
        color: _science,
        backgroundColor: AonwColorTokens.background.withAlpha(180),
        semanticsLabel: copy.progress,
      ),
      if (option.turnsRemaining case final turns?)
        Text(copy.recommendationTurns(turns)),
      if (option.boostDiscountBasisPoints > 0)
        Text(
          '${copy.text(ResearchText.boost)}: ${copy.discount(option.boostDiscountBasisPoints)}',
        ),
      if (option.prerequisites.isNotEmpty)
        Text(
          '${copy.text(ResearchText.prerequisites)}: ${copy.requirementsLabel(option)}',
        ),
      if (copy.blockedLabel(option) case final blocked?) Text(blocked),
    ],
  );
}
