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
      final compact = constraints.maxWidth < 620;
      final horizontal = constraints.maxWidth >= 792 * math.max(1, scale);
      final inset = compact ? 12.0 : 16.0;
      return SingleChildScrollView(
        key: const ValueKey('research-recommendations'),
        padding: EdgeInsets.fromLTRB(inset, inset, inset, inset + 2),
        child: Flex(
          direction: horizontal ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: horizontal
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            for (var index = 0; index < _cards.length; index++)
              if (horizontal) Expanded(child: _card(index)) else _card(index),
          ],
        ),
      );
    },
  );

  Widget _card(int index) {
    final recommendation = _cards[index];
    return _RecommendationCard(
      rank: index + 1,
      reasons: recommendation.reasons,
      option: options.options.firstWhere(
        (option) => option.technology == recommendation.technology,
      ),
      enabled: enabled,
      onInspect: onInspect,
      onSelect: onSelect,
    );
  }
}
