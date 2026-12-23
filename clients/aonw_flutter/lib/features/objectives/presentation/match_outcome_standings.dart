part of 'match_outcome_overlay.dart';

List<Widget> _scoreMetrics(AonwLocalizations l10n, MatchOutcomeOverlay match) {
  final scores = match.outcome.scoreByPlayerId.entries.toList()
    ..sort((left, right) {
      final order = right.value.compareTo(left.value);
      return order == 0 ? left.key.compareTo(right.key) : order;
    });
  if (scores.isEmpty) return const [];
  final rows = <Widget>[];
  var rank = 1;
  for (final (index, score) in scores.indexed) {
    // Equal scores share a place. Only the engine declares a winner.
    if (index > 0 && scores[index - 1].value != score.value) rank = index + 1;
    rows.add(
      _Standing(
        key: ValueKey(('outcome-score', score.key)),
        rank: rank,
        name: match._name(l10n, score.key),
        score: score.value,
        fraction: score.value >= 0
            ? _ratio(score.value, scores.first.value)
            : null,
        colorValue: match.playerColors[score.key],
        own: score.key == match.actorPlayerId,
        winner: score.key == match.outcome.winnerPlayerId,
      ),
    );
  }
  return rows;
}

final class _Standing extends StatelessWidget {
  const _Standing({
    required this.rank,
    required this.name,
    required this.score,
    required this.fraction,
    required this.colorValue,
    required this.own,
    required this.winner,
    super.key,
  });

  final int rank;
  final String name;
  final int score;
  final double? fraction;
  final int? colorValue;
  final bool own;
  final bool winner;

  @override
  Widget build(BuildContext context) {
    final accent = winner
        ? AonwColorTokens.brand
        : AonwColorTokens.scienceAccent;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: own
              ? accent.withAlpha(22)
              : AonwColorTokens.background.withAlpha(120),
          borderRadius: BorderRadius.circular(AonwRadii.panel),
          border: Border.all(color: accent.withAlpha(own ? 135 : 38)),
        ),
        child: Column(
          spacing: 7,
          children: [
            Row(
              spacing: 9,
              children: [
                Text('$rank.', style: AonwTextStyles.bodyStrong),
                if (colorValue case final color?) _swatch(color),
                Expanded(child: _player(context)),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    '$score',
                    style: AonwTextStyles.bodyStrong.copyWith(
                      color: winner
                          ? AonwColorTokens.brandLight
                          : AonwColorTokens.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            if (fraction case final amount?)
              _OutcomeBar(amount: amount, accent: accent),
          ],
        ),
      ),
    );
  }

  Widget _player(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 3,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (winner)
        Semantics(
          label: context.aonwL10n.gameOutcomeWinnerMetric,
          child: const AonwToolbarIcon(
            AonwToolbarIconData.flag,
            size: 15,
            color: AonwColorTokens.brand,
          ),
        ),
      Text(name, style: AonwTextStyles.bodyStrong),
      if (own)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AonwColorTokens.brand.withAlpha(30),
            borderRadius: BorderRadius.circular(AonwRadii.pill),
          ),
          child: Text(
            context.aonwL10n.multiplayerCurrentPlayer,
            style: AonwTextStyles.bodySmall.copyWith(
              color: AonwColorTokens.brandLight,
            ),
          ),
        ),
    ],
  );

  Widget _swatch(int value) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Color(value),
      border: Border.all(color: AonwColorTokens.textMuted.withAlpha(160)),
    ),
  );
}
