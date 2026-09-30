part of 'map_coordinator.dart';

extension _MapCoordinatorUnitActionOptions on MapCoordinator {
  ({GameSessionState state, bool load}) _prepareUnitActionOptions(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (readOnly) {
      _unitActionOptions.invalidate();
      return (state: _withoutUnitActionQuery(next), load: false);
    }
    if (next is! GameSessionReady) {
      _unitActionOptions.invalidate();
      return (state: next, load: false);
    }
    if (_unitActionQueriesSuspended(next)) {
      _unitActionOptions.invalidate();
      return (
        state: _withoutUnitActionQuery(next, resetRequest: true),
        load: false,
      );
    }
    final deck = next.interaction.actionDeck;
    if (!_hasQueryableUnitSelection(next)) {
      _unitActionOptions.invalidate();
      return (state: _withoutUnitActionDeck(next), load: false);
    }
    if (!_needsUnitActionOptions(previous, next)) {
      return (state: next, load: false);
    }
    return (
      state: next.withInteraction(
        next.interaction.copyWith(
          actionDeck: deck!.copyWith(
            loading: true,
            queryCorrelationId: 0,
            clearOptions: true,
            clearQueryFailure: true,
          ),
        ),
      ),
      load: true,
    );
  }

  void _scheduleUnitActionOptions(GameSessionReady requested) {
    final recipient = requested.recipient;
    final unitId = requested.interaction.selectedUnitId!;
    final scope = _unitActionOptionsScope();
    scheduleMicrotask(() {
      if (_disposed || scope != _unitActionOptionsScope()) return;
      final current = _state;
      if (current is! GameSessionReady ||
          !identical(current.recipient, recipient) ||
          current.interaction.selectedUnitId != unitId) {
        return;
      }
      if (_unitActionQueriesSuspended(current)) return;
      _unitActionOptions.load(
        unitId: unitId,
        readState: () => _state,
        publish: _setState,
        readScope: _unitActionOptionsScope,
        isDisposed: () => _disposed,
      );
    });
  }

  Object _unitActionOptionsScope() =>
      (_loadGeneration, _clientSessionIdentity?.instance);
}

GameSessionReady _withoutUnitActionDeck(GameSessionReady state) =>
    state.interaction.actionDeck == null
    ? state
    : state.withInteraction(state.interaction.copyWith(clearActionDeck: true));

bool _hasQueryableUnitSelection(GameSessionReady state) {
  final unitId = state.interaction.selectedUnitId;
  if (unitId == null || state.interaction.actionDeck == null) return false;
  return state.recipient.controlledUnitById(unitId) != null;
}

bool _needsUnitActionOptions(GameSessionState previous, GameSessionReady next) {
  if (previous is! GameSessionReady) return true;
  if (!identical(previous.scene, next.scene)) return true;
  if (previous.interaction.selectedUnitId != next.interaction.selectedUnitId) {
    return true;
  }
  final deck = next.interaction.actionDeck!;
  return deck.queryCorrelationId == 0 && !deck.loading;
}

bool _unitActionQueriesSuspended(GameSessionReady state) =>
    state.localAiTurn.inFlight || state.commandFrame != null;

GameSessionState _withoutUnitActionQuery(
  GameSessionState state, {
  bool resetRequest = false,
}) {
  if (state is! GameSessionReady) return state;
  final deck = state.interaction.actionDeck;
  if (deck == null) return state;
  final requestId = resetRequest ? 0 : deck.queryCorrelationId;
  if ((
        deck.loading,
        deck.options,
        deck.queryFailure,
        deck.queryCorrelationId,
      ) ==
      (false, null, null, requestId)) {
    return state;
  }
  return state.withInteraction(
    state.interaction.copyWith(
      actionDeck: state.interaction.actionDeck?.copyWith(
        loading: false,
        queryCorrelationId: requestId,
        clearOptions: true,
        clearQueryFailure: true,
      ),
    ),
  );
}
