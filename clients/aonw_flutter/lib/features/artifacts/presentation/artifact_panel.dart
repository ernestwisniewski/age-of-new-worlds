import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../application/artifact_state.dart';
import '../read_model/artifact_view.dart';
import 'artifact_copy.dart';
import 'artifact_icon.dart';

part 'artifact_trade_editor.dart';

final class ArtifactPanel extends StatelessWidget {
  const ArtifactPanel({
    required this.state,
    required this.player,
    required this.coordinate,
    required this.unit,
    required this.city,
    required this.onAction,
    this.enabled = true,
    super.key,
  });

  final ArtifactState state;
  final PlayerMapView player;
  final MapHexCoordinate coordinate;
  final VisibleUnitView? unit;
  final CityView? city;
  final ValueChanged<ArtifactActionView> onAction;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final copy = ArtifactCopy.of(context);
    final artifacts = player.artifactsAt(coordinate).toList(growable: false);
    final acceptsInput = enabled && !state.commandPending;
    final mapArtifact = artifacts
        .where((artifact) => artifact.location is MapArtifactLocationView)
        .firstOrNull;
    final storedArtifacts = artifacts
        .where((artifact) => artifact.location is StoredArtifactLocationView)
        .toList(growable: false);
    if (artifacts.isEmpty && state.failure == null) {
      return const SizedBox.shrink();
    }
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: const EdgeInsets.only(top: AonwSpacing.md),
        child: Column(
          key: const ValueKey('artifact-panel'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AonwSpacing.sm,
          children: [
            Text(
              copy.text(ArtifactText.title),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            ..._artifactRows(context, copy, artifacts),
            if (mapArtifact != null && unit != null)
              _excavationButton(copy, acceptsInput, unit!),
            if (_hasCarriedArtifact && city?.ownedDetails != null)
              _storageButton(copy, acceptsInput, unit!),
            for (final artifact in storedArtifacts)
              _ArtifactTradeEditor(
                key: ValueKey(('artifact-trade', artifact.id)),
                artifact: artifact,
                counterpartPlayerIds: player.diplomaticCounterpartPlayerIds,
                playerNames: _playerNames,
                enabled: acceptsInput && city?.ownedDetails != null,
                onAction: onAction,
              ),
            if (state.commandPending)
              AonwProgressIndicator(
                semanticLabel: copy.text(ArtifactText.executing),
                compact: true,
              ),
            if (state.failure case final failure?)
              Text(
                copy.failure(failure),
                key: const ValueKey('artifact-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }

  Map<String, String> get _playerNames => {
    for (final participant in player.participants)
      participant.id: participant.name,
  };

  bool get _hasCarriedArtifact {
    final id = unit?.carriedArtifactId;
    return id != null && player.artifactById(id) != null;
  }

  Iterable<Widget> _artifactRows(
    BuildContext context,
    ArtifactCopy copy,
    List<WorldArtifactView> artifacts,
  ) => [
    for (final artifact in artifacts)
      Semantics(
        label: copy.artifactName(artifact.kind),
        value: copy.location(artifact.location, player),
        excludeSemantics: true,
        child: Row(
          children: [
            ArtifactIcon(kind: artifact.kind),
            const SizedBox(width: AonwSpacing.sm),
            Expanded(
              child: Text(
                '${copy.artifactName(artifact.kind)} · '
                '${copy.location(artifact.location, player)}',
              ),
            ),
          ],
        ),
      ),
  ];

  Widget _excavationButton(
    ArtifactCopy copy,
    bool enabled,
    VisibleUnitView unit,
  ) => OutlinedButton.icon(
    key: const ValueKey('start-artifact-excavation'),
    onPressed: enabled && unit.canExcavateArtifact
        ? () => onAction(StartArtifactExcavationActionView(unitId: unit.id))
        : null,
    icon: const Icon(Icons.architecture),
    label: Text(copy.text(ArtifactText.startExcavation)),
  );

  Widget _storageButton(
    ArtifactCopy copy,
    bool enabled,
    VisibleUnitView unit,
  ) => OutlinedButton.icon(
    key: const ValueKey('store-artifact-in-city'),
    onPressed: enabled && unit.canStoreArtifact
        ? () => onAction(
            StoreArtifactInCityActionView(unitId: unit.id, cityId: city!.id),
          )
        : null,
    icon: const Icon(Icons.inventory_2),
    label: Text(copy.text(ArtifactText.storeInCity)),
  );
}
