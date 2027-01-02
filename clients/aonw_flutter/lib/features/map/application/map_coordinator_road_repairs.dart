part of 'map_coordinator.dart';

extension MapCoordinatorRoadRepairs on MapCoordinator {
  bool canPlanRepairs(GameSessionReady expected) {
    final current = _availableSelectionState();
    if (current == null || _disposed || !_gameplayActive()) return false;
    return identical(current.recipient, expected.recipient) &&
        identical(current.interaction, expected.interaction) &&
        _canDispatchWorker(current);
  }

  bool _canDispatchWorker(GameSessionReady current) {
    final turn = current.recipient.turnView;
    return current.recipient.damagedRoads.isNotEmpty &&
        turn.ownState == RecipientTurnStateView.active &&
        !turn.ownSubmitted &&
        !current.turnAction.inFlight &&
        current.inspection == null &&
        current.commandFrame == null &&
        current.interaction.route == null &&
        !current.interaction.researchFocused &&
        current.interaction.worker?.previewedRoad == null &&
        current.recipient.pendingAction is! PendingWorkerActionSelectionView;
  }

  Future<WorkerRoadSearch?> findRoadRepairs(
    GameSessionReady expected,
    bool Function() active,
    WorkerRoadSearch? previous,
  ) async {
    if (!canPlanRepairs(expected)) return null;
    final player = expected.recipient;
    final workers = _availableWorkers(player);
    final goals = player.damagedRoads.difference(
      player.repairWorkers.keys.toSet(),
    );
    if (goals.isEmpty) {
      return (available: 0, next: null, choices: const <WorkerRoadChoice>[]);
    }
    final distances = {
      for (final worker in workers)
        worker.id: goals
            .map((site) => oddQDistance(worker.coordinate, site))
            .reduce((a, b) => a < b ? a : b),
    };
    workers.sort((a, b) {
      final order = distances[a.id]!.compareTo(distances[b.id]!);
      return order != 0 ? order : a.id.compareTo(b.id);
    });
    return _searchRoads(
      expected,
      () => active() && canPlanRepairs(expected),
      previous,
      workers,
      workers.length,
      repairs: true,
    );
  }

  Future<bool> previewRoadRepair(
    GameSessionReady expected,
    WorkerRoadChoice choice,
  ) async {
    final site = choice.plan.repair;
    if (site == null ||
        !canPlanRepairs(expected) ||
        !expected.recipient.damagedRoads.contains(site) ||
        expected.recipient.repairWorkers.containsKey(site)) {
      return false;
    }
    return _previewWorkerRoad(expected, choice);
  }
}
