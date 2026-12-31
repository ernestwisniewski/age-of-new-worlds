part of 'unit_action_options_view_mapper.dart';

/// Validate the engine's projection against the recipient's current map.
final class _ArmySupplyMapMapper {
  const _ArmySupplyMapMapper(this.player, this.map);

  final PlayerMapView player;
  final MapView map;

  ArmySupplyMapView? fromWire(
    AonwUnitActionOptionsResult wire,
    VisibleUnitView unit,
  ) {
    final projection = wire.supplyMap;
    if (projection == null) return null;
    final supply = wire.supply;
    if (supply == null) {
      throw const FormatException('Supply map without selected unit supply.');
    }
    projection.validateSupply(supply, unitId: unit.id);
    final path = projection.path.map(_coordinate).toList();
    _checkPath(path, unit.coordinate);
    final blockers = projection.pathBlockades.map(_blockade).toList();
    // A city's only openable dispatch road may lie beside the direct path.
    if (blockers.isNotEmpty &&
        !path.contains(blockers.first) &&
        !_ownRoad(blockers.first)) {
      throw const FormatException('Unknown dispatch road.');
    }
    return ArmySupplyMapView(
      city: projection.city.map(_known).toSet(),
      road: projection.road.map(_known).toSet(),
      path: path,
      blockades: projection.blockades.map(_blockade).toSet(),
      threatened: projection.threatened.map(_threatened).toSet(),
      disconnectedRoads: projection.disconnectedRoads
          .map(_disconnected)
          .toSet(),
      pathBlockades: blockers,
      cutUnitIds: projection.cutUnitIds.map(_cutUnit).toSet(),
      recovery: _recovery(projection.recovery, unit.coordinate),
    );
  }

  ArmySupplyRecoveryView? _recovery(
    AonwArmySupplyRecovery? route,
    MapHexCoordinate origin,
  ) {
    if (route == null) return null;
    final path = route.path.map(_coordinate).toList();
    if (path.first != origin) {
      throw const FormatException('Supply recovery belongs to another unit.');
    }
    for (final hex in path) {
      if (player.fog.visibilityAt(hex) != MapFogVisibilityView.visible) {
        throw const FormatException('Supply recovery outside current sight.');
      }
      if (hex != origin &&
          (player.unitsAt(hex).isNotEmpty ||
              player.hasVisibleForeignTargetAt(hex))) {
        throw const FormatException('Supply recovery crosses an occupied hex.');
      }
    }
    return ArmySupplyRecoveryView(
      path: path,
      estimatedTurns: route.estimatedTurns,
      totalCostUnits: route.totalCostUnits,
      recoveryPerTurn: route.recoveryPerTurn,
    );
  }

  MapHexCoordinate _coordinate(AonwCoordinate value) {
    final hex = (col: value.col, row: value.row);
    if (!map.contains(hex)) {
      throw const FormatException('Supply hex is outside the map.');
    }
    return hex;
  }

  MapHexCoordinate _known(AonwCoordinate value) {
    final hex = _coordinate(value);
    if (player.fog.visibilityAt(hex) == MapFogVisibilityView.hidden) {
      throw const FormatException('Undiscovered supply coverage.');
    }
    return hex;
  }

  MapHexCoordinate _blockade(AonwCoordinate value) {
    final hex = _coordinate(value);
    if (!_visibleOpponent(hex)) {
      throw const FormatException(
        'Supply blockade without a visible opponent.',
      );
    }
    return hex;
  }

  String _cutUnit(String id) {
    final unit = player.controlledUnitById(id);
    if (unit == null ||
        !unit.needsArmySupply ||
        unit.hasArmySupply ||
        !map.contains(unit.coordinate)) {
      throw const FormatException('Invalid unit in supply disruption.');
    }
    return id;
  }

  MapHexCoordinate _disconnected(AonwCoordinate value) {
    final hex = _known(value);
    if (!_ownRoad(hex)) {
      throw const FormatException('Invalid disconnected road.');
    }
    return hex;
  }

  MapHexCoordinate _threatened(AonwCoordinate value) {
    final hex = _known(value);
    if (!_ownRoad(hex) ||
        player.roadAt(hex)?.network == RoadNetworkStatusView.blockaded ||
        !oddQNeighbors(hex).any(_visibleOpponent)) {
      throw const FormatException('Invalid threat to an owned road.');
    }
    return hex;
  }

  bool _visibleOpponent(MapHexCoordinate hex) =>
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible &&
      player
          .unitsAt(hex)
          .any((unit) => unit.ownerPlayerId != player.actorPlayerId);

  // Network details are private to the builder of an operational segment.
  bool _ownRoad(MapHexCoordinate hex) {
    final road = player.roadAt(hex);
    return road != null &&
        road.network != null &&
        road.condition == TransportConditionView.operational;
  }

  void _checkPath(List<MapHexCoordinate> path, MapHexCoordinate position) {
    if (path.isEmpty) return;
    if (player.cityAt(path.first)?.ownerPlayerId != player.actorPlayerId ||
        path.last != position) {
      throw const FormatException(
        'Supply path endpoints do not match the recipient.',
      );
    }
    // An incomplete fog snapshot may omit both verified, owned endpoints.
    for (var index = 1; index < path.length - 1; index++) {
      final hex = path[index];
      if (player.fog.visibilityAt(hex) == MapFogVisibilityView.hidden &&
          !_ownRoad(hex)) {
        throw const FormatException('Unknown supply path hex.');
      }
    }
  }
}
