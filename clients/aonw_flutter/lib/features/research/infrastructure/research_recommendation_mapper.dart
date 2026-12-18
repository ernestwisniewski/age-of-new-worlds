part of 'research_view_mapper.dart';

List<ResearchRecommendationView> _recommendations(
  AonwResearchOptionsResult wire,
) {
  final entries = wire.recommendations;
  final available = {
    for (final option in wire.options)
      if (option.availability == AonwTechnologyAvailability.available)
        option.technology: option,
  };
  if (entries.length != available.length) {
    throw const FormatException(
      'Research scores do not cover available choices.',
    );
  }
  return [
    for (final entry in entries)
      _recommendation(entry, available.remove(entry.technology)),
  ];
}

ResearchRecommendationView _recommendation(
  AonwResearchRecommendation entry,
  AonwResearchOption? option,
) {
  if (option == null ||
      entry.turnsRemaining != option.turnsRemaining ||
      !_validCatalogIndex(entry.catalogColumn) ||
      !_validCatalogIndex(entry.catalogRow) ||
      entry.reasons.toSet().length != entry.reasons.length) {
    throw const FormatException('Invalid research recommendation projection.');
  }
  return ResearchRecommendationView(
    technology: TechnologyIdView.values.byName(entry.technology.name),
    catalogColumn: entry.catalogColumn,
    catalogRow: entry.catalogRow,
    score: entry.score,
    turnsRemaining: entry.turnsRemaining,
    reasons: [
      for (final reason in entry.reasons)
        ResearchRecommendationReasonView.values.byName(reason.name),
    ],
  );
}

bool _validCatalogIndex(int index) => index >= 0 && index <= 0xff;
