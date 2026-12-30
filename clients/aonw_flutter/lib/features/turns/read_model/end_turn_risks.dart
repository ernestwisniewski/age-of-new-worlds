import '../../map/read_model/player_map_view.dart';
import 'end_turn_withdrawals.dart';

typedef EndTurnRisk = ({
  VisibleUnitView unit,
  EndTurnWithdrawal? withdrawal,
  ({int current, int maximum})? wounds,
});

/// Keep urgent promises in deadline order. Add one row per wounded unit,
/// combining both warnings if the same unit also has to withdraw.
List<EndTurnRisk> endTurnRisks(PlayerMapView player) {
  final rows = <String, EndTurnRisk>{
    for (final risk in endTurnWithdrawals(player))
      risk.unit.id: (unit: risk.unit, withdrawal: risk, wounds: null),
  };
  for (final unit in player.units) {
    final current = unit.hitPoints;
    final maximum = unit.maximumHitPoints;
    if (current == null ||
        maximum == null ||
        current <= 0 ||
        current >= maximum) {
      continue;
    }
    if (!_outOfSupply(player, unit)) continue;
    rows[unit.id] = (
      unit: unit,
      withdrawal: rows[unit.id]?.withdrawal,
      wounds: (current: current, maximum: maximum),
    );
  }
  return List.unmodifiable(rows.values);
}

// Eligibility comes from the owner's snapshot, including units with no orders
// left. No per-unit queries and no duplicated list of eligible ruleset kinds.
bool _outOfSupply(PlayerMapView player, VisibleUnitView unit) =>
    unit.needsArmySupply &&
    !unit.hasArmySupply &&
    player.controlledUnitById(unit.id) != null &&
    player.fog.visibilityAt(unit.coordinate) == MapFogVisibilityView.visible;
