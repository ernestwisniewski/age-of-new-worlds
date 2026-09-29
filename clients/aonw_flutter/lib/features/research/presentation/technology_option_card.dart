part of 'research_overlay.dart';

final class _TechnologyOptionCard extends StatelessWidget {
  const _TechnologyOptionCard({
    required this.option,
    required this.enabled,
    required this.onSelect,
    this.turnsRemaining,
  });

  final ResearchOptionView option;
  final bool enabled;
  final int? turnsRemaining;
  final ValueChanged<TechnologyIdView> onSelect;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final available =
        option.availability == TechnologyAvailabilityView.available;
    String technologies(List<TechnologyIdView> values) => values.isEmpty
        ? copy.text(ResearchText.none)
        : values.map(copy.technology).join(', ');
    final percent = option.boostDiscountBasisPoints / 100;
    return Card.outlined(
      key: ValueKey(('research-option', option.technology.name)),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TechnologyCardContent(
              option: option,
              turnsRemaining: turnsRemaining,
              showUnlocks: false,
            ),
            ResearchUnlockList(option: option),
            const SizedBox(height: AonwSpacing.sm),
            Text(
              '${copy.text(ResearchText.boost)}: '
              '${percent.toStringAsFixed(percent.truncateToDouble() == percent ? 0 : 2)}%',
            ),
            Text(
              '${copy.text(ResearchText.prerequisites)}: '
              '${technologies(option.prerequisites)}',
            ),
            Text(
              '${copy.text(ResearchText.blockedBy)}: '
              '${technologies(option.blockedBy)}',
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AonwButton(
                key: ValueKey(('select-technology', option.technology.name)),
                onPressed: enabled && available
                    ? () => onSelect(option.technology)
                    : null,
                label: copy.text(ResearchText.choose),
                disabledReason: available
                    ? null
                    : copy.availability(option.availability),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
