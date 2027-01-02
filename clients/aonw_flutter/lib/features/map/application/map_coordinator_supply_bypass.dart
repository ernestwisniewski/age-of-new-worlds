part of 'map_coordinator.dart';

typedef SupplyBypassChoice = WorkerRoadChoice;
typedef SupplyBypassResult = WorkerRoadSearch;
typedef WorkerRoadChoice = ({VisibleUnitView worker, RoadPlanView plan});
typedef WorkerRoadSearch = ({
  int available,
  int? next,
  List<WorkerRoadChoice> choices,
});

// Workers have their own authoritative options query. Bound the number of
// round trips per search and never run them concurrently on the same session.
const _workerSearchLimit = 8;

extension MapCoordinatorSupplyBypass on MapCoordinator {
  Future<SupplyBypassResult?> findSupplyBypasses(
    GameSessionReady expected,
    bool Function() active,
    SupplyBypassResult? previous,
  ) async {
    if (!_currentReport(expected)) return null;
    final player = expected.recipient;
    final workers = _availableWorkers(player);
    final map = expected.interaction.actionDeck!.options!.supplyMap!;
    return _searchRoads(
      expected,
      () => active() && _currentReport(expected),
      previous,
      _nearbyWorkers(player, map, workers),
      workers.length,
      repairs: false,
    );
  }

  Future<WorkerRoadSearch?> _searchRoads(
    GameSessionReady expected,
    bool Function() active,
    WorkerRoadSearch? previous,
    List<VisibleUnitView> workers,
    int available, {
    required bool repairs,
  }) async {
    final generation = _interactionGeneration;
    bool current() => active() && _interactionGeneration == generation;
    if (!current()) return null;
    final player = expected.recipient;
    final offset = previous?.next ?? 0;
    final choices = <WorkerRoadChoice>[...?previous?.choices];
    try {
      for (final worker in workers.skip(offset).take(_workerSearchLimit)) {
        final options = await _capabilities.workers.workerOptions(
          expectedRevision: player.stamp.revision,
          unitId: worker.id,
        );
        if (!current() || !options.isCurrentFor(player, worker.id)) return null;
        choices.addAll(_workerChoices(worker, options, repairs: repairs));
      }
    } on WorkerSessionException catch (error, stack) {
      if (!current()) return null;
      _reportRoadFailure(expected, error, stack);
      return null;
    } on Object catch (error, stack) {
      _diagnosticReporter('unexpected_worker_failure', error, stack);
      return null;
    }
    if (!repairs) choices.sort(_compareBypass);
    final next = offset + _workerSearchLimit;
    return (
      available: available,
      next: next < workers.length ? next : null,
      choices: List<WorkerRoadChoice>.unmodifiable(choices),
    );
  }

  Iterable<WorkerRoadChoice> _workerChoices(
    VisibleUnitView worker,
    WorkerOptionsView options, {
    required bool repairs,
  }) {
    final plans = repairs
        ? options.roadPlans.where((plan) => plan.repair != null)
        : options.roadPlans.where((plan) => plan.bypass != null).take(1);
    return plans.map((plan) => (worker: worker, plan: plan));
  }

  void _reportRoadFailure(
    GameSessionReady expected,
    WorkerSessionException error,
    StackTrace stack,
  ) {
    final player = error.resyncedPlayer;
    if (player != null) _setState(expected.withRecipient(player));
    if (error.diagnosticCause case final cause?) {
      _diagnosticReporter(
        error.code,
        cause,
        error.diagnosticStackTrace ?? stack,
      );
    }
  }

  bool _currentReport(GameSessionReady expected) {
    final current = _availableSelectionState();
    return !_disposed &&
        _gameplayActive() &&
        current != null &&
        identical(current.recipient, expected.recipient) &&
        identical(current.interaction, expected.interaction) &&
        current.interaction.route == null &&
        current.inspection == null &&
        _hasSupplyReport(current);
  }

  bool _hasSupplyReport(GameSessionReady current) {
    final deck = current.interaction.actionDeck;
    final options = deck?.options;
    return options != null &&
        options.supplyMap != null &&
        deck?.queryFailure == null &&
        options.unitId == current.interaction.selectedUnitId &&
        options.stamp.matches(current.recipient.stamp);
  }

  Future<bool> previewSupplyBypass(
    GameSessionReady expected,
    SupplyBypassChoice choice,
  ) async {
    if (!_currentReport(expected) || choice.plan.bypass == null) return false;
    return _previewWorkerRoad(expected, choice);
  }

