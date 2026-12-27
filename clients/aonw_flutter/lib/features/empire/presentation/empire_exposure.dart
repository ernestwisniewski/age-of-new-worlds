import '../../diplomacy/read_model/diplomacy_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/empire_overview_view.dart';

/// Owned targets within the engine-reported range of visible hostile units.
/// Exposure does not imply an attack has happened or predict the next turn.
final class EmpireExposure {
  const EmpireExposure._(this.cityIds, this.unitIds);

  static const _none = EmpireExposure._({}, {});

  final Set<String> cityIds;
  final Set<String> unitIds;

  factory EmpireExposure.forPlayer(
    PlayerMapView player,
    EmpireOverviewView view,
  ) {
    if (!view.stamp.matches(player.stamp)) return _none;
    final threats = _visibleThreats(player);
    if (threats.isEmpty) return _none;

    // Keep the overview's ordering and count each member of a stack, even
    // when the city beneath it also appears in the city filter.
    return EmpireExposure._(
      Set.unmodifiable([
        for (final city in view.cities)
          if (threats.contains(player.controlledCityById(city.cityId)?.center))
            city.cityId,
      ]),
      Set.unmodifiable([
        for (final row in view.units)
          if (player.controlledUnitById(row.unitId) case final unit?)
            if (unit.kind == row.kind && threats.contains(unit.coordinate))
              row.unitId,
      ]),
    );
  }

  static Set<MapHexCoordinate> _visibleThreats(PlayerMapView player) {
    // Threatened hexes describe range even for peaceful contacts. Match
    // DiplomacyPolicy::is_hostile using only the recipient's known relations.
    final hostile = {
      for (final relation in player.diplomacy.relations)
        if (relation.status == DiplomaticRelationStatusView.war ||
            relation.status == DiplomaticRelationStatusView.hostile)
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
}
