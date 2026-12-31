import '../../diplomacy/read_model/diplomacy_view.dart';
import 'map_view.dart';
import 'player_map_view.dart';

/// Current hostile attack ranges disclosed to this player.
/// Use [warOnly] for construction, which requires an actual state of war.
Set<MapHexCoordinate> visibleHostileThreats(
  PlayerMapView player, {
  bool warOnly = false,
}) {
  // Threatened hexes describe range even for peaceful contacts. Match
  // DiplomacyPolicy::is_hostile using only the recipient's known relations.
  final hostile = {
    for (final relation in player.diplomacy.relations)
      if (relation.status == DiplomaticRelationStatusView.war ||
          (!warOnly && relation.status == DiplomaticRelationStatusView.hostile))
        relation.counterpartPlayerId,
  };
  if (hostile.isEmpty) return const {};
  bool visible(MapHexCoordinate hex) =>
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
  final threats = <MapHexCoordinate>{};
  for (final unit in player.units) {
    if (unit.ownerPlayerId == player.actorPlayerId ||
        !hostile.contains(unit.ownerPlayerId) ||
        !visible(unit.coordinate)) {
      continue;
    }
    threats.addAll(unit.threatenedHexes.where(visible));
  }
  return threats;
}
