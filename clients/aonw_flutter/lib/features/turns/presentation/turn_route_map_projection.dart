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
  TurnRouteAlternative alternative, {
  TurnRouteAlternative? secondary,
}) {
  final player = scene.player;
  bool visible(MapHexCoordinate hex) =>
      scene.map.contains(hex) &&
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
  final origin = risk.unit.coordinate;
  if (scene.map.contentHash != player.stamp.mapHash || !visible(origin)) {
    return null;
  }

  bool valid(TurnRouteAlternative plan) =>
      plan.matches(player, risk) &&
      visible(plan.target) &&
      (plan.route?.steps.every((step) => visible(step.coordinate)) ?? true);
  if (!valid(alternative)) return null;
  // The offer has at most one plan per target. Reject stale or duplicate
  // comparisons as a unit so the map and confirmation always agree.
  if (secondary != null &&
      (secondary.target == alternative.target || !valid(secondary))) {
    return null;
  }
  final hazards = TurnRouteHazards(player);
  MapRouteReview project(TurnRouteAlternative plan, {MapRouteReview? other}) =>
      MapRouteReview(
        route: plan.route,
        origin: origin,
        target: plan.target,
        secondary: other,
        stops: [
          if (plan.route case final route?)
            for (final stop in intermediateRouteStops(route, player.turn))
              (coordinate: stop.hex, turn: stop.turn),
          (coordinate: plan.target, turn: player.turn + plan.proposedTurns - 1),
        ],
        threats: hazards.threatHexes.where(scene.map.contains),
        withdrawal: hazards.withdrawalHexes.where(scene.map.contains),
      );
  return project(
    alternative,
    other: secondary == null ? null : project(secondary),
  );
}
