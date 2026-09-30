part of 'map_coordinator.dart';

typedef _PreparedResearchTurn = ({
  PendingTurnActionView target,
  bool cancelled,
});

extension _MapCoordinatorTurnResearch on MapCoordinator {
  bool get _requiredTurnResearch => switch (_state) {
    GameSessionReady(:final recipient) =>
      recipient.pendingAction is PendingResearchSelectionView,
    _ => false,
  };

  Future<_PreparedResearchTurn?> _prepareResearchTurnTarget(
    int step,
    PendingTurnActionView? target,
    bool Function() inputAvailable,
    bool Function() continuationAvailable,
  ) async {
    final current = _turnNavigationState();
    if (current == null || !inputAvailable()) return null;
    final scope = _turnNavigationScope();
    final work = await _researchTurnWorkSafely(current, scope, inputAvailable);
    if (work == null || !_turnResearchAvailable(scope, inputAvailable)) {
      return null;
    }
    _acceptTurnWork(work);
    final resolved = _researchTurnChoice(work, current, step, target);
    if (resolved == null) return null;
    if (resolved is PendingResearchTurnActionView) {
      return (target: resolved, cancelled: false);
    }
    if (!await _cancelTurnResearch(current, continuationAvailable)) return null;
    return (target: resolved, cancelled: true);
  }

  bool _turnResearchAvailable(Object? scope, bool Function() available) =>
      scope == _turnNavigationScope() && available();

  Future<PendingTurnActionsView?> _researchTurnWorkSafely(
    GameSessionReady current,
    Object? scope,
    bool Function() available,
  ) async {
    try {
      return await _researchTurnWork(current);
    } on TurnSessionException catch (error) {
      if (_turnResearchAvailable(scope, available)) {
        _turnNavigationFailure(error);
      }
    } on Object catch (error, stack) {
      if (_turnResearchAvailable(scope, available)) {
        _turnNavigationFailure(
          TurnSessionException(
            code: 'unexpected_turn_navigation_failure',
            message: 'Pending turn work could not be loaded.',
            diagnosticCause: error,
            diagnosticStackTrace: stack,
          ),
        );
      }
    }
    return null;
  }

  Future<PendingTurnActionsView> _researchTurnWork(
    GameSessionReady current,
  ) async {
    final cached = current.turnAction.pendingWork.view;
    if (cached != null && _primaryWorkIsCurrent(current, cached)) return cached;
    final work = await _capabilities.turns.pendingTurnActions(
      expectedRevision: current.recipient.stamp.revision,
    );
    if (work.actorPlayerId != current.recipient.actorPlayerId ||
        !_sameTurnStamp(work.stamp, current.recipient.stamp)) {
      throw const TurnSessionException(
        code: 'invalid_session_protocol',
        message: 'Pending turn work is stale.',
      );
    }
    return work;
  }

  Future<bool> _cancelTurnResearch(
    GameSessionReady initial,
    bool Function() available,
  ) async {
    final load = _loadGeneration;
    final interaction = _interactionGeneration;
    final accepted = await _research.cancelSelection(
      readState: () => _state,
      publish: _setState,
      isDisposed: () => _disposed,
    );
    if (!accepted ||
        !_isCurrent(load) ||
        interaction != _interactionGeneration) {
      return false;
    }
    final current = _turnNavigationState();
    if (current == null || !available()) return false;
    return _sameResearchTurnOwner(initial, current) &&
        current.research.failure == null &&
        current.recipient.pendingAction is! PendingResearchSelectionView;
  }
}

PendingTurnActionView? _researchTurnChoice(
  PendingTurnActionsView work,
  GameSessionReady state,
  int step,
  PendingTurnActionView? target,
) {
  if (!work.canActivate || work.actions.isEmpty) return null;
  return target == null
      ? pendingTurnActionAfter(work.actions, state, step)
      : pendingTurnActionTarget(work.actions, target);
}

bool _sameResearchTurnOwner(GameSessionReady left, GameSessionReady right) =>
    (
      left.scene.map.mapId,
      left.scene.map.contentHash,
      left.recipient.actorPlayerId,
    ) ==
    (
      right.scene.map.mapId,
      right.scene.map.contentHash,
      right.recipient.actorPlayerId,
    );
