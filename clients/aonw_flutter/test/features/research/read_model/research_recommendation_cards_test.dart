import 'package:aonw_flutter/features/research/read_model/research_recommendation_cards.dart';
import 'package:aonw_flutter/features/research/read_model/research_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'the panel ranks three of all available scores without changing input',
    () {
      final mining = _score(TechnologyIdView.mining, score: 90);
      final agriculture = _score(TechnologyIdView.agriculture, score: 80);
      final fishing = _score(TechnologyIdView.fishing, score: 70);
      final trade = _score(TechnologyIdView.trade, score: 60, turns: 1);
      final input = [trade, fishing, mining, agriculture];
      final expected = [mining, agriculture, fishing];
      expect(researchRecommendationCards(input), expected);
      expect(researchRecommendationCards(input.reversed.toList()), expected);
      expect(input, [trade, fishing, mining, agriculture]);
      expect(researchRecommendationCards([]), isEmpty);
      expect(researchRecommendationCards([trade]), [trade]);
    },
  );

  test('unknown ETA uses 999 before the authored column and row', () {
    final early = _score(TechnologyIdView.fishing, turns: 998, column: 3);
    final unknown = _score(TechnologyIdView.agriculture, column: 2);
    final late = _score(TechnologyIdView.mining, turns: 1000);
    expect(researchRecommendationCards([late, unknown, early]), [
      early,
      unknown,
      late,
    ]);
    final equal = _score(TechnologyIdView.woodworking, turns: 999, column: 1);
    expect(researchRecommendationCards([unknown, equal]), [equal, unknown]);
  });

  test('authored column and row take precedence over technology identity', () {
    final wood = _score(TechnologyIdView.woodworking, column: 1, row: 4);
    final mining = _score(TechnologyIdView.mining, row: 4);
    final hunting = _score(TechnologyIdView.hunting, row: 8);
    expect(researchRecommendationCards([wood, hunting, mining]), [
      mining,
      hunting,
      wood,
    ]);
    final agriculture = _score(TechnologyIdView.agriculture, row: 4);
    expect(researchRecommendationCards([mining, agriculture]), [
      agriculture,
      mining,
    ]);
  });
}

ResearchRecommendationView _score(
  TechnologyIdView technology, {
  int score = 1,
  int? turns,
  int column = 0,
  int row = 0,
}) => ResearchRecommendationView(
  technology: technology,
  score: score,
  turnsRemaining: turns,
  catalogColumn: column,
  catalogRow: row,
  reasons: const [],
);
