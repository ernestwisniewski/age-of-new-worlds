import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/victory_guidance_view.dart';

/// Formats engine-owned goals and counts. It never evaluates a victory rule.
final class VictoryGuidanceCard extends StatelessWidget {
  const VictoryGuidanceCard({
    required this.guidance,
    required this.playerNames,
    super.key,
  });
  final VictoryGuidanceView guidance;
  final Map<String, String> playerNames;

  @override
  Widget build(BuildContext context) {
    if (guidance.goal == VictoryGoalView.none && guidance.threat == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.aonwL10n;
    return Card.outlined(
      key: const ValueKey('victory-guidance'),
      child: Padding(
        padding: const EdgeInsets.all(AonwSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (guidance.goal != VictoryGoalView.none) ...[
              Text(
                l10n.victoryGuidanceText('goal'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(
                l10n.victoryGuidanceGoal(
                  guidance.goal.name,
                  guidance.remaining,
                ),
              ),
            ],
            if (guidance.threat case final threat?) ...[
              const SizedBox(height: AonwSpacing.sm),
              Text(
                l10n.victoryGuidanceText('threat'),
                style: TextStyle(color: _color(threat.level)),
              ),
              Text(
                l10n.victoryGuidanceThreat(
                  threat.level.name,
                  playerNames[threat.playerId] ?? l10n.undisclosedParticipant,
                  threat.missingControlHexes,
                  threat.remainingHoldTurns,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _color(DominationThreatLevelView level) => switch (level) {
    DominationThreatLevelView.imminent => AonwColorTokens.danger,
    DominationThreatLevelView.holding => AonwColorTokens.warning,
    DominationThreatLevelView.approaching => AonwColorTokens.info,
  };
}
