part of 'protocol_query.dart';

/// Recipient-safe coverage and route for the selected land force.
final class AonwArmySupplyMap {
  AonwArmySupplyMap({
    required List<AonwCoordinate> city,
    required List<AonwCoordinate> road,
    required List<AonwCoordinate> path,
    required List<AonwCoordinate> blockades,
    required List<AonwCoordinate> threatened,
    this.recovery,
  }) : city = List.unmodifiable(city),
       road = List.unmodifiable(road),
       path = List.unmodifiable(path),
       blockades = List.unmodifiable(blockades),
       threatened = List.unmodifiable(threatened) {
    _checkGroup([city, road]);
    _checkGroup([blockades, threatened]);
    _checkPath(path);
    if (recovery case final route?) _checkRecovery(route);
  }

  factory AonwArmySupplyMap.fromJson(Object? source) {
    final value = readObject(source, 'army supply map');
    requireKeys(value, {
      'city',
      'road',
      'path',
      'blockades',
      'threatened',
      if (value.containsKey('recovery')) 'recovery',
    }, 'army supply map');
    return AonwArmySupplyMap(
      city: _layer(value['city']),
      road: _layer(value['road']),
      path: _layer(value['path']),
      blockades: _layer(value['blockades']),
      threatened: _layer(value['threatened']),
      recovery: value.containsKey('recovery')
          ? AonwArmySupplyRecovery.fromJson(value['recovery'])
          : null,
    );
  }

  final List<AonwCoordinate> city;
  final List<AonwCoordinate> road;
  final List<AonwCoordinate> path;
  final List<AonwCoordinate> blockades;
  final List<AonwCoordinate> threatened;
  final AonwArmySupplyRecovery? recovery;

  void _checkRecovery(AonwArmySupplyRecovery route) {
    final origin = route.path.first;
    bool covered(AonwCoordinate hex) => city
        .followedBy(road)
        .any((at) => at.col == hex.col && at.row == hex.row);
    if (covered(origin) || !covered(route.target)) {
      throw const FormatException('Invalid AoNW supply recovery endpoints.');
    }
    if (path.isNotEmpty &&
        (path.last.col != origin.col || path.last.row != origin.row)) {
      throw const FormatException('Conflicting AoNW supply path origins.');
    }
    final hazards = {
      for (final hex in blockades.followedBy(threatened)) (hex.col, hex.row),
    };
    for (final hex in route.path.skip(1)) {
      if (hazards.contains((hex.col, hex.row))) {
        throw const FormatException('Unsafe AoNW supply recovery path.');
      }
    }
  }

  /// Check that the selected source occurs at the declared delivery distance.
  void validateSupply(AonwArmySupply supply) {
    final source = supply.source;
    if (source == null) {
      if (supply.status != AonwArmySupplyStatus.cut && path.isNotEmpty) {
        throw const FormatException('Unexpected AoNW supply path.');
      }
      return;
    }
    if (recovery != null) {
      throw const FormatException('AoNW supplied unit cannot need recovery.');
    }
    final index = path.length - 1 - supply.distance!;
    if (index < 0 ||
        path[index].col != source.col ||
        path[index].row != source.row ||
        (supply.status == AonwArmySupplyStatus.city && index != 0)) {
      throw const FormatException('AoNW supply path misses its source.');
    }
  }

  static const _limit = 1200;

  static List<AonwCoordinate> _layer(Object? raw) {
    if (raw is! List<Object?> || raw.length > _limit) {
      throw const FormatException('Invalid AoNW supply layer size.');
    }
    return raw.map(AonwCoordinate.fromJson).toList(growable: false);
  }

  static void _checkGroup(List<List<AonwCoordinate>> layers) {
    final seen = <(int, int)>{};
    for (final layer in layers) {
      if (seen.length + layer.length > _limit) {
        throw const FormatException('Oversized AoNW supply map.');
      }
      for (final hex in layer) {
        if (!AonwArmySupply._isMapIndex(hex.col) ||
            !AonwArmySupply._isMapIndex(hex.row) ||
            !seen.add((hex.col, hex.row))) {
          throw const FormatException('Invalid or repeated AoNW supply hex.');
        }
      }
    }
  }

  static void _checkPath(List<AonwCoordinate> path) {
    _checkGroup([path]);
    for (var i = 1; i < path.length; i++) {
      if (!_adjacent(path[i - 1], path[i])) {
        throw const FormatException('Non-adjacent AoNW supply path.');
      }
    }
  }

  // On the odd-q grid diagonal neighbors depend on the starting column.
  static bool _adjacent(AonwCoordinate a, AonwCoordinate b) {
    final dc = (a.col - b.col).abs();
    final dr = b.row - a.row;
    if (dc == 0) return dr.abs() == 1;
    return dc == 1 && (dr == 0 || dr == (a.col.isOdd ? 1 : -1));
  }
}

/// A return to coverage proposed by the engine, never an issued order.
final class AonwArmySupplyRecovery {
  AonwArmySupplyRecovery({
    required List<AonwCoordinate> path,
    required this.estimatedTurns,
    required this.totalCostUnits,
    required this.recoveryPerTurn,
  }) : path = List.unmodifiable(path) {
    AonwArmySupplyMap._checkPath(path);
    final moves = path.length - 1;
    if (estimatedTurns < 1 ||
        estimatedTurns > moves ||
        totalCostUnits < moves ||
        totalCostUnits > 0xffffffff ||
        recoveryPerTurn != 2) {
      throw const FormatException('Inconsistent AoNW supply recovery route.');
    }
  }

  factory AonwArmySupplyRecovery.fromJson(Object? source) {
    final value = readObject(source, 'army supply recovery');
    requireKeys(value, const {
      'path',
      'estimatedTurns',
      'totalCostUnits',
      'recoveryPerTurn',
    }, 'army supply recovery');
    return AonwArmySupplyRecovery(
      path: AonwArmySupplyMap._layer(value['path']),
      estimatedTurns: readUnsigned(value['estimatedTurns'], 'recovery turns'),
      totalCostUnits: readUnsigned(value['totalCostUnits'], 'recovery cost'),
      recoveryPerTurn: readUnsigned(value['recoveryPerTurn'], 'army recovery'),
    );
  }

  final List<AonwCoordinate> path;
  final int estimatedTurns;
  final int totalCostUnits;
  final int recoveryPerTurn;
  AonwCoordinate get target => path.last;
}
