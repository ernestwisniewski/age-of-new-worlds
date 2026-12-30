part of 'protocol_query.dart';

enum AonwArmySupplyStatus { city, road, cut, noRoad, outOfRange }

/// Supply facts for the selected unit at the enclosing query revision.
final class AonwArmySupply {
  AonwArmySupply({
    required this.status,
    required this.source,
    required this.distance,
    required this.range,
    required this.recoveryPerTurn,
  }) {
    final valid = switch (status) {
      AonwArmySupplyStatus.city => _hasDelivery(2),
      AonwArmySupplyStatus.road => _hasDelivery(1),
      AonwArmySupplyStatus.cut ||
      AonwArmySupplyStatus.noRoad ||
      AonwArmySupplyStatus.outOfRange =>
        source == null &&
            distance == null &&
            range == null &&
            recoveryPerTurn == 1,
    };
    if (!valid) {
      throw const FormatException('Inconsistent AoNW army supply.');
    }
  }

  factory AonwArmySupply.fromJson(Object? source) {
    final value = readObject(source, 'army supply');
    requireKeys(value, const {
      'status',
      'source',
      'distance',
      'range',
      'recoveryPerTurn',
    }, 'army supply');
    return AonwArmySupply(
      status: switch (value['status']) {
        'city' => AonwArmySupplyStatus.city,
        'road' => AonwArmySupplyStatus.road,
        'cut' => AonwArmySupplyStatus.cut,
        'noRoad' => AonwArmySupplyStatus.noRoad,
        'outOfRange' => AonwArmySupplyStatus.outOfRange,
        _ => throw const FormatException('Invalid AoNW army supply status.'),
      },
      source: value['source'] == null
          ? null
          : AonwCoordinate.fromJson(value['source']),
      distance: value['distance'] == null
          ? null
          : readUnsigned(value['distance'], 'army supply distance'),
      range: value['range'] == null
          ? null
          : readUnsigned(value['range'], 'army supply range'),
      recoveryPerTurn: readUnsigned(value['recoveryPerTurn'], 'army recovery'),
    );
  }

  final AonwArmySupplyStatus status;
  final AonwCoordinate? source;
  final int? distance;
  final int? range;
  final int recoveryPerTurn;

  bool _hasDelivery(int expectedRange) {
    final hex = source;
    final steps = distance;
    return hex != null &&
        _isMapIndex(hex.col) &&
        _isMapIndex(hex.row) &&
        steps != null &&
        steps >= 0 &&
        steps <= expectedRange &&
        range == expectedRange &&
        recoveryPerTurn == 2;
  }

  static bool _isMapIndex(int value) => value >= 0 && value <= 0x7fffffff;
}
