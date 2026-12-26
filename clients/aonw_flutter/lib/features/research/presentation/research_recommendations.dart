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
      final cards = [
        for (var index = 0; index < _cards.length; index++)
          _card(index, horizontal),
      ];
      return SingleChildScrollView(
        key: const ValueKey('research-recommendations'),
        padding: EdgeInsets.fromLTRB(inset, inset, inset, inset + 2),
        // Only the three recommendations share a baseline. The catalog
        // remains a lazy list and does not measure off-screen cards.
        child: horizontal
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: cards,
              ),
      );
    },
  );

  Widget _card(int index, bool horizontal) {
    final recommendation = _cards[index];
    return _RecommendationCard(
      rank: index + 1,
      alignActions: horizontal,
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
