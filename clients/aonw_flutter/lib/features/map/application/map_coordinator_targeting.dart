part of 'map_coordinator.dart';

extension MapCoordinatorTargeting on MapCoordinator {
  bool get canToggleMoveTargeting {
    final current = _state;
    if (current is! GameSessionReady || !_gameplayActive()) return false;
    return !_cancellationBlocked(current) &&
        !_otherTargetingMode(current) &&
        (current.interaction.moveTargeting || _canStartMoveTargeting(current));
  }

  Future<void> _loadMovementAvailability(
    String unitId, {
    bool retainTargeting = false,
  }) async {
    final current = _state;
    if (current is! GameSessionReady ||
        current.interaction.selectedUnitId != unitId) {
      return;
    }
    final generation = _interactionGeneration;
    final result = await _movement.reachable(
      expectedRevision: current.recipient.stamp.revision,
      unitId: unitId,
    );
    final ready = _currentInteraction(generation);
    if (ready == null ||
        ready.interaction.selectedUnitId != unitId ||
        ready.recipient.actorPlayerId != current.recipient.actorPlayerId ||
        !_sameMovementStamp(ready.recipient.stamp, current.recipient.stamp)) {
      return;
    }
    if (result.failure != null) {
      _setState(_movementFailureState(ready, result));
    } else {
      _publishMovementAvailability(
        ready,
        result.result,
        unitId,
        retainTargeting,
      );
    }
  }

  void _publishMovementAvailability(
    GameSessionReady ready,
    ReachableView? reachable,
    String unitId,
    bool retainTargeting,
  ) {
    if (reachable == null ||
        reachable.unitId != unitId ||
        !_sameMovementStamp(reachable.stamp, ready.recipient.stamp)) {
      return;
    }
    _setState(
      ready.withInteraction(
        ready.interaction.copyWith(
          reachable: reachable,
          moveTargeting:
              retainTargeting &&
              reachable.canRetainTargeting(ready.recipient) &&
              !_otherTargetingMode(ready),
        ),
      ),
    );
  }

  void toggleMoveTargeting() {
    final current = _state;
    if (current is! GameSessionReady || !_gameplayActive()) return;
    if (_cancellationBlocked(current) || _otherTargetingMode(current)) return;
    if (current.interaction.moveTargeting) {
      _cancelUnitPreview(current);
      return;
    }
    if (!_canStartMoveTargeting(current)) return;
    _interactionGeneration += 1;
    _setState(
      current.withInteraction(
        current.interaction.copyWith(
          moveTargeting: true,
          clearRoute: true,
          clearMovementError: true,
        ),
      ),
    );
  }

  // A repeated map tap can confirm a route. A preview control must only
  // ever query the engine, even when activated twice before the next frame.
  Future<bool> previewReachableMove(
    GameSessionReady expected,
    MapHexCoordinate target,
  ) async {
    final current = _availableSelectionState();
    if (current == null ||
        readOnly ||
        _disposed ||
        current.inspection != null ||
        current.turnAction.inFlight) {
      return false;
    }
    if (!identical(current.interaction, expected.interaction) ||
        !identical(current.recipient, expected.recipient) ||
        !_canPreviewReachableMove(current, target)) {
      return false;
    }
    final generation = ++_interactionGeneration;
    await _previewRoute(
      current,
      target,
      current.interaction.selectedUnitId!,
      generation,
    );
    final ready = _currentInteraction(generation);
    return ready != null &&
        ready.interaction.currentRouteFor(ready.recipient)?.target == target;
  }

  void moveMapCursor(MapHexCoordinate coordinate) {
    final current = _state;
    if (current is! GameSessionReady || !_inspectionActive()) return;
    if (!current.scene.map.contains(coordinate)) return;
    hover(coordinate);
    if (current.interaction.moveTargeting || _otherTargetingMode(current)) {
      return;
    }
    if (_availableSelectionState() == null) return;
    _interactionGeneration += 1;
    _selectPlainHex(current, coordinate);
  }
}

bool _otherTargetingMode(GameSessionReady current) =>
    current.interaction.hasOtherTargetingMode(current.recipient);

bool _canStartMoveTargeting(GameSessionReady current) {
  final interaction = current.interaction;
  final reachable = interaction.reachable;
  final unitId = interaction.selectedUnitId;
  return reachable != null &&
      reachable.unitId == unitId &&
      _sameMovementStamp(reachable.stamp, current.recipient.stamp) &&
      reachable.canStartTargeting(current.recipient);
}

bool _sameMovementStamp(SessionStampView left, SessionStampView right) =>
    left.matches(right);

bool _canPreviewReachableMove(
  GameSessionReady current,
  MapHexCoordinate target,
) {
  final interaction = current.interaction;
  return interaction.moveTargeting &&
      !_otherTargetingMode(current) &&
      _canStartMoveTargeting(current) &&
      interaction.route?.target != target &&
      interaction.reachable!.tileAt(target) != null &&
      current.scene.map.contains(target) &&
      current.recipient.fog.visibilityAt(target) ==
          MapFogVisibilityView.visible &&
      current.recipient.controlledUnitAt(target) == null &&
      !current.recipient.hasVisibleForeignTargetAt(target);
}
