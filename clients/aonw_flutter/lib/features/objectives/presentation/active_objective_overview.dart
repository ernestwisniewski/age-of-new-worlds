part of 'active_objective_row.dart';

/// The summary follows the first suggestion selected by the read model.
/// Its phase describes the task, independently of the player's current era.
final class ActiveObjectiveOverview extends StatelessWidget {
  const ActiveObjectiveOverview({required this.objective, super.key});

  final ActiveObjective objective;

  @override
  Widget build(BuildContext context) {
    final text = context.aonwL10n;
    final style = _styles[objective.task]!;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: style.color.withAlpha(88)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            _ObjectiveIcon(style: style, overview: true),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _status(text),
                    style: AonwTextStyles.toolbarLabel.copyWith(
                      color: style.color,
                      fontSize: 8,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    text.objectiveOverviewTitleLabel(style.title(text)),
                    style: _objectiveTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text.objectiveOverviewProgressLabel(objective.progress),
                    style: _caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _status(AonwLocalizations l) => switch (objective.task) {
    ObjectiveTask.holdDomination => l.objectiveOverviewDominationHoldLabel,
    ObjectiveTask.breakDominationHold =>
      l.objectiveOverviewDominationThreatLabel,
    ObjectiveTask.holdScoreLead => l.objectiveOverviewScoreProtectLabel,
    ObjectiveTask.overtakeScoreLeader => l.objectiveOverviewScoreCatchUpLabel,
    ObjectiveTask.secureMapObjective ||
    ObjectiveTask.breakMapObjectiveHold => l.objectiveOverviewStrategicLabel,
    _ => l.objectiveOverviewGuidanceLabel,
  };
}

final _caption = AonwTextStyles.toolbarLabel.copyWith(
  color: AonwColorTokens.textMuted,
  fontSize: 8,
);

final _objectiveTitle = AonwTextStyles.bodySmall.copyWith(
  color: AonwColorTokens.textPrimary,
  fontWeight: FontWeight.w800,
);

final class _ObjectiveIcon extends StatelessWidget {
  const _ObjectiveIcon({required this.style, this.overview = false});

  final _Style style;
  final bool overview;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: style.color.withAlpha(overview ? 22 : 26),
      border: Border.all(color: style.color.withAlpha(overview ? 84 : 92)),
      borderRadius: BorderRadius.circular(overview ? 12 : AonwRadii.panel),
    ),
    child: SizedBox.square(
      dimension: overview ? 32 : 30,
      child: Center(
        child: AonwToolbarIcon(
          style.icon,
          size: overview ? 16 : 18,
          color: style.color,
        ),
      ),
    ),
  );
}
