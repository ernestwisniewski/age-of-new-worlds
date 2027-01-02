part of 'map_presentation_controller.dart';

/// Presentation inspection intents share the coordinator's recipient and
/// lifecycle checks; these adapters never issue gameplay commands.
extension MapPresentationInspections on MapPresentationController {
  void inspectUnitStack(MapHexCoordinate coordinate) =>
      _coordinator.inspectUnitStack(coordinate);

  void inspectSelectedUnit(String unitId) {
    final ready = state;
    if (ready is! GameSessionReady ||
        ready.interaction.selectedUnitId != unitId) {
      return;
    }
    // While plotting a move the selected hex is the destination.
    final unit = ready.recipient.controlledUnitById(unitId);
    if (unit != null) _coordinator.inspectUnit(unit.coordinate, unit.id);
  }

  void inspectMapCoordinate(MapHexCoordinate coordinate) =>
      _coordinator.inspectMapCoordinate(coordinate);

  void inspectHex(MapHexCoordinate coordinate) =>
      _coordinator.inspectHex(coordinate);

  void inspectFieldImprovement(MapHexCoordinate coordinate) =>
      _coordinator.inspectFieldImprovement(coordinate);

  void inspectArtifact(MapHexCoordinate coordinate, String artifactId) =>
      _coordinator.inspectArtifact(coordinate, artifactId);

  void inspectObjective(MapHexCoordinate coordinate, String objectiveId) =>
      _coordinator.inspectObjective(coordinate, objectiveId);

  void inspectActivity({
    ActivityCategoryView? category,
    bool earlier = false,
  }) => _coordinator.inspectActivity(category: category, earlier: earlier);
  void closeActivity() => _coordinator.closeActivity();

  Future<ActivityHistoryView?> latestActivityForNotifications() =>
      _coordinator.latestActivityForNotifications();

  // A route preview temporarily removes the HUD. Keep acknowledgements and
  // observe repairs even while its notification host is absent.
  void _observeRoadDamage(GameSessionState state) {
    if (state is GameSessionReady && !readOnly) {
      roadDamageInbox.observe(
        clientSessionIdentity?.instance ?? this,
        state.recipient,
      );
    }
  }

  bool canPlanRepairs(GameSessionReady expected) =>
      _coordinator.canPlanRepairs(expected);

  Future<WorkerRoadSearch?> findRoadRepairs(
    GameSessionReady expected,
    bool Function() active,
    WorkerRoadSearch? previous,
  ) => _coordinator.findRoadRepairs(expected, active, previous);

  Future<bool> previewRoadRepair(
    GameSessionReady expected,
    WorkerRoadChoice choice,
  ) => _coordinator.previewRoadRepair(expected, choice);

  void inspectEmpire() => _coordinator.inspectEmpire();
  void closeEmpireOverview() => _coordinator.closeEmpireOverview();
  bool get canFollowEmpireAdvice => _coordinator.canFollowEmpireAdvice;

  void inspectStabilityBuildings(String cityId) => _interactionAudio.perform(
    MapInteractionAudioAction.selectCity,
    () => _coordinator.inspectStabilityBuildings(cityId),
  );

  void closeHexInspection() => _coordinator.closeHexInspection();

  void inspectDiplomacyHistory(String counterpart, {bool earlier = false}) =>
      _coordinator.inspectDiplomacyHistory(counterpart, earlier: earlier);
  void closeDiplomacyHistory() => _coordinator.closeDiplomacyHistory();
  void inspectResourceTradeOffers(String counterpart) =>
      _coordinator.inspectResourceTradeOffers(counterpart);
  void closeResourceTradeOffers() => _coordinator.closeResourceTradeOffers();
}