  Future<bool> _previewWorkerRoad(
    GameSessionReady expected,
    WorkerRoadChoice choice,
  ) async {
    final worker = choice.worker;
    if (!identical(expected.recipient.controlledUnitById(worker.id), worker)) {
      return false;
    }
    // A worker can stand in a city. Its unrelated inspection may still be
    // loading when the road options arrive, so only open a local preview.
    final generation = ++_interactionGeneration;
    await _selectControlledUnit(
      expected,
      worker.coordinate,
      worker,
      expected.recipient.cityAt(worker.coordinate),
      generation,
      startTargeting: false,
    );
    final current = _currentInteraction(generation);
    if (current == null ||
        !_gameplayActive() ||
        !identical(expected.recipient, current.recipient) ||
        current.interaction.selectedUnitId != worker.id ||
        current.interaction.route != null ||
        current.inspection != null) {
      return false;
    }
    return _previewVerifiedPlan(current, choice, generation);
  }

  bool _previewVerifiedPlan(
    GameSessionReady current,
    WorkerRoadChoice choice,
    int generation,
  ) {
    final worker = choice.worker;
    final options = current.interaction.worker?.options;
    if (options == null ||
        !options.isCurrentFor(current.recipient, worker.id)) {
      return false;
    }
    final plan = options.roadPlans
        .where((item) => _sameRoadPlan(item, choice.plan))
        .firstOrNull;
    if (plan == null) return false;
    _workers.execute(
      action: PreviewRoadPlanActionView(unitId: worker.id, plan: plan),
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
    return identical(
      _currentInteraction(generation)?.interaction.worker?.previewedRoad,
      plan,
    );
  }
}

List<VisibleUnitView> _availableWorkers(PlayerMapView player) => [
  for (final unit in player.units)
    if (unit.kind == VisibleUnitKind.worker &&
        unit.ownerPlayerId == player.actorPlayerId &&
        unit.movementUnits > 0 &&
        unit.posture == VisibleUnitPosture.active &&
        unit.workerJob == null &&
        unit.workerAssignment == null &&
        unit.queuedTarget == null &&
        player.fog.visibilityAt(unit.coordinate) ==
            MapFogVisibilityView.visible)
      unit,
];

List<VisibleUnitView> _nearbyWorkers(
  PlayerMapView player,
  ArmySupplyMapView map,
  List<VisibleUnitView> workers,
) {
  final gates = map.blockades
      .where(
        (hex) => player.roadAt(hex)?.network == RoadNetworkStatusView.blockaded,
      )
      .toList();
  if (gates.isEmpty) return const [];
  bool nearNetwork(MapHexCoordinate hex) =>
      // Only operational roads owned by the recipient have a network status.
      player.roadAt(hex)?.network != null ||
      player.cityAt(hex)?.ownedDetails != null;
  final danger = visibleHostileThreats(player, warOnly: true);
  final ranked = <({int distance, VisibleUnitView unit})>[];
  for (final worker in workers) {
    if (danger.contains(worker.coordinate)) continue;
    if (!nearNetwork(worker.coordinate) &&
        !oddQNeighbors(worker.coordinate).any(nearNetwork)) {
      continue;
    }
    final distance = gates
        .map((hex) => oddQDistance(worker.coordinate, hex))
        .reduce((a, b) => a < b ? a : b);
    ranked.add((distance: distance, unit: worker));
  }
  ranked.sort(
    (a, b) => a.distance == b.distance
        ? a.unit.id.compareTo(b.unit.id)
        : a.distance.compareTo(b.distance),
  );
  return ranked.map((entry) => entry.unit).toList();
}

int _compareBypass(SupplyBypassChoice a, SupplyBypassChoice b) {
  final restored = b.plan.restoredUnits.compareTo(a.plan.restoredUnits);
  if (restored != 0) return restored;
  final turns = a.plan.turns.compareTo(b.plan.turns);
  if (turns != 0) return turns;
  final sites = a.plan.buildHexes.length.compareTo(b.plan.buildHexes.length);
  return sites != 0 ? sites : a.worker.id.compareTo(b.worker.id);
}

bool _sameRoadPlan(RoadPlanView a, RoadPlanView b) =>
    (a.bypass != null || a.repair != null) &&
    (a.destination, a.bypass, a.repair) ==
        (b.destination, b.bypass, b.repair) &&
    (a.restoredCities, a.restoredUnits) ==
        (b.restoredCities, b.restoredUnits) &&
    a.fieldRepair == b.fieldRepair &&
    (a.gold, a.supply, a.turns) == (b.gold, b.supply, b.turns) &&
    _sameHexes(a.path, b.path) &&
    _sameHexes(a.buildHexes, b.buildHexes);

bool _sameHexes(List<MapHexCoordinate> a, List<MapHexCoordinate> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
