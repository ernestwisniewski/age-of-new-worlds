import '../../diplomacy/presentation/withdrawal_promises.dart';
import '../application/map_interaction_state.dart';
import '../read_model/map_view.dart';
import '../read_model/movement_view.dart';
import '../read_model/player_map_view.dart';

/// The first risky stop, with the earliest promise at that stop. A null
/// stopTurn denotes the destination, where the unit could stay indefinitely.
typedef RouteWithdrawalRisk = ({String city, int due, int? stopTurn});

RouteWithdrawalRisk? routeWithdrawalRisk(
  MapInteractionState interaction,
  PlayerMapView player,
) {
  if (interaction.movementPending || player.diplomacy.messages.isEmpty) {
    return null;
  }
  final route = interaction.currentRouteFor(player);
  if (route == null || route.steps.length < 2) return null;
  final promises = WithdrawalPromises.forPlayer(player);
  if (promises.isEmpty) return null;

  final stops = _stops(route, player.turn);
  final nearby = promises.near(stops.containsKey);
  for (final stop in stops.entries) {
    final city = nearby[stop.key]?.first;
    if (city == null) continue;
    final turn = stop.value;
    // The unit may still be here at the next turn boundary. Queued movement
    // and the actual check are resolved by the engine, not by the preview.
    if (turn != null && turn + 1 < city.due) continue;
    return (city: city.name, due: city.due, stopTurn: turn);
  }
  return null;
}

/// Step zero is the origin. Movement costs, roads and exhaustion are
/// already reflected in the engine's one-based turn numbers.
Map<MapHexCoordinate, int?> _stops(RoutePlanView route, int turn) => {
  for (var i = 1; i < route.steps.length - 1; i++)
    if (route.stepTurns[i] != route.stepTurns[i + 1])
      route.steps[i].coordinate: turn + route.stepTurns[i] - 1,
  // An occupied target can require stopping on an adjacent tile.
  route.destination: null,
};
