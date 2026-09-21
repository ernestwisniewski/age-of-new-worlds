import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_victory_view.dart';

final class ObjectiveCard extends StatelessWidget {
  const ObjectiveCard({
    required this.objective,
    required this.progress,
    required this.playerNames,
    super.key,
  });

  final MapObjectiveView objective;
  final MapObjectiveProgressView? progress;
  final Map<String, String> playerNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    final controllerName = playerNames[progress?.controllerPlayerId];
    return Card.outlined(
      key: ValueKey(('objective', objective.id)),
      child: ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: Text(l10n.objectiveType(objective.type.name)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.objectiveDetails(
                objective.coordinate.col,
                objective.coordinate.row,
                objective.requiredHoldTurns,
                objective.victoryPoints,
                objective.goldPerTurn,
              ),
            ),
            if (progress case final current?)
              Padding(
                padding: const EdgeInsets.only(top: AonwSpacing.xs),
                child: Text(switch (current.status) {
                  MapObjectiveStatusView.unknown =>
                    l10n.objectiveControlUnknown,
                  MapObjectiveStatusView.neutral => l10n.objectiveStatus(
                    'neutral',
                  ),
                  MapObjectiveStatusView.contested => l10n.objectiveStatus(
                    'contested',
                  ),
                  MapObjectiveStatusView.holding ||
                  MapObjectiveStatusView.completed =>
                    '${l10n.objectiveStatus(current.status.name)}\n${l10n.objectiveControlProgress(controllerName ?? l10n.objectiveControllerUndisclosed, current.holdTurns, objective.requiredHoldTurns)}',
                }, key: ValueKey(('objective-progress', objective.id))),
              ),
          ],
        ),
      ),
    );
  }
}
