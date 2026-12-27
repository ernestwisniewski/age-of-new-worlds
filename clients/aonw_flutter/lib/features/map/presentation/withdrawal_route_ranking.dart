import '../../diplomacy/presentation/withdrawal_promises.dart';
import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';
import 'route_withdrawal_risk.dart';

enum WithdrawalDeadlineRisk { low, tight, high }

/// The smallest time margin across the city's original zone and any other
/// visible promises encountered at turn boundaries.
final class WithdrawalAssessment {
  const WithdrawalAssessment({
    required this.city,
    required this.exitTurn,
    required this.exposedStops,
    required this.firstThreatTurn,
  });

  final WithdrawalCity city;
  final int exitTurn;
  final int exposedStops;
  final int? firstThreatTurn;

  int get margin => city.due - exitTurn;

  // Finishing the previous turn inside a zone leaves no buffer when the
  // deadline arrives. The next move can resolve after a diplomatic check.
  WithdrawalDeadlineRisk get risk => switch (margin) {
    > 0 => WithdrawalDeadlineRisk.low,
    0 => WithdrawalDeadlineRisk.tight,
    _ => WithdrawalDeadlineRisk.high,
  };
}

/// Compares engine-verified routes to destinations outside all known zones.
/// Crossing a zone and leaving it in the same turn does not delay withdrawal.
final class WithdrawalRouteRanking {
  const WithdrawalRouteRanking({
    required this.turn,
    required this.originCity,
    required this.zones,
    required this.threats,
  });

  final int turn;
  final WithdrawalCity originCity;
  final Map<MapHexCoordinate, List<WithdrawalCity>> zones;
  final Set<MapHexCoordinate> threats;

  WithdrawalAssessment assess(RoutePlanView route) {
    var city = originCity;
    var exitTurn = turn + route.stepTurns[1] - 1;
    var exposed = 0;
    int? firstThreat;
    for (final stop in intermediateRouteStops(route, turn)) {
      if (threats.contains(stop.hex)) {
        firstThreat ??= stop.turn;
        exposed++;
      }
      final nearby = zones[stop.hex]?.first;
      if (nearby == null) continue;
      final departure = stop.turn + 1;
      if (nearby.due - departure < city.due - exitTurn) {
        city = nearby;
        exitTurn = departure;
      }
    }
    return WithdrawalAssessment(
      city: city,
      exitTurn: exitTurn,
      exposedStops: exposed,
      firstThreatTurn: firstThreat,
    );
  }

  int compare(RoutePlanView left, RoutePlanView right) {
    final a = assess(left);
    final b = assess(right);
    final risk = a.risk.index.compareTo(b.risk.index);
    if (risk != 0) return risk;
    // When every route is late, minimize the delay first.
    if (a.margin < 0 && a.margin != b.margin) {
      return b.margin.compareTo(a.margin);
    }
    final exposure = a.exposedStops.compareTo(b.exposedStops);
    if (exposure != 0) return exposure;
    final buffer = b.margin.compareTo(a.margin);
    if (buffer != 0) return buffer;
    final turns = left.estimatedTurns.compareTo(right.estimatedTurns);
    if (turns != 0) return turns;
    final cost = left.totalCostUnits.compareTo(right.totalCostUnits);
    if (cost != 0) return cost;
    final col = left.target.col.compareTo(right.target.col);
    return col == 0 ? left.target.row.compareTo(right.target.row) : col;
  }
}
