part of 'city_workflow.dart';

/// Kept only for the follow-up inspection of a single accepted command.
typedef _WorkedToggle = ({
  CityInspectionView before,
  MapHexCoordinate target,
  String actorId,
  SessionStampView expected,
});

_WorkedToggle? _workedToggle(
  GameSessionReady current,
  CityActionView action,
  PlayerMapView accepted,
) {
  final city = current.interaction.city;
  final before = city?.inspection;
  if (action is! ToggleWorkedHexActionView ||
      city?.managementMode != CityManagementMode.workedHexes ||
      before == null ||
      current.recipient.actorPlayerId != accepted.actorPlayerId) {
    return null;
  }
  final stamp = current.recipient.stamp;
  final next = accepted.stamp;
  if (before.economy.cityId != action.cityId ||
      !before.economy.stamp.matches(stamp) ||
      next.revision != stamp.revision + 1 ||
      next.mapHash != stamp.mapHash ||
      next.rulesetHash != stamp.rulesetHash) {
    return null;
  }
  return (
    before: before,
    target: action.target,
    actorId: accepted.actorPlayerId,
    expected: next,
  );
}

CityWorkedChange? _workedChange(
  _WorkedToggle? toggle,
  GameSessionReady ready,
  CityInspectionView after,
) {
  final player = ready.recipient;
  if (toggle == null ||
      ready.interaction.city?.managementMode !=
          CityManagementMode.workedHexes ||
      player.actorPlayerId != toggle.actorId ||
      !player.stamp.matches(toggle.expected)) {
    return null;
  }
  final before = toggle.before;
  if (!_sameWorkedCity(player, before.workedHexes, after)) return null;
  final pinned = after.workedHexes.selectedHexes.contains(toggle.target);
  if (before.workedHexes.selectedHexes.contains(toggle.target) == pinned) {
    return null;
  }

  // Automatic assignments and modifiers may offset a tile's own output.
  final old = before.economy.netYield;
  final net = after.economy.netYield;
  return CityWorkedChange(
    pinned: pinned,
    food: net.food - old.food,
    production: net.production - old.production,
    gold: net.gold - old.gold,
    science: after.economy.science.total - before.economy.science.total,
    defense: net.defense - old.defense,
  );
}

bool _sameWorkedCity(
  PlayerMapView player,
  CityWorkedHexOptionsView before,
  CityInspectionView after,
) {
  final owned = player.controlledCityById(before.cityId);
  return owned != null &&
      owned.ownedDetails != null &&
      owned.center == before.center &&
      after.matchesManagement(owned, player.stamp) &&
      after.economy.cityId == owned.id &&
      after.economy.stamp.matches(player.stamp);
}
