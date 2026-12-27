import '../../map/presentation/visible_hostile_threats.dart';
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
    final threats = visibleHostileThreats(player);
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
}
