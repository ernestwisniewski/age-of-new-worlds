part of 'map_selection_overlay.dart';

final class _SelectionFeatureControls extends StatelessWidget {
  const _SelectionFeatureControls({
    required this.coordinate,
    required this.interaction,
    required this.readOnly,
    required this.unit,
    required this.city,
    required this.player,
    required this.objectives,
    required this.onConfirmCombat,
    required this.onCityConquestAction,
    required this.onToggleCityFoundingHex,
    required this.onConfirmCityFounding,
    required this.onCancelCityFounding,
    required this.onStartCityManagement,
    required this.onCancelCityManagement,
    required this.onOpenProduction,
    required this.onInspectCityStructure,
    required this.onArtifactAction,
  });

  final MapHexCoordinate coordinate;
  final bool readOnly;
  final MapInteractionState interaction;
  final VisibleUnitView? unit;
  final CityView? city;
  final PlayerMapView player;
  final List<MapObjectiveView> objectives;
  final VoidCallback onConfirmCombat;
  final ValueChanged<CityConquestActionView> onCityConquestAction;
  final ValueChanged<MapHexCoordinate> onToggleCityFoundingHex;
  final VoidCallback onConfirmCityFounding;
  final VoidCallback onCancelCityFounding;
  final ValueChanged<CityManagementMode> onStartCityManagement;
  final VoidCallback onCancelCityManagement;
  final VoidCallback onOpenProduction;
  final ValueChanged<ProductionTargetView> onInspectCityStructure;
  final ValueChanged<ArtifactActionView> onArtifactAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _combatPanel(),
      _cityPanel(),
      _productionPanel(context),
      _artifactPanel(),
      _MovementFeedback(interaction: interaction),
    ],
  );

  Widget _combatPanel() {
    final combat = interaction.combat;
    if (combat == null) return const SizedBox.shrink();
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
      showFoundingActions: false,
      state: state,
      city: city,
      artifacts: player.artifacts,
      objectives: objectives,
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

  Widget _productionPanel(BuildContext context) {
    final production = interaction.production;
    if (production == null || interaction.city?.managementMode != null) {
      return const SizedBox.shrink();
    }
    return AonwButton(
      key: const ValueKey('open-production'),
      onPressed: production.commandPending ? null : onOpenProduction,
      icon: const Icon(Icons.construction),
      label: ProductionCopy.of(context).text(ProductionText.title),
    );
  }

  Widget _artifactPanel() {
    final artifact = interaction.artifact;
    if (artifact == null || interaction.city?.managementMode != null) {
      return const SizedBox.shrink();
    }
    return ArtifactPanel(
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
