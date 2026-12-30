import '../../map/read_model/map_view.dart';

enum ArmySupplyStatusView { city, road, cut, noRoad, outOfRange }

/// Supply facts returned with the selected unit's actions.
final class ArmySupplyView {
  const ArmySupplyView({
    required this.status,
    required this.source,
    required this.distance,
    required this.range,
    required this.recoveryPerTurn,
  });

  final ArmySupplyStatusView status;
  final MapHexCoordinate? source;
  final int? distance;
  final int? range;
  final int recoveryPerTurn;
}
