import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/combat_view.dart';

/// Checks that a native preview still refers to the disclosed recipient view.
bool combatPreviewIsCurrent(CombatPreviewView preview, PlayerMapView player) =>
    (
          preview.stamp.revision,
          preview.stamp.stateDigest,
          preview.stamp.mapHash,
          preview.stamp.rulesetHash,
        ) ==
        (
          player.stamp.revision,
          player.stamp.stateDigest,
          player.stamp.mapHash,
          player.stamp.rulesetHash,
        ) &&
    player.controlledUnitById(preview.attackerUnitId) != null &&
    combatTargetIsDisclosed(player, preview.target, preview.defenderCoordinate);

bool combatTargetIsDisclosed(
  PlayerMapView player,
  CombatTargetView target,
  MapHexCoordinate coordinate,
) {
  if (player.fog.visibilityAt(coordinate) != MapFogVisibilityView.visible) {
    return false;
  }
  switch (target.kind) {
    case CombatTargetKindView.unit:
      final unit = player.visibleUnitById(target.id);
      return unit != null &&
          unit.ownerPlayerId != player.actorPlayerId &&
          unit.coordinate == coordinate;
    case CombatTargetKindView.city:
      final city = player.cityById(target.id);
      return city != null &&
          city.ownerPlayerId != player.actorPlayerId &&
          city.center == coordinate;
  }
}
