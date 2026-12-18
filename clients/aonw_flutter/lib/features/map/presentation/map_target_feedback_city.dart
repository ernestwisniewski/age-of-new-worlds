part of 'map_target_feedback.dart';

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
    final options = city.inspection?.workedHexes;
    if (options == null || !_currentCity(city, options.cityId, options.stamp)) {
      return feedback(kind);
    }
    if (city.inFlightAction case ToggleWorkedHexActionView(
      :final target,
    ) when target == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
    if (options.selectedHexes.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.selected);
    }
    if (options.availableHexes.contains(coordinate)) {
      return feedback(kind, status: MapTargetFeedbackStatus.available);
    }
    return feedback(kind);
  }

  MapTargetFeedbackView _expansion(CityState city) {
    const kind = MapTargetFeedbackKind.expansion;
    final options = city.inspection?.expansion;
    if (options == null || !_currentCity(city, options.cityId, options.stamp)) {
      return feedback(kind);
    }
    if (city.inFlightAction case SelectCityExpansionActionView(
      :final target,
    ) when target == coordinate) {
      return feedback(kind, status: MapTargetFeedbackStatus.pending);
    }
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

  bool _currentCity(CityState city, String cityId, SessionStampView stamp) =>
      city.cityId == cityId &&
      player.controlledCityById(cityId) != null &&
      current(stamp);
}
