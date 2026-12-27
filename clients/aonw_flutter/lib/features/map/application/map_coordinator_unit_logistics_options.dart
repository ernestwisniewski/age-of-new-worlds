part of 'map_coordinator.dart';

extension _MapCoordinatorUnitLogisticsOptions on MapCoordinator {
  ({GameSessionState state, bool load}) _prepareUnitLogisticsOptions(
    GameSessionState previous,
    GameSessionState next,
  ) {
    if (next is! GameSessionReady) {
      _logistics.invalidate();
      return (state: next, load: false);
    }
    if (!_hasQueryableLogisticsSelection(next)) {
      _logistics.invalidate();
      return (
        state: next.interaction.unitLogistics == null
            ? next
            : next.withInteraction(
                next.interaction.copyWith(clearUnitLogistics: true),
              ),
        load: false,
      );
    }
    if (_unitActionQueriesSuspended(next)) {
      _logistics.invalidate();
      return (state: _withoutLogisticsQuery(next), load: false);
    }
    if (!_needsUnitLogisticsOptions(previous, next)) {
      return (state: next, load: false);
    }
    _logistics.invalidate();
    return (
      state: next.withInteraction(
        next.interaction.copyWith(
          unitLogistics: next.interaction.unitLogistics!.copyWith(
            loading: true,
            queryCorrelationId: 0,
            clearOptions: true,
          ),
        ),
      ),
      load: true,
    );
  }

  void _scheduleUnitLogisticsOptions(GameSessionReady requested) {
    final recipient = requested.recipient;
    final unitId = requested.interaction.selectedUnitId!;
    final scope = _unitActionOptionsScope();
    scheduleMicrotask(() {
      if (_disposed || scope != _unitActionOptionsScope()) return;
      final current = _state;
      if (current is! GameSessionReady ||
          !identical(current.recipient, recipient) ||
          current.interaction.selectedUnitId != unitId ||
          _unitActionQueriesSuspended(current)) {
        return;
      }
      _logistics.load(
        unitId: unitId,
        readState: () => _state,
        publish: _setState,
        readScope: _unitActionOptionsScope,
        isDisposed: () => _disposed,
      );
    });
  }
}

bool _hasQueryableLogisticsSelection(GameSessionReady state) {
  final unitId = state.interaction.selectedUnitId;
  if (unitId == null || state.interaction.unitLogistics?.unitId != unitId) {
    return false;
  }
  return state.recipient.controlledUnitById(unitId) != null;
}

bool _needsUnitLogisticsOptions(
  GameSessionState previous,
  GameSessionReady next,
) {
  if (next.interaction.unitLogistics!.commandPending) return false;
  if (previous is! GameSessionReady) return true;
  if (_unitActionQueriesSuspended(previous)) return true;
  if (!identical(previous.scene, next.scene)) return true;
  if (previous.interaction.selectedUnitId != next.interaction.selectedUnitId) {
    return true;
  }
  final logistics = next.interaction.unitLogistics!;
  // A command started from a route comparison already has options, but no
  // toolbar query. A background reload would erase its rejection immediately.
  return logistics.queryCorrelationId == 0 &&
      !logistics.loading &&
      logistics.failure == null;
}

GameSessionReady _withoutLogisticsQuery(GameSessionReady state) =>
    state.withInteraction(
      state.interaction.copyWith(
        unitLogistics: state.interaction.unitLogistics!.copyWith(
          loading: false,
          queryCorrelationId: 0,
          clearOptions: true,
        ),
      ),
    );
