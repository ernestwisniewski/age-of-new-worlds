part of 'map_selection_overlay.dart';

final class _SelectionFeatureControls extends StatelessWidget {
  const _SelectionFeatureControls({
    required this.coordinate,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.city,
    required this.scene,
    required this.onConfirmCombat,
    required this.onCityConquestAction,
    required this.onToggleCityFoundingHex,
    required this.onConfirmCityFounding,
    required this.onCancelCityFounding,
    required this.onStartCityManagement,
    required this.onCancelCityManagement,
    required this.onInspectCityStructure,
    required this.onArtifactAction,
    required this.cityPanelController,
  });

  final MapHexCoordinate coordinate;
  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final CityView? city;
  final MapScene scene;
  PlayerMapView get player => scene.player;
  final VoidCallback onConfirmCombat;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final ValueChanged<MapHexCoordinate> onToggleCityFoundingHex;
  final VoidCallback onConfirmCityFounding;
  final VoidCallback onCancelCityFounding;
  final ValueChanged<CityManagementMode> onStartCityManagement;
  final VoidCallback onCancelCityManagement;
  final ValueChanged<ProductionTargetView> onInspectCityStructure;
  final ValueChanged<ArtifactActionView> onArtifactAction;
  final CityPanelController cityPanelController;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _combatPanel(),
      _cityPanel(),
      _artifactPanel(),
      _MovementFeedback(interaction: interaction, player: player),
    ],
  );

  Widget _combatPanel() {
    final combat = interaction.combat;
    if (combat == null) return const SizedBox.shrink();
    if (interaction.attackTargeting != null &&
        combat.preview != null &&
        combat.lastExecution == null) {
      return const SizedBox.shrink();
    }
    return CombatPanel(
      showConfirmation: false,
      state: combat,
      onConfirm: onConfirmCombat,
      onCityConquestAction: onCityConquestAction,
    );
  }

  Widget _cityPanel() {
    final state = interaction.city;
    if (state == null) return const SizedBox.shrink();
    final coreCityId = state.inspection?.economy.cohesion.coreCityId;
    return CityPanel(
      controller: cityPanelController,
      showInspectionActions: false,
      showManagementActions: false,
      showFoundingActions: false,
      state: state,
      city: city,
      artifacts: player.artifacts,
      objectives: scene.map.objectives,
      foundingTerrainAt: (hex) => scene.knownTileAt(hex)?.displayTerrain,
      objectiveProgress: player.victory.mapObjectives,
      playerNames: {
        for (final participant in player.participants)
          participant.id: participant.name,
      },
      owner: player.participants
          .where((participant) => participant.id == city?.ownerPlayerId)
          .firstOrNull,
      coreCityName: coreCityId == null
          ? null
          : player.cityById(coreCityId)?.name,
      productionOptions: interaction.production?.loading == true
          ? null
          : interaction.production?.options,
      onInspectStructure: onInspectCityStructure,
      onToggleFoundingHex: onToggleCityFoundingHex,
      onConfirmFounding: onConfirmCityFounding,
      onCancelFounding: onCancelCityFounding,
      onStartManagement: onStartCityManagement,
      onCancelManagement: onCancelCityManagement,
      enabled:
          !readOnly &&
          !(interaction.production?.commandPending ?? false) &&
          !(interaction.artifact?.commandPending ?? false),
    );
  }

  Widget _artifactPanel() {
    final artifact = interaction.artifact;
    if (artifact == null || interaction.city?.managementMode != null) {
      return const SizedBox.shrink();
    }
    return ArtifactPanel(
      showMapActions: false,
      showTradeActions: !readOnly,
      state: artifact,
      player: player,
      coordinate: coordinate,
      unit: unit,
      city: city,
      enabled:
          !readOnly &&
          !interaction.movementPending &&
          !(interaction.city?.commandPending ?? false) &&
          !(interaction.production?.commandPending ?? false) &&
          !(interaction.worker?.commandPending ?? false) &&
          !(interaction.actionDeck?.commandPending ?? false) &&
          !(interaction.unitLogistics?.commandPending ?? false),
      onAction: onArtifactAction,
    );
  }
}
