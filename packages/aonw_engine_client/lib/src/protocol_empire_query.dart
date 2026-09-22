part of 'protocol_query.dart';

final class AonwEmpireOverviewResult extends AonwQueryResult {
  AonwEmpireOverviewResult({
    required this.stamp,
    required this.statistics,
    required List<AonwEmpireUnitSummary> units,
    required List<AonwEmpireCitySummary> cities,
  }) : units = List.unmodifiable(units),
       cities = List.unmodifiable(cities);

  factory AonwEmpireOverviewResult.fromJson(Map<String, Object?> value) {
    requireKeys(value, const {
      'type',
      'stamp',
      'statistics',
      'units',
      'cities',
    }, 'empire overview');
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
      statistics: statistics,
      units: units,
      cities: cities,
    );
  }

  final AonwSessionStamp stamp;
  final AonwEmpireStatistics statistics;
  final List<AonwEmpireUnitSummary> units;
  final List<AonwEmpireCitySummary> cities;
}
