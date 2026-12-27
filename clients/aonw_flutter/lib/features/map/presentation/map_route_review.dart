import 'dart:math' show max;

import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';
import 'geometry/odd_q_flat_top_geometry.dart';

typedef MapWithdrawalWindow = ({
  String city,
  int due,
  int exitTurn,
  int margin,
});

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
    int? firstTurn,
    this.firstDangerTurn,
    this.exitTurn,
    this.withdrawalWindow,
    this.avoidsPromise = false,
  }) : _firstTurn = firstTurn,
       simulationTurn = null,
       secondaryFocused = false,
       _shared = _sharedEdges(route, secondary?.route),
       stops = List.unmodifiable(stops),
       threats = Set.unmodifiable(threats),
       withdrawal = Set.unmodifiable(withdrawal);

  MapRouteReview._view(
    MapRouteReview source, {
    this.focusedTurn,
    this.secondaryFocused = false,
    this.simulationTurn,
  }) : _firstTurn = source._firstTurn,
       firstDangerTurn = source.firstDangerTurn,
       exitTurn = source.exitTurn,
       withdrawalWindow = source.withdrawalWindow,
       avoidsPromise = source.avoidsPromise,
       route = source.route,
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
  final int? _firstTurn;
  final int? simulationTurn;

  /// The first visible exposure includes the origin and same-turn crossings.
  final int? firstDangerTurn;

  /// The final departure from any visible danger can be later than the
  /// withdrawal that leaves the least time to honor a particular promise.
  final int? exitTurn;
  final MapWithdrawalWindow? withdrawalWindow;
  final bool avoidsPromise;

  int get firstTurn =>
      _firstTurn ?? stops.last.turn - (route?.estimatedTurns ?? 1) + 1;

  int get lastTurn {
    final other = secondary?.stops.last.turn;
    return other != null && other > stops.last.turn ? other : stops.last.turn;
  }

  /// Seeking can reach a promise deadline even after both units have arrived.
  int get timelineEndTurn {
    final due = withdrawalWindow?.due ?? 0;
    final otherDue = secondary?.withdrawalWindow?.due ?? 0;
    return max(lastTurn, max(due, otherDue));
  }

  /// End-of-turn position. The unit stays at its origin until its first
  /// move and at the destination while a slower alternative catches up.
  MapHexCoordinate positionAt(int turn) {
    for (final stop in stops.reversed) {
      if (stop.turn <= turn) return stop.coordinate;
    }
    return origin;
  }

  /// A single cursor belongs to the pair. Keep the approved geometry and
  /// the secondary plan intact while scrubbing, even on a shared tile.
  MapRouteReview simulate(int? turn) {
    if (secondary == null || turn == simulationTurn) return this;
    if (turn != null && (turn < firstTurn || turn > timelineEndTurn)) {
      return this;
    }
    return MapRouteReview._view(this, simulationTurn: turn);
  }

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
    if (simulationTurn == null &&
        turn == focusedTurn &&
        other == secondaryFocused) {
      return this;
    }
    final plan = other ? this.secondary : this;
    if (plan == null) return this;
    if (turn != null && !plan.stops.any((stop) => stop.turn == turn)) {
      return this;
    }
    return MapRouteReview._view(
      this,
      focusedTurn: turn,
      secondaryFocused: other,
    );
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
