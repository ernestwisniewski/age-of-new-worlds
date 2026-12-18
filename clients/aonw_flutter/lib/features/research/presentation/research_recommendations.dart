part of 'research_overlay.dart';

/// Rank the full set of scores without reordering the research catalog.
final class _ResearchRecommendations extends StatelessWidget {
  _ResearchRecommendations({
    required this.options,
    required this.enabled,
    required this.onSelect,
    required this.onInspect,
    super.key,
  }) : _cards = researchRecommendationCards(options.recommendations);

  final ResearchOptionsView options;
  final List<ResearchRecommendationView> _cards;
  final bool enabled;
  final ValueChanged<TechnologyIdView> onSelect;
  final ValueChanged<TechnologyIdView> onInspect;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = (constraints.maxWidth / (280 * scale)).floor().clamp(
        1,
        3,
      );
      return ListView.builder(
        key: const ValueKey('research-recommendations'),
        itemCount: (_cards.length / columns).ceil(),
        itemBuilder: (context, row) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var column = 0; column < columns; column++)
              Expanded(child: _card(context, row * columns + column)),
          ],
        ),
      );
    },
  );

  Widget _card(BuildContext context, int index) {
    if (index >= _cards.length) return const SizedBox.shrink();
    final recommendation = _cards[index];
    final option = options.options.firstWhere(
      (option) => option.technology == recommendation.technology,
    );
    final copy = ResearchCopy.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AonwSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                copy.recommendationRank(index + 1),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final reason in recommendation.reasons)
                Text(copy.recommendationReason(reason)),
            ],
          ),
        ),
        _TechnologyOptionCard(
          option: option,
          enabled: enabled,
          onInspect: onInspect,
          onSelect: onSelect,
        ),
      ],
    );
  }
}
