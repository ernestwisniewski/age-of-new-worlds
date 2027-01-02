part of 'protocol_query.dart';

/// The worker starts at the first coordinate and repairs the last one.
sealed class AonwRepairPlan {
  AonwRepairPlan({required List<AonwCoordinate> path, required this.turns})
    : path = List.unmodifiable(path);

  final List<AonwCoordinate> path;
  final int turns;
  AonwCoordinate get endpoint => path.last;
}

final class AonwRoadRepairPlan extends AonwRepairPlan {
  AonwRoadRepairPlan({
    required super.path,
    required super.turns,
    required this.cities,
    required this.units,
  });

  factory AonwRoadRepairPlan.fromJson(Object? source, AonwCoordinate origin) {
    final value = readObject(source, 'road repair');
    requireKeys(value, const {
      'path',
      'turns',
      'cities',
      'units',
    }, 'road repair');
    final (path, turns) = _repairTrip(value, origin);
    final cities = readUnsigned(value['cities'], 'reconnected cities');
    final units = readUnsigned(value['units'], 'resupplied units');
    if (cities > 0xffffffff || units > 4096) {
      throw const FormatException('Inconsistent road repair forecast.');
    }
    return AonwRoadRepairPlan(
      path: path,
      turns: turns,
      cities: cities,
      units: units,
    );
  }

  final int cities;
  final int units;
}

final class AonwImprovementRepairPlan extends AonwRepairPlan {
  AonwImprovementRepairPlan({
    required super.path,
    required super.turns,
    required this.impact,
    required this.shortage,
  });

  factory AonwImprovementRepairPlan.fromJson(
    Object? source,
    AonwCoordinate origin,
  ) {
    final value = readObject(source, 'improvement repair');
    requireKeys(value, const {
      'path',
      'turns',
      'impact',
      'shortage',
    }, 'improvement repair');
    final (path, turns) = _repairTrip(value, origin);
    final impact = AonwImprovementImpact.fromJson(value['impact']);
    final shortage = readBool(value['shortage'], 'resource shortage');
    if (!impact.repair || (shortage && impact.resource == null)) {
      throw const FormatException('Inconsistent improvement repair forecast.');
    }
    return AonwImprovementRepairPlan(
      path: path,
      turns: turns,
      impact: impact,
      shortage: shortage,
    );
  }

  final AonwImprovementImpact impact;

  /// The restored extractor would help with an existing resource shortfall.
  final bool shortage;
}

(List<AonwCoordinate>, int) _repairTrip(
  Map<String, Object?> value,
  AonwCoordinate origin,
) {
  final path = readRepairPath(value['path'], origin);
  final turns = readUnsigned(value['turns'], 'turns to repair');
  if (turns != path.length - 1) {
    throw const FormatException('Inconsistent repair duration.');
  }
  return (path, turns);
}

List<T> _repairPlans<T extends AonwRepairPlan>(
  Map<String, Object?> value,
  AonwCoordinate origin,
  String key,
  T Function(Object?, AonwCoordinate) read,
) {
  if (!value.containsKey(key)) return const [];
  final plans = value[key];
  if (plans is! List ||
      plans.isEmpty ||
      plans.length > 8 ||
      value.containsKey('bypassReview')) {
    throw const FormatException('Invalid worker repair offers.');
  }
  // The same site can have a damaged road and improvement, one per layer.
  final endpoints = <(int, int)>{};
  return readList(plans, 'repair offers', (item, _) {
    final plan = read(item, origin);
    if (!endpoints.add((plan.endpoint.col, plan.endpoint.row))) {
      throw const FormatException('Duplicate repair destination.');
    }
    return plan;
  });
}
