part of 'protocol_query.dart';

/// Recipient-safe coverage and route for the selected land force.
final class AonwArmySupplyMap {
  AonwArmySupplyMap({
    required List<AonwCoordinate> city,
    required List<AonwCoordinate> road,
    required List<AonwCoordinate> path,
    required List<AonwCoordinate> blockades,
    required List<AonwCoordinate> threatened,
  }) : city = List.unmodifiable(city),
       road = List.unmodifiable(road),
       path = List.unmodifiable(path),
       blockades = List.unmodifiable(blockades),
       threatened = List.unmodifiable(threatened) {
    _checkGroup([city, road]);
    _checkGroup([blockades, threatened]);
    _checkGroup([path]);
    for (var i = 1; i < path.length; i++) {
      if (!_adjacent(path[i - 1], path[i])) {
        throw const FormatException('Non-adjacent AoNW supply path.');
      }
    }
  }

  factory AonwArmySupplyMap.fromJson(Object? source) {
    final value = readObject(source, 'army supply map');
    requireKeys(value, const {
      'city',
      'road',
      'path',
      'blockades',
      'threatened',
    }, 'army supply map');
    return AonwArmySupplyMap(
      city: _layer(value['city']),
      road: _layer(value['road']),
      path: _layer(value['path']),
      blockades: _layer(value['blockades']),
      threatened: _layer(value['threatened']),
    );
  }

  final List<AonwCoordinate> city;
  final List<AonwCoordinate> road;
  final List<AonwCoordinate> path;
  final List<AonwCoordinate> blockades;
  final List<AonwCoordinate> threatened;

  /// Check that the selected source occurs at the declared delivery distance.
  void validateSupply(AonwArmySupply supply) {
    final source = supply.source;
    if (source == null) {
      if (supply.status != AonwArmySupplyStatus.cut && path.isNotEmpty) {
        throw const FormatException('Unexpected AoNW supply path.');
      }
      return;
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

  // On the odd-q grid diagonal neighbors depend on the starting column.
  static bool _adjacent(AonwCoordinate a, AonwCoordinate b) {
    final dc = (a.col - b.col).abs();
    final dr = b.row - a.row;
    if (dc == 0) return dr.abs() == 1;
    return dc == 1 && (dr == 0 || dr == (a.col.isOdd ? 1 : -1));
  }
}
