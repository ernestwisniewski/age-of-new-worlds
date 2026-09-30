import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/combat_view.dart';

/// Checks disclosed target identity, without calculating combat legality.
final class CombatTargetViewMapper {
  const CombatTargetViewMapper();

  CombatTargetView target(
    AonwCombatTarget value, {
    required MapView map,
    required PlayerMapView player,
    required MapHexCoordinate coordinate,
  }) {
    if (!map.contains(coordinate) ||
        player.fog.visibilityAt(coordinate) != MapFogVisibilityView.visible) {
      throw const FormatException('Combat target is not currently disclosed.');
    }
    final (id, owner, position, kind) = switch (value) {
      AonwUnitCombatTarget(:final unitId) => (
        unitId,
        player.visibleUnitById(unitId)?.ownerPlayerId,
        player.visibleUnitById(unitId)?.coordinate,
        CombatTargetKindView.unit,
      ),
      AonwCityCombatTarget(:final cityId) => (
        cityId,
        player.cityById(cityId)?.ownerPlayerId,
        player.cityById(cityId)?.center,
        CombatTargetKindView.city,
      ),
    };
    if (id.isEmpty ||
        owner == null ||
        owner == player.actorPlayerId ||
        position != coordinate) {
      throw const FormatException('Combat target identity is inconsistent.');
    }
    return CombatTargetView(kind: kind, id: id);
  }
}
