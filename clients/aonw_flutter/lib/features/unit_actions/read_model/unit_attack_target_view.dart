import '../../combat/read_model/combat_view.dart';
import '../../map/read_model/map_view.dart';

/// One target identity disclosed by the current engine query.
final class UnitAttackTargetView {
  const UnitAttackTargetView({required this.coordinate, required this.target});

  final MapHexCoordinate coordinate;
  final CombatTargetView target;
}
