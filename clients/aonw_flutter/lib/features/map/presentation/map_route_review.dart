import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';
import 'geometry/odd_q_flat_top_geometry.dart';

typedef MapRouteStop = ({MapHexCoordinate coordinate, int turn});

/// These levels describe visible exposure. A stop inside a withdrawal
/// zone may still leave enough time to keep the promise.
enum MapStopRisk {
  clear,
  nearby,
  withdrawal,
  threat;

  static MapStopRisk at(
    MapHexCoordinate hex, {
    required bool Function(MapHexCoordinate) threatened,
    required bool Function(MapHexCoordinate) inWithdrawal,
  }) {
    if (threatened(hex)) return threat;
    if (inWithdrawal(hex)) return withdrawal;
    for (final neighbor in AonwOddQFlatTopGeometry.adjacent(hex)) {
      if (threatened(neighbor) || inWithdrawal(neighbor)) return nearby;
    }
    return clear;
  }
}

/// The visible geometry of a proposed order, separate from the live selection.
/// Merchant offers disclose a destination and arrival turn but no path.
final class MapRouteReview {
  MapRouteReview({
    required this.route,
    required this.origin,
    required this.target,
    required Iterable<MapRouteStop> stops,
    required Iterable<MapHexCoordinate> threats,
    required Iterable<MapHexCoordinate> withdrawal,
    this.focusedTurn,
    this.secondary,
  }) : secondaryFocused = false,
       _shared = _sharedEdges(route, secondary?.route),
       stops = List.unmodifiable(stops),
       threats = Set.unmodifiable(threats),
       withdrawal = Set.unmodifiable(withdrawal);

  MapRouteReview._focused(
    MapRouteReview source,
    this.focusedTurn,
    this.secondaryFocused,
  ) : route = source.route,
      secondary = source.secondary,
      _shared = source._shared,
      origin = source.origin,
      target = source.target,
      stops = source.stops,
      threats = source.threats,
      withdrawal = source.withdrawal;

  final RoutePlanView? route;
  final MapHexCoordinate origin;
  final MapHexCoordinate target;
  final List<MapRouteStop> stops;
  final Set<MapHexCoordinate> threats;
  final Set<MapHexCoordinate> withdrawal;
  final int? focusedTurn;
  final MapRouteReview? secondary;
  final bool secondaryFocused;
  final Set<_Edge> _shared;

  bool get hasSharedEdges => _shared.isNotEmpty;

  bool sharesEdge(MapHexCoordinate a, MapHexCoordinate b) =>
      _shared.contains(_edge(a, b));

  MapStopRisk riskAt(MapRouteStop stop) => MapStopRisk.at(
    stop.coordinate,
    threatened: threats.contains,
    inWithdrawal: withdrawal.contains,
  );

  /// Keep geometry stable when stepping through stops or returning to overview.
  MapRouteReview focus(int? turn, {bool secondary = false}) {
    final other = secondary && turn != null;
    if (turn == focusedTurn && other == secondaryFocused) return this;
    final plan = other ? this.secondary : this;
    if (plan == null) return this;
    if (turn != null && !plan.stops.any((stop) => stop.turn == turn)) {
      return this;
    }
    return MapRouteReview._focused(this, turn, other);
  }
}

typedef _Edge = (MapHexCoordinate, MapHexCoordinate);

// Normalize direction so either itinerary can traverse the same stretch
// in reverse. A single crossing tile never constitutes a shared stretch.
_Edge _edge(MapHexCoordinate a, MapHexCoordinate b) =>
    a.col < b.col || (a.col == b.col && a.row < b.row) ? (a, b) : (b, a);

Set<_Edge> _sharedEdges(RoutePlanView? first, RoutePlanView? second) {
  if (first == null || second == null) return const {};
  Iterable<_Edge> edges(RoutePlanView plan) sync* {
    final steps = plan.steps;
    for (var i = 1; i < steps.length; i++) {
      yield _edge(steps[i - 1].coordinate, steps[i].coordinate);
    }
  }

  final shared = edges(first).toSet();
  shared.retainAll(edges(second));
  return shared;
}
