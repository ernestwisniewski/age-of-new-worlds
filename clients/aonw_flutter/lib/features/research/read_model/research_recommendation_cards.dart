import 'research_view.dart';

/// The archived panel shows three cards. Keep every score available to other views.
List<ResearchRecommendationView> researchRecommendationCards(
  List<ResearchRecommendationView> scores,
) {
  final ranked = [...scores]..sort(_compare);
  return List.unmodifiable(ranked.take(3));
}

int _compare(ResearchRecommendationView a, ResearchRecommendationView b) {
  final score = b.score.compareTo(a.score);
  if (score != 0) return score;
  // The archived client uses 999 for an unknown completion time.
  final turns = (a.turnsRemaining ?? 999).compareTo(b.turnsRemaining ?? 999);
  if (turns != 0) return turns;
  final column = a.catalogColumn.compareTo(b.catalogColumn);
  if (column != 0) return column;
  final row = a.catalogRow.compareTo(b.catalogRow);
  if (row != 0) return row;
  return a.technology.index.compareTo(b.technology.index);
}
