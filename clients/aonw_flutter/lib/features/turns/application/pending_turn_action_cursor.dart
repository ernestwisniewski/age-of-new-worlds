import '../../map/application/game_session_state.dart';
import '../../map/read_model/pending_action_view.dart';
import '../read_model/pending_turn_actions_view.dart';

/// Locates the current UI focus in the engine's authoritative navigation order.
int pendingTurnActionIndex(
  List<PendingTurnActionView> actions,
  GameSessionReady state,
) {
  final researchIndex = _researchIndex(actions, state);
  if (researchIndex != -1) return researchIndex;
  final unitId = _focusedUnitId(state);
  final unitIndex = actions.indexWhere(
    (action) => action is PendingUnitTurnActionView && action.unitId == unitId,
  );
  if (unitIndex != -1) return unitIndex;
  final cityId = _focusedCityId(state);
  return actions.indexWhere(
    (action) =>
        action is PendingCityProductionTurnActionView &&
        action.cityId == cityId,
  );
}

/// Advances the UI cursor through the order returned by the engine.
PendingTurnActionView pendingTurnActionAfter(
  List<PendingTurnActionView> actions,
  GameSessionReady state,
  int step,
) {
  final index = pendingTurnActionIndex(actions, state);
  final direction = step < 0 ? -1 : 1;
  return actions[index < 0
      ? (direction > 0 ? 0 : actions.length - 1)
      : (index + direction) % actions.length];
}

int _researchIndex(
  List<PendingTurnActionView> actions,
  GameSessionReady state,
) {
  if (!state.interaction.researchFocused &&
      state.recipient.pendingAction is! PendingResearchSelectionView) {
    return -1;
  }
  return actions.indexWhere(
    (action) => action is PendingResearchTurnActionView,
  );
}

String? _focusedUnitId(GameSessionReady state) =>
    switch (state.recipient.pendingAction) {
      PendingAttackTargetingView(:final unitId) ||
      PendingWorkerActionSelectionView(:final unitId) => unitId,
      _ =>
        state.recipient.cityFoundingDraft?.founderUnitId ??
            state.interaction.city?.founderUnitId ??
            state.interaction.selectedUnitId,
    };

String? _focusedCityId(GameSessionReady state) =>
    switch (state.recipient.pendingAction) {
      PendingCityWorkedHexSelectionView(:final cityId) ||
      PendingCityExpansionSelectionView(:final cityId) => cityId,
      _ => state.interaction.city?.cityId,
    };

/// Resolves an explicitly chosen target against the freshly queried work list.
PendingTurnActionView? pendingTurnActionTarget(
  List<PendingTurnActionView> actions,
  PendingTurnActionView target,
) {
  for (final action in actions) {
    if (_identity(action) == _identity(target)) return action;
  }
  return null;
}

Object _identity(PendingTurnActionView action) => switch (action) {
  PendingUnitTurnActionView(:final unitId, :final coordinate) => (
    PendingUnitTurnActionView,
    unitId,
    coordinate,
  ),
  PendingCityProductionTurnActionView(:final cityId, :final coordinate) => (
    PendingCityProductionTurnActionView,
    cityId,
    coordinate,
  ),
  PendingResearchTurnActionView() => PendingResearchTurnActionView,
};
