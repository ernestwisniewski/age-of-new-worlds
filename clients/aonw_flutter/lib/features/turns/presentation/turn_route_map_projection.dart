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
  MapRouteReview project(TurnRouteAlternative plan, {MapRouteReview? other}) {
    final forecast = _forecast(plan, player.turn, hazards);
    return MapRouteReview(
      firstTurn: player.turn,
      firstDangerTurn: forecast?.firstDangerTurn,
      exitTurn: forecast?.exitTurn,
      withdrawalWindow: forecast?.window,
      avoidsPromise:
          risk.promise != null && forecast?.crossesWithdrawal == false,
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
  }

  return project(
    alternative,
    other: secondary == null ? null : project(secondary),
  );
}

typedef _Forecast = ({
  int? firstDangerTurn,
  int? exitTurn,
  MapWithdrawalWindow? window,
  bool crossesWithdrawal,
});

_Forecast? _forecast(
  TurnRouteAlternative plan,
  int firstTurn,
  TurnRouteHazards hazards,
) {
  // A merchant's destination and arrival do not disclose the path there.
  final route = plan.route;
  if (route == null) return null;
  int? firstDanger;
  int? exit;
  MapWithdrawalWindow? window;
  var crossesWithdrawal = false;
  // All accepted destinations are outside the visible danger areas.
  // The step after the last hazardous tile is the final exit, even if a
  // march leaves an area and re-enters it later in the same or another turn.
  for (var i = 0; i + 1 < route.steps.length; i++) {
    final hex = route.steps[i].coordinate;
    if (hazards.safeDestination(hex)) continue;
    firstDanger ??= firstTurn + route.stepTurns[i] - 1;
    final departure = firstTurn + route.stepTurns[i + 1] - 1;
    exit = departure;
    final city = hazards.withdrawalAt(hex);
    if (city == null) continue;
    crossesWithdrawal = true;
    // As in WithdrawalRouteRanking, only the origin and overnight stops
    // can affect a diplomatic check. Crossing a zone is not a late stop.
    if (i > 0 && route.stepTurns[i] == route.stepTurns[i + 1]) continue;
    final margin = city.due - departure;
    if (window == null || margin < window.margin) {
      window = (
        city: city.name,
        due: city.due,
        exitTurn: departure,
        margin: margin,
      );
    }
  }
  return (
    firstDangerTurn: firstDanger,
    exitTurn: exit,
    window: window,
    crossesWithdrawal: crossesWithdrawal,
  );
}
