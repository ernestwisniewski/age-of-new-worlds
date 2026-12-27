import '../../map/presentation/map_route_review.dart';
import '../../map/presentation/route_withdrawal_risk.dart';
import '../../map/read_model/map_scene.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'turn_route_alternative.dart';
import 'turn_route_monitor.dart';

/// Project only the exact engine offer reviewed by this recipient. Movement
/// timing counts the current turn as one, even for an exhausted unit.
MapRouteReview? projectRouteReview(
  MapScene scene,
  TurnRouteRisk risk,
  TurnRouteAlternative alternative,
) {
  final player = scene.player;
  if (!alternative.matches(player, risk) ||
      scene.map.contentHash != player.stamp.mapHash) {
    return null;
  }

  bool visible(MapHexCoordinate hex) =>
      scene.map.contains(hex) &&
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
  final origin = risk.unit.coordinate;
  final target = alternative.target;
  if (!visible(origin) || !visible(target)) return null;

  final route = alternative.route;
  if (route != null && !route.steps.every((step) => visible(step.coordinate))) {
    return null;
  }
  final hazards = TurnRouteHazards(player);
  return MapRouteReview(
    route: route,
    origin: origin,
    target: target,
    stops: [
      if (route != null)
        for (final stop in intermediateRouteStops(route, player.turn))
          (coordinate: stop.hex, turn: stop.turn),
      (coordinate: target, turn: player.turn + alternative.proposedTurns - 1),
    ],
    threats: hazards.threatHexes.where(scene.map.contains),
    withdrawal: hazards.withdrawalHexes.where(scene.map.contains),
  );
}
