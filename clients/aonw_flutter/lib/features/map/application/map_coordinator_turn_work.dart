part of 'map_coordinator.dart';

extension _MapCoordinatorTurnWork on MapCoordinator {
  void _acceptTurnWork(PendingTurnActionsView work) {
    final current = _state;
    if (current is! GameSessionReady ||
        !_canReadTurnWork(current) ||
        work.actorPlayerId != current.recipient.actorPlayerId ||
        !_sameTurnStamp(work.stamp, current.recipient.stamp)) {
      return;
    }
    _setState(
      current.withTurnAction(
        current.turnAction.copyWith(
          pendingWork: TurnWorkState(
            queryCorrelationId: ++_turnWorkRequestId,
            view: work,
          ),
        ),
      ),
    );
  }

  ({GameSessionState state, bool load}) _prepareTurnWork(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (readOnly || next is! GameSessionReady || !_canReadTurnWork(next)) {
      _turnWorkRequestId += 1;
      return (state: _clearTurnWork(next), load: false);
    }
    final work = next.turnAction.pendingWork;
    final changed =
        previous is! GameSessionReady ||
        !_sameTurnRecipient(previous.recipient, next.recipient);
    if (!changed &&
        work.queryCorrelationId != 0 &&
        work.queryCorrelationId == _turnWorkRequestId) {
      return (state: next, load: false);
    }
    return (
      state: next.withTurnAction(
        next.turnAction.copyWith(
          pendingWork: TurnWorkState(
            queryCorrelationId: ++_turnWorkRequestId,
            loading: true,
          ),
        ),
      ),
      load: true,
    );
  }

  void _scheduleTurnWork(GameSessionReady requested) {
    final requestId = requested.turnAction.pendingWork.queryCorrelationId;
    final scope = _turnWorkScope();
    GameSessionReady? active() {
      final current = _state;
      if (_disposed ||
          requestId != _turnWorkRequestId ||
          scope != _turnWorkScope() ||
          current is! GameSessionReady ||
          !_canReadTurnWork(current) ||
          !_sameTurnRecipient(current.recipient, requested.recipient)) {
        return null;
      }
      return current;
    }

    scheduleMicrotask(() {
      if (active() == null) return;
      unawaited(_loadTurnWork(requested, active));
    });
  }

  Future<void> _loadTurnWork(
    GameSessionReady requested,
    GameSessionReady? Function() active,
  ) async {
    final requestId = requested.turnAction.pendingWork.queryCorrelationId;
    try {
      final work = await _capabilities.turns.pendingTurnActions(
        expectedRevision: requested.recipient.stamp.revision,
      );
      final current = active();
      if (current == null) return;
      if (work.actorPlayerId != current.recipient.actorPlayerId ||
          !_sameTurnStamp(work.stamp, current.recipient.stamp)) {
        throw const TurnSessionException(
          code: 'invalid_session_protocol',
          message: 'Pending turn work does not match the recipient.',
        );
      }
      _setState(
        current.withTurnAction(
          current.turnAction.copyWith(
            pendingWork: TurnWorkState(
              queryCorrelationId: requestId,
              view: work,
            ),
          ),
        ),
      );
    } on Object catch (error, stack) {
      final current = active();
      if (current == null) return;
      final failure = _turnWorkFailure(error);
      _diagnosticReporter('pending_turn_work_read_failed', error, stack);
      _setState(
        current.withTurnAction(
          current.turnAction.copyWith(
            pendingWork: TurnWorkState(
              queryCorrelationId: requestId,
              failure: failure,
            ),
          ),
        ),
      );
    }
  }

  Object _turnWorkScope() =>
      (_loadGeneration, _clientSessionIdentity?.instance);
}

bool _canReadTurnWork(GameSessionReady state) =>
    !state.localAiTurn.blocksGameplay &&
    state.commandFrame == null &&
    !state.localHandoff.blocksGameplay &&
    !state.turnAction.inFlight &&
    !state.recipient.turnView.outcome.isTerminal &&
    !state.recipient.turnView.ownSubmitted &&
    state.recipient.turnView.ownState == RecipientTurnStateView.active;

GameSessionState _clearTurnWork(GameSessionState state) {
  if (state is! GameSessionReady ||
      state.turnAction.pendingWork.queryCorrelationId == 0) {
    return state;
  }
  return state.withTurnAction(
    state.turnAction.copyWith(pendingWork: const TurnWorkState()),
  );
}

bool _sameTurnRecipient(PlayerMapView left, PlayerMapView right) =>
    left.actorPlayerId == right.actorPlayerId &&
    _sameTurnStamp(left.stamp, right.stamp);

bool _sameTurnStamp(SessionStampView left, SessionStampView right) =>
    (left.revision, left.stateDigest, left.mapHash, left.rulesetHash) ==
    (right.revision, right.stateDigest, right.mapHash, right.rulesetHash);

TurnActionFailureView _turnWorkFailure(Object error) =>
    TurnActionFailureView.transport(switch (error) {
      TurnSessionException(code: 'session_not_open') =>
        TurnFailureViewCode.sessionUnavailable,
      TurnSessionException(code: 'invalid_session_protocol') ||
      FormatException() => TurnFailureViewCode.responseIncompatible,
      _ => TurnFailureViewCode.requestFailed,
    });
