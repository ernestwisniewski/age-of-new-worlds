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

/// Supply coverage and optional delivery path at the selected unit's revision.
final class ArmySupplyMapView {
  ArmySupplyMapView({
    required Set<MapHexCoordinate> city,
    required Set<MapHexCoordinate> road,
    required List<MapHexCoordinate> path,
    required Set<MapHexCoordinate> blockades,
    required Set<MapHexCoordinate> threatened,
    this.recovery,
  }) : city = Set.unmodifiable(city),
       road = Set.unmodifiable(road),
       path = List.unmodifiable(path),
       blockades = Set.unmodifiable(blockades),
       threatened = Set.unmodifiable(threatened);

  final Set<MapHexCoordinate> city;
  final Set<MapHexCoordinate> road;
  final List<MapHexCoordinate> path;
  final Set<MapHexCoordinate> blockades;
  final Set<MapHexCoordinate> threatened;
  final ArmySupplyRecoveryView? recovery;
}

/// The proposed path begins at the selected unit and ends in supplied land.
final class ArmySupplyRecoveryView {
  ArmySupplyRecoveryView({
    required List<MapHexCoordinate> path,
    required this.estimatedTurns,
    required this.totalCostUnits,
    required this.recoveryPerTurn,
  }) : assert(path.length >= 2),
       path = List.unmodifiable(path);

  final List<MapHexCoordinate> path;
  final int estimatedTurns;
  final int totalCostUnits;
  final int recoveryPerTurn;
  MapHexCoordinate get target => path.last;
}
