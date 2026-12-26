part of 'map_target_feedback.dart';

/// Both the persistent field markers and the cursor use the same inspection.
/// A garrison can retain its unit selection while the city owns the map.
CityState? currentManagedCity(
  MapInteractionState interaction,
  PlayerMapView player,
) {
  final city = interaction.city;
  final inspection = city?.inspection;
  if (city == null ||
      city.managementMode == null ||
      inspection == null ||
      city.loading ||
      _otherCityInteraction(interaction) ||
      !_matchesPendingCity(player.pendingAction, city)) {
    return null;
  }
  final owned = player.controlledCityById(city.cityId ?? '');
  if (owned == null || !_visibleCity(owned, interaction.selected, player.fog)) {
    return null;
  }
  return inspection.matchesManagement(owned, player.stamp) ? city : null;
}

bool _visibleCity(CityView city, MapHexCoordinate? selected, MapFogView fog) =>
    city.ownedDetails != null &&
    (selected == null || selected == city.center) &&
    fog.visibilityAt(city.center) == MapFogVisibilityView.visible;

bool _otherCityInteraction(MapInteractionState interaction) =>
    interaction.city?.founderUnitId != null ||
    interaction.city?.foundingOptions != null ||
    interaction.attackTargeting != null ||
    interaction.combat != null ||
    interaction.worker?.actionsOpen == true ||
    interaction.unitLogistics?.merchantSelection != null ||
    interaction.production?.overlayOpen == true ||
    interaction.production?.loading == true ||
    interaction.production?.commandPending == true ||
    interaction.researchFocused;

bool _matchesPendingCity(PendingActionView? pending, CityState city) =>
    switch (pending) {
      null => true,
      PendingCityWorkedHexSelectionView(:final cityId) =>
        cityId == city.cityId &&
            city.managementMode == CityManagementMode.workedHexes,
      PendingCityExpansionSelectionView(:final cityId) =>
        cityId == city.cityId &&
            city.managementMode == CityManagementMode.expansion,
      _ => false,
    };

extension _CityTargetFeedback on _TargetFeedbackContext {
  MapTargetFeedbackView? cityFeedback() {
    final city = interaction.city;
    if (city == null) return null;
    if (city.foundingOptions != null) return _founding(city);
    return switch (city.managementMode) {
      CityManagementMode.workedHexes => _workedHex(city),
      CityManagementMode.expansion => _expansion(city),
      null => null,
    };
  }

  MapTargetFeedbackView _founding(CityState city) {
    const kind = MapTargetFeedbackKind.founding;
    final options = city.foundingOptions!;
    final founder = player.controlledUnitById(options.founderUnitId);
    if (!current(options.stamp) ||
        founder?.coordinate != options.center ||
        city.founderUnitId != options.founderUnitId) {
      return feedback(kind);
    }
    if (city.loading || city.commandPending) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (coordinate == options.center ||
        city.foundingSelection.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.selected);
    }
    if (options.availableControlledHexes.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.available);
    }
    return feedback(kind);
  }

  MapTargetFeedbackView _workedHex(CityState city) {
    const kind = MapTargetFeedbackKind.workedHex;
    final options = currentManagedCity(
      interaction,
      player,
    )?.inspection?.workedHexes;
    if (options == null) return feedback(kind);
    if (city.inFlightAction case ToggleWorkedHexActionView(
      :final target,
    ) when target == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (city.commandPending || !options.controlledHexes.contains(coordinate)) {
      return feedback(kind);
    }
    if (!options.availableHexes.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.blocked);
    }
    if (options.selectedHexes.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.selected);
    }
    return feedback(kind, status: MapTargetFeedbackStatus.available);
  }

  MapTargetFeedbackView _expansion(CityState city) {
    const kind = MapTargetFeedbackKind.expansion;
    final options = currentManagedCity(
      interaction,
      player,
    )?.inspection?.expansion;
    if (options == null) return feedback(kind);
    if (city.inFlightAction case SelectCityExpansionActionView(
      :final target,
    ) when target == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (city.commandPending) return feedback(kind);
    if (options.preferredHex == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.selected);
    }
    if (options.candidates.any(
      (candidate) => candidate.coordinate == coordinate,
    )) {
      return feedback(kind, status: MapTargetFeedbackStatus.available);
    }
    return feedback(kind);
  }
}
