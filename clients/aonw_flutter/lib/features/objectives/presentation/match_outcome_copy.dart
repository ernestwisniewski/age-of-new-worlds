part of 'match_outcome_overlay.dart';

typedef _OutcomeTone = ({String title, Color color, AonwToolbarIconData icon});

_OutcomeTone _outcomeTone(AonwLocalizations l10n, MatchOutcomeOverlay match) {
  final winner = match.outcome.winnerPlayerId;
  final actor = match.actorPlayerId;
  if (winner == null) {
    return (
      title: l10n.gameOutcomeDrawTitle,
      color: AonwColorTokens.warning,
      icon: AonwToolbarIconData.hourglass,
    );
  }
  if (actor == null || actor.isEmpty) {
    return (
      title: l10n.gameOutcomeCompleteTitle,
      color: AonwColorTokens.brand,
      icon: AonwToolbarIconData.flag,
    );
  }
  return winner == actor
      ? (
          title: l10n.gameOutcomeVictoryTitle,
          color: AonwColorTokens.success,
          icon: AonwToolbarIconData.checkCircle,
        )
      : (
          title: l10n.gameOutcomeDefeatTitle,
          color: Color.lerp(
            AonwColorTokens.danger,
            AonwColorTokens.textBright,
            .42,
          )!,
          icon: AonwToolbarIconData.warning,
        );
}

({String condition, String subtitle}) _outcomeCopy(
  AonwLocalizations l10n,
  MatchOutcomeOverlay match,
) {
  final id = match.outcome.winnerPlayerId;
  final winner = id == null ? null : match._name(l10n, id);
  String subtitle(String noWinner, String Function(String) result) =>
      winner == null ? noWinner : result(winner);

  return switch (match.outcome.condition) {
    GameOutcomeConditionView.conquest => (
      condition: l10n.gameOutcomeConditionConquest,
      subtitle: subtitle(
        l10n.gameOutcomeConquestNoWinner,
        l10n.gameOutcomeConquestWinner,
      ),
    ),
    GameOutcomeConditionView.domination => (
      condition: l10n.gameOutcomeConditionDomination,
      subtitle: subtitle(
        l10n.gameOutcomeDominationNoWinner,
        l10n.gameOutcomeDominationWinner,
      ),
    ),
    GameOutcomeConditionView.cultural => (
      condition: l10n.turnText('outcomeCultural'),
      subtitle: subtitle(
        l10n.gameOutcomeCulturalNoWinner,
        l10n.gameOutcomeCulturalWinner,
      ),
    ),
    GameOutcomeConditionView.resignation => (
      condition: l10n.gameOutcomeConditionResignation,
      subtitle: subtitle(
        l10n.gameOutcomeResignationNoWinner,
        l10n.gameOutcomeResignationWinner,
      ),
    ),
    GameOutcomeConditionView.score => (
      condition: l10n.gameOutcomeConditionScore,
      subtitle: subtitle(
        l10n.gameOutcomeScoreNoWinner,
        l10n.gameOutcomeScoreWinner,
      ),
    ),
    GameOutcomeConditionView.draw => (
      condition: l10n.gameOutcomeConditionScoreDraw,
      subtitle: l10n.gameOutcomeScoreDrawSubtitle,
    ),
    GameOutcomeConditionView.ongoing => throw StateError(
      'An ongoing match has no outcome summary.',
    ),
  };
}
