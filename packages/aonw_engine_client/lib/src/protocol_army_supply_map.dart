part of 'protocol_query.dart';

/// Recipient-safe coverage and route for the selected land force.
final class AonwArmySupplyMap {
  AonwArmySupplyMap({
    required List<AonwCoordinate> city,
    required List<AonwCoordinate> road,
    required List<AonwCoordinate> path,
    required List<AonwCoordinate> blockades,
    required List<AonwCoordinate> threatened,
    List<String> cutUnitIds = const [],
    List<AonwCoordinate> disconnectedRoads = const [],
    List<AonwCoordinate> pathBlockades = const [],
    this.recovery,
  }) : city = List.unmodifiable(city),
       road = List.unmodifiable(road),
       path = List.unmodifiable(path),
       blockades = List.unmodifiable(blockades),
       threatened = List.unmodifiable(threatened),
       cutUnitIds = List.unmodifiable(cutUnitIds),
       disconnectedRoads = List.unmodifiable(disconnectedRoads),
       pathBlockades = List.unmodifiable(pathBlockades) {
    _checkGroup([city, road]);
    _checkGroup([blockades, threatened]);
    _checkPath(path);
    _checkGroup([disconnectedRoads, threatened]);
    _checkGroup([pathBlockades]);
    _checkCutUnits(cutUnitIds);
    if (pathBlockades.isNotEmpty) _checkBlockades();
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
      if (value.containsKey('cutUnitIds')) 'cutUnitIds',
      if (value.containsKey('disconnectedRoads')) 'disconnectedRoads',
      if (value.containsKey('pathBlockades')) 'pathBlockades',
      if (value.containsKey('recovery')) 'recovery',
    }, 'army supply map');
    return AonwArmySupplyMap(
      city: _layer(value['city']),
      road: _layer(value['road']),
      path: _layer(value['path']),
      blockades: _layer(value['blockades']),
      threatened: _layer(value['threatened']),
      cutUnitIds: value.containsKey('cutUnitIds')
          ? readList(
              value['cutUnitIds'],
              'cut units',
              (id, _) => readString(id, 'cut unit id'),
            )
          : const [],
      disconnectedRoads: value.containsKey('disconnectedRoads')
          ? _layer(value['disconnectedRoads'])
          : const [],
      pathBlockades: value.containsKey('pathBlockades')
          ? _layer(value['pathBlockades'])
          : const [],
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

  /// All owned units without delivery because of a visible blockade.
  final List<String> cutUnitIds;

  /// Owned roads disconnected from their dispatch network.
  final List<AonwCoordinate> disconnectedRoads;

  /// Blockers of the selected route, including the dispatch road if needed.
  final List<AonwCoordinate> pathBlockades;
  final AonwArmySupplyRecovery? recovery;

  static void _checkCutUnits(List<String> ids) {
    final seen = <String>{};
    if (ids.length > 4096 ||
        ids.any(
          (id) =>
              // Rust's Unicode White_Space excludes the byte order mark.
              (id.trim().isEmpty && !id.contains('\uFEFF')) ||
              utf8.encode(id).length > 128 ||
              !seen.add(id),
        )) {
      throw const FormatException('Invalid AoNW cut unit identifiers.');
    }
  }

  void _checkBlockades() {
    if (path.isEmpty) {
      throw const FormatException('AoNW supply blockade without a path.');
    }
    final visible = {for (final h in blockades) (h.col, h.row)};
    if (!pathBlockades.every((h) => visible.contains((h.col, h.row)))) {
      throw const FormatException('Unknown AoNW supply blockade.');
    }
    _checkBlockadeOrder();
  }

  void _checkBlockadeOrder() {
    final order = {for (final (i, h) in path.indexed) (h.col, h.row): i};
    var previous = -1;
    for (final (index, hex) in pathBlockades.indexed) {
      final step = order[(hex.col, hex.row)];
      // Only a blocked dispatch road can lie beside the delivery path.
      if (step == null && index == 0 && _adjacent(path.first, hex)) continue;
      if (step == null || step <= previous) {
        throw const FormatException('Invalid AoNW supply blockade order.');
      }
      previous = step;
    }
  }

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

  void _checkSelectedUnit(AonwArmySupply supply, String? unitId) {
    final cut = supply.status == AonwArmySupplyStatus.cut;
    if ((!cut && pathBlockades.isNotEmpty) ||
        (unitId != null &&
            cutUnitIds.isNotEmpty &&
            cutUnitIds.contains(unitId) != cut)) {
      throw const FormatException('Inconsistent AoNW supply disruption.');
    }
  }

  /// Check the selected delivery source, route and roster against the report.
  void validateSupply(AonwArmySupply supply, {String? unitId}) {
    _checkSelectedUnit(supply, unitId);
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
