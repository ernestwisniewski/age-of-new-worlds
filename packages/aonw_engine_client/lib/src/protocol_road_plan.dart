part of 'protocol_query.dart';

/// Engine projection of one proposed road including the worker's origin.
final class AonwRoadPlan {
  AonwRoadPlan({
    required this.destination,
    this.bypass,
    this.restoredUnits = 0,
    required List<AonwCoordinate> path,
    required List<AonwCoordinate> buildHexes,
    required this.turns,
    required this.gold,
    required this.supply,
  }) : path = List.unmodifiable(path),
       buildHexes = List.unmodifiable(buildHexes);

  factory AonwRoadPlan.fromJson(Object? source) {
    final value = readObject(source, 'road plan');
    final isBypass = value.containsKey('bypass');
    requireKeys(value, {
      if (isBypass) ...['bypass', 'restoredUnits'],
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
    final (bypass, restored) = isBypass
        ? _readBypass(value, path.last, build.last)
        : (null, 0);
    return AonwRoadPlan(
      destination: destination,
      bypass: bypass,
      restoredUnits: restored,
      path: path,
      buildHexes: build,
      turns: turns,
      gold: readUnsigned(value['gold'], 'road plan gold'),
      supply: readUnsigned(value['supply'], 'road plan supply'),
    );
  }

  /// The destination city, or the owned supply anchor for a bypass.
  final String destination;

  /// The last new segment of a bypass, included in both lists.
  final AonwCoordinate? bypass;
  final int restoredUnits;
  final List<AonwCoordinate> path;
  final List<AonwCoordinate> buildHexes;
  final int turns;
  final int gold;
  final int supply;
}

(AonwCoordinate, int) _readBypass(
  Map<String, Object?> value,
  AonwCoordinate end,
  AonwCoordinate lastSite,
) {
  final bypass = AonwCoordinate.fromJson(value['bypass']);
  final restored = readUnsigned(value['restoredUnits'], 'restored units');
  if (!bypass.isMapPosition ||
      restored > 4096 ||
      !_sameRoadHex(end, bypass) ||
      !_sameRoadHex(lastSite, bypass)) {
    throw const FormatException('Inconsistent road bypass.');
  }
  return (bypass, restored);
}

bool _sameRoadHex(AonwCoordinate a, AonwCoordinate b) =>
    a.col == b.col && a.row == b.row;

bool _validRoadPath(List<AonwCoordinate> path, List<AonwCoordinate> build) {
  final visited = <(int, int)>{};
  var next = 0;
  for (final hex in path) {
    if (!visited.add((hex.col, hex.row))) return false;
    if (next < build.length && _sameRoadHex(build[next], hex)) {
      next++;
    }
  }
  return next == build.length;
}

List<AonwRoadPlan> _readRoadPlans(Object? source, AonwCoordinate origin) {
  final destinations = <String>{};
  final bypasses = <(int, int)>{};
  return readList(source, 'road plans', (item, _) {
    final plan = AonwRoadPlan.fromJson(item);
    final bypass = plan.bypass;
    final unique = bypass == null
        ? destinations.add(plan.destination)
        : bypasses.add((bypass.col, bypass.row));
    if (!unique ||
        bypasses.length > 3 ||
        !_sameRoadHex(plan.path.first, origin)) {
      throw const FormatException('Invalid road destinations or origin.');
    }
    return plan;
  });
}

enum AonwBypassReviewReason { onTrack, unsafe, unneeded, betterRoute }

/// Current forecast for the unfinished portion of an approved bypass.
final class AonwBypassReview {
  const AonwBypassReview({
    required this.reason,
    required this.turns,
    required this.restoredUnits,
    required this.segments,
  });

  factory AonwBypassReview.fromJson(Object? source) {
    final value = readObject(source, 'bypass review');
    requireKeys(value, const {
      'reason',
      'turns',
      'restoredUnits',
      'segments',
    }, 'bypass review');
    final reason = AonwBypassReviewReason.values.asNameMap()[value['reason']];
    final turns = readUnsigned(value['turns'], 'remaining bypass turns');
    final restored = readUnsigned(value['restoredUnits'], 'restored units');
    final segments = readUnsigned(
      value['segments'],
      'remaining bypass segments',
    );
    if (reason == null ||
        turns == 0 ||
        turns > 0xffffffff ||
        restored > 4096 ||
        segments > 1200) {
      throw const FormatException('Invalid bypass review.');
    }
    return AonwBypassReview(
      reason: reason,
      turns: turns,
      restoredUnits: restored,
      segments: segments,
    );
  }

  final AonwBypassReviewReason reason;
  final int turns;
  final int restoredUnits;
  final int segments;
}

(List<AonwRoadPlan>, AonwBypassReview?) _workerRoads(
  Map<String, Object?> value,
  AonwCoordinate coordinate,
) {
  final plans = value.containsKey('roadPlans')
      ? _readRoadPlans(value['roadPlans'], coordinate)
      : const <AonwRoadPlan>[];
  if (!value.containsKey('bypassReview')) return (plans, null);
  final review = AonwBypassReview.fromJson(value['bypassReview']);
  if (plans.any((plan) => plan.bypass == null) ||
      (review.reason == AonwBypassReviewReason.onTrack && plans.isNotEmpty) ||
      (review.reason == AonwBypassReviewReason.betterRoute && plans.isEmpty)) {
    throw const FormatException('Inconsistent bypass alternatives.');
  }
  return (plans, review);
}
