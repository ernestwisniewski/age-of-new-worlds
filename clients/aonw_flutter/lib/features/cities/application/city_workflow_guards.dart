part of 'city_workflow.dart';

GameSessionReady? _selectedCity(GameSessionState state, String cityId) =>
    state is GameSessionReady && state.interaction.city?.cityId == cityId
    ? state
    : null;

GameSessionReady? _currentRequest(
  GameSessionState state,
  GameSessionReady requested,
) {
  final draft = requested.interaction.city!;
  if (state is! GameSessionReady ||
      !identical(state.interaction.city, draft) ||
      !identical(state.scene.map, requested.scene.map) ||
      state.recipient.actorPlayerId != requested.recipient.actorPlayerId ||
      !state.recipient.stamp.matches(requested.recipient.stamp) ||
      (draft.founderUnitId != null &&
          _selectedUnit(state, draft.founderUnitId!) == null)) {
    return null;
  }
  return state;
}

GameSessionReady? _selectedUnit(GameSessionState state, String unitId) =>
    state is GameSessionReady &&
        state.interaction.selectedUnitId == unitId &&
        state.recipient.controlledUnitById(unitId) != null
    ? state
    : null;

bool _currentFounding(
  GameSessionReady state,
  CityFoundingOptionsView options,
) =>
    state.interaction.city?.founderUnitId == options.founderUnitId &&
    state.interaction.selectedUnitId == options.founderUnitId &&
    state.recipient.controlledUnitById(options.founderUnitId)?.coordinate ==
        options.center &&
    state.recipient.stamp.matches(options.stamp);

GameSessionReady? _executable(GameSessionState state, CityActionView action) {
  if (state is! GameSessionReady) return null;
  final city = state.interaction.city;
  if (city == null ||
      state.research.commandPending ||
      state.diplomacy.commandPending ||
      city.loading ||
      city.commandPending ||
      (state.interaction.production?.loading ?? false) ||
      (state.interaction.production?.commandPending ?? false)) {
    return null;
  }
  final allowed = switch (action) {
    final FoundCityActionView value => _matchesFounding(state, value),
    final ToggleWorkedHexActionView value => _matchesWorkedHex(state, value),
    final SelectCityExpansionActionView value => _matchesExpansion(
      state,
      value,
    ),
  };
  return allowed ? state : null;
}

bool _matchesFounding(GameSessionReady state, FoundCityActionView action) {
  final options = state.interaction.city?.foundingOptions;
  if (options == null ||
      !options.canConfirm ||
      options.founderUnitId != action.founderUnitId ||
      !_currentFounding(state, options)) {
    return false;
  }
  final selected = options.selectedControlledHexes;
  if (selected.length != action.controlledHexes.length) return false;
  for (var i = 0; i < selected.length; i++) {
    if (selected[i] != action.controlledHexes[i]) return false;
  }
  return true;
}

CityInspectionView? _managementInspection(
  GameSessionReady state,
  String cityId,
  CityManagementMode mode,
) {
  final city = state.interaction.city;
  final owned = state.recipient.controlledCityById(cityId);
  if (city == null ||
      city.cityId != cityId ||
      (city.managementMode != null && city.managementMode != mode) ||
      owned == null ||
      owned.ownedDetails == null) {
    return null;
  }
  final inspection = city.inspection;
  if (inspection == null ||
      !inspection.matchesManagement(owned, state.recipient.stamp)) {
    return null;
  }
  return inspection;
}

bool _matchesWorkedHex(
  GameSessionReady state,
  ToggleWorkedHexActionView action,
) {
  final inspection = _managementInspection(
    state,
    action.cityId,
    CityManagementMode.workedHexes,
  );
  return inspection?.workedHexes.availableHexes.contains(action.target) ??
      false;
}

bool _matchesExpansion(
  GameSessionReady state,
  SelectCityExpansionActionView action,
) {
  final inspection = _managementInspection(
    state,
    action.cityId,
    CityManagementMode.expansion,
  );
  return inspection?.expansion.candidates.any(
        (candidate) => candidate.coordinate == action.target,
      ) ??
      false;
}

GameSessionReady _pending(
  GameSessionReady current,
  CityActionView action,
  int correlationId,
) => current.withInteraction(
  current.interaction.copyWith(
    city: current.interaction.city!.copyWith(
      correlationId: correlationId,
      inFlightAction: action,
      clearFailure: true,
    ),
  ),
);

GameSessionReady _rejected(
  GameSessionReady current,
  CityRejectionCodeView code,
) => current.withInteraction(
  current.interaction.copyWith(
    city: current.interaction.city!.copyWith(
      clearInFlightAction: true,
      failure: CityFailureView.rejected(code),
    ),
  ),
);

GameSessionReady _accepted(
  GameSessionReady current,
  PlayerMapView player,
  CityActionView action,
) {
  final synchronized = current.withRecipient(player);
  if (action is FoundCityActionView) {
    return synchronized.withInteraction(
      synchronized.interaction.copyWith(
        clearSelected: true,
        clearSelectedUnit: true,
        clearReachable: true,
        clearRoute: true,
        clearActionDeck: true,
        clearUnitLogistics: true,
        clearCity: true,
        clearProduction: true,
      ),
    );
  }
  final cityId = switch (action) {
    ToggleWorkedHexActionView(:final cityId) => cityId,
    SelectCityExpansionActionView(:final cityId) => cityId,
    FoundCityActionView() => throw StateError('Handled above.'),
  };
  final managementMode = current.interaction.city?.managementMode;
  final city = synchronized.recipient.controlledCityById(cityId);
  if (city == null) {
    return synchronized.withInteraction(
      synchronized.interaction.copyWith(clearCity: true, clearProduction: true),
    );
  }
  return synchronized.withInteraction(
    synchronized.interaction.copyWith(
      selected: city.center,
      city: CityState.loadingCity(cityId, managementMode: managementMode),
      clearProduction: true,
    ),
  );
}

CityFailureCode _failureCode(String code) => switch (code) {
  'invalid_session_protocol' => CityFailureCode.responseIncompatible,
  'session_not_open' => CityFailureCode.sessionUnavailable,
  _ => CityFailureCode.requestFailed,
};
