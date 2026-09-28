import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../artifacts/presentation/artifact_copy.dart';
import '../../../artifacts/presentation/artifact_icon.dart';
import '../../application/hex_inspection_state.dart';
import '../../read_model/player_map_view.dart';

/// Presents only the selected object from the recipient's disclosed snapshot.
final class HexObjectInspectionContent extends StatelessWidget {
  const HexObjectInspectionContent({
    required this.state,
    required this.player,
    super.key,
  });

  final HexObjectInspectionState state;
  final PlayerMapView player;

  static String title(AonwLocalizations l10n, HexObjectInspectionState state) =>
      switch (state) {
        FieldImprovementInspectionReady(:final improvement) =>
          l10n.presentationName(improvement.improvement.name),
        ArtifactInspectionReady(:final artifact) => l10n.artifactName(
          artifact.kind.name,
        ),
        ObjectiveInspectionReady(:final objective) => l10n.objectiveType(
          objective.type.name,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.aonwL10n;
    return Column(
      key: const ValueKey('hex-object-inspection-content'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: switch (state) {
        FieldImprovementInspectionReady(:final coordinate) => [
          Text(l10n.hexInspectionText('alreadyImproved')),
          Text(l10n.hexLabel(coordinate.col, coordinate.row)),
        ],
        ArtifactInspectionReady(:final artifact) => [
          ArtifactIcon(kind: artifact.kind),
          Text(ArtifactCopy.of(context).location(artifact.location, player)),
        ],
        ObjectiveInspectionReady(:final objective) => [
          Text(l10n.hexInspectionText('objective')),
          Text(
            l10n.objectiveDetails(
              objective.coordinate.col,
              objective.coordinate.row,
              objective.requiredHoldTurns,
              objective.victoryPoints,
              objective.goldPerTurn,
            ),
          ),
        ],
      },
    );
  }
}
