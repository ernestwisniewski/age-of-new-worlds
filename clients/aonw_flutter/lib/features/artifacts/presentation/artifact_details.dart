import 'package:flutter/material.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_toolbar_icon.dart';
import '../../../l10n/l10n.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/artifact_view.dart';
import 'artifact_copy.dart';
import 'artifact_icon.dart';

/// Shared by the map popover and the unit carrying or excavating the artifact.
final class ArtifactDetails extends StatelessWidget {
  const ArtifactDetails({
    required this.artifact,
    required this.player,
    this.showName = true,
    super.key,
  });

  final WorldArtifactView artifact;
  final PlayerMapView player;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final copy = ArtifactCopy.of(context);
    final l10n = context.aonwL10n;
    final kind = artifact.kind;
    return Column(
      key: ValueKey(('artifact-details', artifact.id)),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            ArtifactIcon(kind: kind, size: 40),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showName)
                    Text(
                      copy.artifactName(kind),
                      style: AonwTextStyles.cardTitle,
                    ),
                  Text(
                    copy.location(artifact.location, player),
                    style: AonwTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        Text(l10n.artifactDescription(kind.name), style: AonwTextStyles.body),
        _steps(copy),
        _section(
          copy.text(ArtifactText.bonus),
          l10n.artifactStorageBonus(kind.name),
        ),
        if (player.victory.culturalEnabled) _heritage(l10n, copy),
      ],
    );
  }

  Widget _steps(ArtifactCopy copy) {
    final selected = switch (artifact.location) {
      MapArtifactLocationView() ||
      ExcavationArtifactLocationView() => ArtifactText.excavateStep,
      CarriedArtifactLocationView() => ArtifactText.carryStep,
      StoredArtifactLocationView() => ArtifactText.storeStep,
    };
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: [
        for (final (step, icon) in const [
          (ArtifactText.excavateStep, AonwToolbarIconData.shovel),
          (ArtifactText.carryStep, AonwToolbarIconData.move),
          (ArtifactText.storeStep, AonwToolbarIconData.storeArtifact),
        ])
          _Step(icon: icon, label: copy.text(step), active: selected == step),
      ],
    );
  }

  Widget _heritage(AonwLocalizations l10n, ArtifactCopy copy) {
    final victory = player.victory;
    final own = victory.ownCultural;
    final count =
        '${own.uniqueStoredArtifacts}/${victory.culturalRequiredArtifacts}';
    final turns = l10n.gameOutcomeTurnsValue(
      own.holdTurns,
      victory.culturalRequiredHoldTurns,
    );
    return _section(
      l10n.gameOutcomeExhibition,
      '${copy.text(ArtifactText.distinct)}  $count\n${l10n.gameOutcomeHoldMetric}  $turns',
    );
  }

  Widget _section(String title, String value) => DecoratedBox(
    decoration: BoxDecoration(
      color: AonwColorTokens.chipSurfaceDim,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(color: AonwColorTokens.brand.withAlpha(70)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(title, style: AonwTextStyles.sectionHeader),
          Text(value, style: AonwTextStyles.bodyStrong),
        ],
      ),
    ),
  );
}

final class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.active});

  final AonwToolbarIconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? AonwColorTokens.brandLight
        : AonwColorTokens.textMuted;
    return Semantics(
      selected: active,
      child: Container(
        decoration: BoxDecoration(
          color: active
              ? AonwColorTokens.brand.withAlpha(28)
              : AonwColorTokens.chipSurface,
          border: Border.all(color: color.withAlpha(active ? 150 : 40)),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            AonwToolbarIcon(icon, color: color, size: 14),
            Flexible(
              child: Text(
                label,
                style: AonwTextStyles.bodySmall.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
