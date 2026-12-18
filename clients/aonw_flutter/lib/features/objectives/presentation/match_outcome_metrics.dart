part of 'match_outcome_overlay.dart';

List<Widget> _outcomeMetrics(
  AonwLocalizations l10n,
  MatchOutcomeOverlay match,
  Color accent,
) {
  final id = match.outcome.winnerPlayerId;
  final condition = match.outcome.condition;
  if (condition == GameOutcomeConditionView.score ||
      condition == GameOutcomeConditionView.draw) {
    return _scoreMetrics(match, accent);
  }
  return [
    if (id != null)
      _OutcomeMetric(
        accent: accent,
        label: l10n.gameOutcomeWinnerMetric,
        value: match._name(id),
      ),
    if (condition == GameOutcomeConditionView.domination)
      ..._dominationMetrics(l10n, match, accent)
    else
      ..._conditionMetrics(l10n, match, accent),
  ];
}

List<Widget> _conditionMetrics(
  AonwLocalizations l10n,
  MatchOutcomeOverlay match,
  Color accent,
) {
  final condition = match.outcome.condition;
  final description = switch (condition) {
    GameOutcomeConditionView.conquest => l10n.gameOutcomeEliminationMetric,
    GameOutcomeConditionView.resignation =>
      l10n.gameOutcomeConditionResignation,
    GameOutcomeConditionView.cultural => l10n.gameOutcomeExhibition,
    _ => throw StateError('Unexpected outcome condition: $condition'),
  };
  final winner = match.outcome.winnerPlayerId;
  final progress = match.progress;
  return [
    _OutcomeMetric(
      accent: accent,
      label: l10n.gameOutcomeConditionMetric,
      value: description,
    ),
    // Cultural totals are private to the actor even after the match ends.
    if (condition == GameOutcomeConditionView.cultural &&
        winner != null &&
        winner == match.actorPlayerId &&
        progress != null)
      ..._culturalMetrics(l10n, progress, accent),
  ];
}

List<Widget> _dominationMetrics(
  AonwLocalizations l10n,
  MatchOutcomeOverlay match,
  Color accent,
) {
  final progress = match.progress;
  if (progress == null) return const [];
  final entry = progress.domination
      .where((entry) => entry.playerId == match.outcome.winnerPlayerId)
      .firstOrNull;
  if (entry == null) return const [];
  final control = progress.dominationRequiredControlPercent;
  return [
    _OutcomeMetric(
      accent: accent,
      label: l10n.gameOutcomeMapControlMetric,
      value: '${entry.controlledPassableHexes}/${entry.totalPassableHexes}',
      fraction: _ratio(entry.controlledPassableHexes, entry.totalPassableHexes),
    ),
    _OutcomeMetric(
      accent: accent,
      label: l10n.gameOutcomeHoldMetric,
      value: l10n.gameOutcomeTurnsValue(
        entry.holdTurns,
        progress.dominationRequiredHoldTurns,
      ),
      fraction: _ratio(entry.holdTurns, progress.dominationRequiredHoldTurns),
    ),
    _OutcomeMetric(
      accent: accent,
      label: l10n.gameOutcomeThresholdMetric,
      value: '$control%',
      fraction: control / 100,
    ),
  ];
}

List<Widget> _culturalMetrics(
  AonwLocalizations l10n,
  PlayerVictoryView progress,
  Color accent,
) {
  final artifacts = progress.ownCultural.uniqueStoredArtifacts;
  final turns = progress.ownCultural.holdTurns;
  return [
    _OutcomeMetric(
      accent: accent,
      label: l10n.resourceText('artifacts'),
      value: '$artifacts/${progress.culturalRequiredArtifacts}',
      fraction: _ratio(artifacts, progress.culturalRequiredArtifacts),
    ),
    _OutcomeMetric(
      accent: accent,
      label: l10n.gameOutcomeHoldMetric,
      value: l10n.gameOutcomeTurnsValue(
        turns,
        progress.culturalRequiredHoldTurns,
      ),
      fraction: _ratio(turns, progress.culturalRequiredHoldTurns),
    ),
  ];
}

double? _ratio(int value, int target) => target > 0 ? value / target : null;

List<Widget> _scoreMetrics(MatchOutcomeOverlay match, Color accent) {
  final scores = match.outcome.scoreByPlayerId.entries.toList()
    ..sort((left, right) {
      final order = right.value.compareTo(left.value);
      return order == 0 ? left.key.compareTo(right.key) : order;
    });
  if (scores.isEmpty) return const [];
  final maximum = scores.first.value;
  return [
    for (final score in scores)
      _OutcomeMetric(
        accent: accent,
        key: ValueKey(('outcome-score', score.key)),
        label: match._name(score.key),
        value: score.value.toString(),
        fraction: score.value >= 0 ? _ratio(score.value, maximum) : null,
      ),
  ];
}

final class _OutcomeMetric extends StatelessWidget {
  const _OutcomeMetric({
    required this.label,
    required this.value,
    required this.accent,
    this.fraction,
    super.key,
  });

  final Color accent;
  final String label;
  final String value;
  final double? fraction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AonwTextStyles.bodySmall.copyWith(
                  color: AonwColorTokens.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AonwTextStyles.bodyStrong,
              ),
            ),
          ],
        ),
        if (fraction case final amount?) ...[
          const SizedBox(height: 5),
          _bar(amount),
        ],
      ],
    ),
  );

  Widget _bar(double amount) => SizedBox(
    height: 5,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: ColoredBox(
        color: AonwColorTokens.surfaceDeep.withAlpha(155),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: amount.clamp(0, 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: accent.withAlpha(220),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
}
