part of 'map_coordinator.dart';

extension MapCoordinatorBypassReview on MapCoordinator {
  Future<WorkerOptionsView?> inspectBypass(
    GameSessionReady expected,
    String id,
    bool Function() active,
  ) async {
    final player = expected.recipient;
    final unit = player.controlledUnitById(id);
    if (!active() || !_activeBypass(expected, unit)) return null;
    try {
      final options = await _capabilities.workers.workerOptions(
        expectedRevision: player.stamp.revision,
        unitId: id,
      );
      return active() && options.isCurrentFor(player, id) ? options : null;
    } on WorkerSessionException catch (error, stack) {
      final current = _state;
      if (active() &&
          current is GameSessionReady &&
          identical(current.recipient, player)) {
        _reportBypassFailure(current, error, stack);
      }
    } on Object catch (error, stack) {
      _diagnosticReporter('unexpected_worker_failure', error, stack);
    }
    return null;
  }

  /// Select the worker through the normal loading path, then verify the
  /// original review against its new owner-only options before taking action.
  Future<bool> resolveBypass(
    GameSessionReady expected,
    String id,
    BypassReviewView? review, {
    required bool cancel,
    required RoadPlanView? alternative,
    required bool Function() active,
  }) async {
    final player = expected.recipient;
    final worker = player.controlledUnitById(id);
    if (worker == null ||
        !active() ||
        !_activeBypass(expected, worker) ||
        !identical(expected, _availableSelectionState()) ||
        !_validBypassAction(expected, worker, review, cancel, alternative)) {
      return false;
    }
    final generation = ++_interactionGeneration;
    await _selectControlledUnit(
      expected,
      worker.coordinate,
      worker,
      player.cityAt(worker.coordinate),
      generation,
      startTargeting: false,
    );
    final current = _currentInteraction(generation);
    if (current == null ||
        !active() ||
        !_sameReview(current, player, worker, review)) {
      return false;
    }
    if (alternative != null) {
      return _previewVerifiedPlan(current, (
        worker: worker,
        plan: alternative,
      ), generation);
    }
    final action = CancelWorkerJobActionView(unitId: id);
    _workers.execute(
      action: action,
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
    return identical(
      _currentInteraction(generation)?.interaction.worker?.inFlightAction,
      action,
    );
  }

  bool _validBypassAction(
    GameSessionReady state,
    VisibleUnitView worker,
    BypassReviewView? review,
    bool cancel,
    RoadPlanView? alternative,
  ) {
    if (cancel == (alternative != null)) return false;
    if (review != null) return _isBypassJob(worker.workerJob);
    // A stopped job may only open a preview. It can never be canceled.
    return !cancel && state.recipient.visibleBypassStop(worker) != null;
  }

  bool _activeBypass(GameSessionReady current, VisibleUnitView? unit) =>
      !_disposed &&
      _gameplayActive() &&
      unit != null &&
      _canReviewBypass(current.recipient, unit) &&
      _unitVisibleAt(current, unit.coordinate) &&
      current.recipient.turnView.canEndTurn &&
      !current.recipient.turnView.ownSubmitted;

  bool _canReviewBypass(PlayerMapView player, VisibleUnitView unit) =>
      _isBypassJob(unit.workerJob) ||
      (unit.movementUnits > 0 && player.visibleBypassStop(unit) != null);

  bool _isBypassJob(WorkerJobView? job) =>
      job is RoadConstructionJobView && job.bypass != null;

  bool _sameReview(
    GameSessionReady current,
    PlayerMapView player,
    VisibleUnitView worker,
    BypassReviewView? expected,
  ) {
    final interaction = current.interaction;
    final options = interaction.worker?.options;
    if (!identical(player, current.recipient) ||
        current.inspection != null ||
        interaction.selectedUnitId != worker.id ||
        interaction.route != null ||
        interaction.worker?.actionsOpen != false ||
        !_activeBypass(current, worker) ||
        options == null ||
        !options.isCurrentFor(player, worker.id)) {
      return false;
    }
    if (expected == null) return options.bypassReview == null;
    return _matchesForecast(options.bypassReview, expected);
  }

  bool _matchesForecast(BypassReviewView? actual, BypassReviewView expected) {
    return actual != null &&
        actual.reason == expected.reason &&
        actual.turns == expected.turns &&
        actual.segments == expected.segments &&
        actual.restoredUnits == expected.restoredUnits;
  }
}
