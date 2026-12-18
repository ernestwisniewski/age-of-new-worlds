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
    String technologies(List<TechnologyIdView> values) => values.isEmpty
        ? copy.text(ResearchText.none)
        : values.map(copy.technology).join(', ');
    return Card.outlined(
      key: ValueKey(('research-option', option.technology.name)),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tooltip(
              message: copy.details,
              child: InkWell(
                // Keep the existing gamepad and Tab path to the command.
                // Keyboard and gamepad inspection is also available in the tree.
                canRequestFocus: false,
                key: ValueKey(('inspect-technology', option.technology.name)),
                onTap: () => onInspect(option.technology),
                child: TechnologyCardContent(
                  option: option,
                  showUnlocks: false,
                ),
              ),
            ),
            ResearchUnlockList(option: option),
            const SizedBox(height: AonwSpacing.sm),
            Text(
              '${copy.text(ResearchText.boost)}: '
              '${copy.discount(option.boostDiscountBasisPoints)}',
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
