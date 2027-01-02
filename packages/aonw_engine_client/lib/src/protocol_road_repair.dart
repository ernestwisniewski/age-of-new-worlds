part of 'protocol_query.dart';

/// A revision-bound offer to restore a single owned road segment.
final class AonwRoadRepairPlan {
  AonwRoadRepairPlan({
    required List<AonwCoordinate> path,
    required this.turns,
    required this.cities,
    required this.units,
  }) : path = List.unmodifiable(path);

  factory AonwRoadRepairPlan.fromJson(Object? source, AonwCoordinate origin) {
    final value = readObject(source, 'road repair');
    requireKeys(value, const {
      'path',
      'turns',
      'cities',
      'units',
    }, 'road repair');
    final path = readRepairPath(value['path'], origin);
    final turns = readUnsigned(value['turns'], 'turns to repair');
    final cities = readUnsigned(value['cities'], 'reconnected cities');
    final units = readUnsigned(value['units'], 'resupplied units');
    if (turns != path.length - 1 || cities > 0xffffffff || units > 4096) {
      throw const FormatException('Inconsistent repair forecast.');
    }
    return AonwRoadRepairPlan(
      path: path,
      turns: turns,
      cities: cities,
      units: units,
    );
  }

  final List<AonwCoordinate> path;
  final int turns;
  final int cities;
  final int units;
  AonwCoordinate get endpoint => path.last;
}

List<AonwRoadRepairPlan> _repairPlans(
  Map<String, Object?> value,
  AonwCoordinate origin,
) {
  if (!value.containsKey('repairPlans')) return const [];
  final plans = value['repairPlans'];
  if (plans is! List ||
      plans.isEmpty ||
      plans.length > 8 ||
      value.containsKey('bypassReview')) {
    throw const FormatException('Invalid worker repair offers.');
  }
  final endpoints = <(int, int)>{};
  return readList(plans, 'repair offers', (item, _) {
    final plan = AonwRoadRepairPlan.fromJson(item, origin);
    if (!endpoints.add((plan.endpoint.col, plan.endpoint.row))) {
      throw const FormatException('Duplicate repair destination.');
    }
    return plan;
  });
}
