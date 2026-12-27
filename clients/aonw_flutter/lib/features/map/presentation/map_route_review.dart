import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';

typedef MapRouteStop = ({MapHexCoordinate coordinate, int turn});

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
  }) : stops = List.unmodifiable(stops),
       threats = Set.unmodifiable(threats),
       withdrawal = Set.unmodifiable(withdrawal);

  MapRouteReview._focused(MapRouteReview source, this.focusedTurn)
    : route = source.route,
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

  /// Keep geometry stable when stepping through stops or returning to overview.
  MapRouteReview focus(int? turn) {
    if (turn == focusedTurn) return this;
    if (turn != null && !stops.any((stop) => stop.turn == turn)) return this;
    return MapRouteReview._focused(this, turn);
  }
}
