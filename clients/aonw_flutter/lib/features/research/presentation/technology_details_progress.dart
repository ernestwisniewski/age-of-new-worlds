part of 'technology_details.dart';

final class _TechnologyProgress extends StatelessWidget {
  const _TechnologyProgress({required this.option});

  final ResearchOptionView option;

  @override
  Widget build(BuildContext context) {
    final copy = ResearchCopy.of(context);
    final turns = copy.turnsLabel(option);
    final amount = '${option.progress}/${option.effectiveCost}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AonwColorTokens.background.withAlpha(124),
        border: Border.all(color: _accent.withAlpha(60)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _progressLabel(copy, turns == null ? amount : '$amount • $turns'),
            const SizedBox(height: 8),
            _bar(copy),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _pill(copy.stateLabel(option)),
                _pill('${option.effectiveCost}'),
                if (turns != null ||
                    option.availability ==
                        TechnologyAvailabilityView.available ||
                    option.availability == TechnologyAvailabilityView.active)
                  _pill(turns ?? copy.noProgress),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(ResearchCopy copy) {
    final ratio = option.effectiveCost <= 0
        ? 0.0
        : (option.progress / option.effectiveCost).clamp(0.0, 1.0);
    final corners = BorderRadius.circular(999);
    return Semantics(
      label: copy.progress,
      value: '${(ratio * 100).round()}%',
      child: ClipRRect(
        borderRadius: corners,
        child: ColoredBox(
          color: AonwColorTokens.surfaceDeep.withAlpha(170),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: ratio,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: _accent.withAlpha(220),
                  borderRadius: corners,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _progressLabel(ResearchCopy copy, String amount) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AonwToolbarIcon(
            AonwToolbarIconData.science,
            color: _accent,
            size: 16,
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              copy.progress.toUpperCase(),
              style: AonwTextStyles.sectionHeader.copyWith(color: _accent),
            ),
          ),
        ],
      ),
      Text(
        amount,
        style: const TextStyle(
          color: AonwColorTokens.textBright,
          fontFamily: AonwTypography.headingFamily,
          fontSize: 12,
          letterSpacing: 0.25,
          fontWeight: FontWeight.w900,
          fontFeatures: AonwTypography.tabularFigures,
        ),
      ),
    ],
  );

  Widget _pill(String text) => DecoratedBox(
    decoration: BoxDecoration(
      color: _accent.withAlpha(24),
      border: Border.all(color: _accent.withAlpha(115)),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      child: Text(
        text,
        style: AonwTextStyles.chipLabel.copyWith(color: _accent),
      ),
    ),
  );
}
