import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/aonw_dialog_field.dart';
import '../../../design_system/aonw_tokens.dart';
import '../../../design_system/widgets/aonw_progress_indicator.dart';
import '../../../design_system/widgets/aonw_toolbar_button.dart';
import '../../../l10n/l10n.dart';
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
    this.showMapActions = true,
    this.showTradeActions = true,
    super.key,
  });

  final ArtifactState state;
  final PlayerMapView player;
  final MapHexCoordinate coordinate;
  final VisibleUnitView? unit;
  final CityView? city;
  final ValueChanged<ArtifactActionView> onAction;
  final bool enabled;
  final bool showMapActions;
  final bool showTradeActions;

  static List<Widget> toolbarActions(
    BuildContext context, {
    required ArtifactState state,
    required PlayerMapView player,
    required MapHexCoordinate coordinate,
    required VisibleUnitView? unit,
    required CityView? city,
    required ValueChanged<ArtifactActionView> onAction,
    required bool enabled,
  }) =>
      ArtifactPanel(
        state: state,
        player: player,
        coordinate: coordinate,
        unit: unit,
        city: city,
        onAction: onAction,
      )._mapActions(
        ArtifactCopy.of(context),
        enabled && !state.commandPending,
        compact: true,
      );

  @override
  Widget build(BuildContext context) {
    final copy = ArtifactCopy.of(context);
    final artifacts = player.artifactsAt(coordinate).toList(growable: false);
    final acceptsInput = enabled && !state.commandPending;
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
            ..._artifactRows(copy, artifacts),
            if (showMapActions) ..._mapActions(copy, acceptsInput),
            if (showTradeActions)
              for (final artifact in artifacts.where(_canOffer))
                _ArtifactTradeEditor(
                  key: ValueKey(('artifact-trade', artifact.id)),
                  artifact: artifact,
                  counterpartPlayerIds: player.diplomaticCounterpartPlayerIds,
                  playerNames: _playerNames,
                  enabled: acceptsInput,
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

  bool _canOffer(WorldArtifactView artifact) {
    final location = artifact.location;
    return location is StoredArtifactLocationView &&
        location.cityId == city?.id &&
        city?.ownedDetails != null &&
        player.controlledCityById(location.cityId)?.center == coordinate;
  }

  bool get _hasCarriedArtifact {
    final carrier = unit;
    final id = carrier?.carriedArtifactId;
    if (carrier == null || id == null) return false;
    final location = player.artifactById(id)?.location;
    return location is CarriedArtifactLocationView &&
        location.unitId == carrier.id &&
        carrier.coordinate == coordinate &&
        city?.center == coordinate;
  }

  List<Widget> _mapActions(
    ArtifactCopy copy,
    bool enabled, {
    bool compact = false,
  }) => [
    if (unit != null &&
        unit!.coordinate == coordinate &&
        player
            .artifactsAt(coordinate)
            .any((artifact) => artifact.location is MapArtifactLocationView))
      _excavationButton(copy, enabled, unit!, compact: compact),
    if (_hasCarriedArtifact && city?.ownedDetails != null)
      _storageButton(copy, enabled, unit!, compact: compact),
  ];

  Iterable<Widget> _artifactRows(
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
    VisibleUnitView unit, {
    bool compact = false,
  }) => compact
      ? AonwToolbarButton(
          key: const ValueKey('start-artifact-excavation'),
          label: copy.excavateLabel,
          onPressed: enabled && unit.canExcavateArtifact
              ? () =>
                    onAction(StartArtifactExcavationActionView(unitId: unit.id))
              : null,
          icon: AonwToolbarIconData.shovel,
          color: const Color(0xFFA78BFA),
          prominent: enabled && unit.canExcavateArtifact,
          tooltip: copy.text(ArtifactText.startExcavation),
        )
      : OutlinedButton.icon(
          key: const ValueKey('start-artifact-excavation'),
          onPressed: enabled && unit.canExcavateArtifact
              ? () =>
                    onAction(StartArtifactExcavationActionView(unitId: unit.id))
              : null,
          icon: const Icon(Icons.architecture),
          label: Text(copy.text(ArtifactText.startExcavation)),
        );

  Widget _storageButton(
    ArtifactCopy copy,
    bool enabled,
    VisibleUnitView unit, {
    bool compact = false,
  }) => compact
      ? AonwToolbarButton(
          key: const ValueKey('store-artifact-in-city'),
          label: copy.storeLabel,
          onPressed: enabled && unit.canStoreArtifact
              ? () => onAction(
                  StoreArtifactInCityActionView(
                    unitId: unit.id,
                    cityId: city!.id,
                  ),
                )
              : null,
          icon: AonwToolbarIconData.artifact,
          color: const Color(0xFFA78BFA),
          prominent: enabled && unit.canStoreArtifact,
          tooltip: copy.text(ArtifactText.storeInCity),
        )
      : OutlinedButton.icon(
          key: const ValueKey('store-artifact-in-city'),
          onPressed: enabled && unit.canStoreArtifact
              ? () => onAction(
                  StoreArtifactInCityActionView(
                    unitId: unit.id,
                    cityId: city!.id,
                  ),
                )
              : null,
          icon: const Icon(Icons.inventory_2),
          label: Text(copy.text(ArtifactText.storeInCity)),
        );
}
