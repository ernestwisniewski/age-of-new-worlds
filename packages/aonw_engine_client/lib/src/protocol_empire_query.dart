part of 'protocol_query.dart';

final class AonwEmpireOverviewResult extends AonwQueryResult {
  AonwEmpireOverviewResult({
    required this.stamp,
    required this.movementUnitsPerPoint,
    required this.statistics,
    required List<AonwEmpireUnitSummary> units,
    required List<AonwEmpireCitySummary> cities,
  }) : units = List.unmodifiable(units),
       cities = List.unmodifiable(cities);

  factory AonwEmpireOverviewResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'movementUnitsPerPoint',
      'statistics',
      'units',
      'cities',
    }, 'empire overview');
    final scale = readUnsigned(
      value['movementUnitsPerPoint'],
      'empire movement scale',
    );
    if (scale == 0)
      throw const FormatException('Invalid empire movement scale.');
    final statistics = AonwEmpireStatistics.fromJson(value['statistics']);
    final units = readList(
      value['units'],
      'empire units',
      (item, _) => AonwEmpireUnitSummary.fromJson(item),
    );
    final cities = readList(
      value['cities'],
      'empire cities',
      (item, _) => AonwEmpireCitySummary.fromJson(item),
    );
    if (statistics.units != units.length ||
        statistics.cities != cities.length ||
        units.map((u) => u.unitId).toSet().length != units.length ||
        cities.map((c) => c.cityId).toSet().length != cities.length ||
        statistics.readyUnits +
                statistics.orderedUnits +
                statistics.waitingUnits !=
            statistics.units) {
      throw const FormatException('Empire response census is inconsistent.');
    }
    return AonwEmpireOverviewResult(
      stamp: AonwSessionStamp.fromJson(value['stamp']),
      movementUnitsPerPoint: scale,
      statistics: statistics,
      units: units,
      cities: cities,
    );
  }

  final AonwSessionStamp stamp;
  final int movementUnitsPerPoint;
  final AonwEmpireStatistics statistics;
  final List<AonwEmpireUnitSummary> units;
  final List<AonwEmpireCitySummary> cities;
}
