part of 'protocol_query.dart';

/// Engine projection of one proposed road including the worker's origin.
final class AonwRoadPlan {
  AonwRoadPlan({
    required this.destination,
    required List<AonwCoordinate> path,
    required List<AonwCoordinate> buildHexes,
    required this.turns,
    required this.gold,
    required this.supply,
  }) : path = List.unmodifiable(path),
       buildHexes = List.unmodifiable(buildHexes);

  factory AonwRoadPlan.fromJson(Object? source) {
    final value = readObject(source, 'road plan');
    requireKeys(value, const {
      'destination',
      'path',
      'buildHexes',
      'turns',
      'gold',
      'supply',
    }, 'road plan');
    final destination = readString(value['destination'], 'road destination');
    final path = readList(
      value['path'],
      'road path',
      (item, _) => AonwCoordinate.fromJson(item),
    );
    final build = readList(
      value['buildHexes'],
      'road build hexes',
      (item, _) => AonwCoordinate.fromJson(item),
    );
    final turns = readUnsigned(value['turns'], 'road plan turns');
    if (destination.trim().isEmpty ||
        build.isEmpty ||
        turns == 0 ||
        !_validRoadPath(path, build)) {
      throw const FormatException('Inconsistent road plan.');
    }
    return AonwRoadPlan(
      destination: destination,
      path: path,
      buildHexes: build,
      turns: turns,
      gold: readUnsigned(value['gold'], 'road plan gold'),
      supply: readUnsigned(value['supply'], 'road plan supply'),
    );
  }

  final String destination;
  final List<AonwCoordinate> path;
  final List<AonwCoordinate> buildHexes;
  final int turns;
  final int gold;
  final int supply;
}

bool _validRoadPath(List<AonwCoordinate> path, List<AonwCoordinate> build) {
  final visited = <(int, int)>{};
  var next = 0;
  for (final hex in path) {
    if (!visited.add((hex.col, hex.row))) return false;
    if (next < build.length &&
        build[next].col == hex.col &&
        build[next].row == hex.row) {
      next++;
    }
  }
  return next == build.length;
}

List<AonwRoadPlan> _readRoadPlans(Object? source, AonwCoordinate origin) {
  final destinations = <String>{};
  return readList(source, 'road plans', (item, _) {
    final plan = AonwRoadPlan.fromJson(item);
    if (!destinations.add(plan.destination) ||
        plan.path.first.col != origin.col ||
        plan.path.first.row != origin.row) {
      throw const FormatException(
        'Duplicate road destination or mismatched origin.',
      );
    }
    return plan;
  });
}
