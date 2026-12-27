import '../../logistics/read_model/unit_logistics_view.dart';
import '../../map/presentation/geometry/odd_q_flat_top_geometry.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/movement_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/stored_unit_route_view.dart';
import 'turn_route_monitor.dart';

enum TurnRoutePriority { safety, speed, cost }

/// Both columns count the current calendar turn and exclude completed steps.
final class TurnRouteAlternative {
  const TurnRouteAlternative._({
    required PlayerMapView recipient,
    required TurnRouteRisk risk,
    required this.route,
    required this.cityId,
    required this.target,
    required this.currentCostUnits,
    required this.currentTurns,
    required this.proposedCostUnits,
    required this.proposedTurns,
    required this.nearDangerStops,
    required this.targetDistance,
  }) : _recipient = recipient,
       _risk = risk;

  final PlayerMapView _recipient;
  final TurnRouteRisk _risk;

  final RoutePlanView? route;
  final String? cityId;
  final MapHexCoordinate target;
  final int currentCostUnits;
  final int currentTurns;
  final int proposedCostUnits;
  final int proposedTurns;
  final int nearDangerStops;
  final int targetDistance;

  bool get changedTarget => targetDistance != 0;

  // Merchant destinations carry no route stamp or unit ID of their own.
  // Never reuse a choice for a new snapshot, even at the same revision.
  bool matches(PlayerMapView recipient, TurnRouteRisk risk) =>
      identical(recipient, _recipient) && risk == _risk;
}

bool _merchant(VisibleUnitView unit) =>
    unit.kind == VisibleUnitKind.merchant || unit.merchantRoute != null;

/// Recheck the intended destination first. A changed road or blocker may
/// already have changed the engine's preferred path. Reserve two probes for
/// exits near the unit in case all paths to the far end share a risky stop.
List<MapHexCoordinate> routeChangeTargets(
  MapView map,
  PlayerMapView player,
  TurnRouteRisk risk,
) {
  final unit = risk.unit;
  final order = unit.queuedRoute;
  if (order == null || _merchant(unit) || !_currentUnit(player, unit)) {
    return const [];
  }
  final hazards = TurnRouteHazards(player);
  bool visible(MapHexCoordinate hex) =>
      map.contains(hex) &&
      player.fog.visibilityAt(hex) == MapFogVisibilityView.visible;
  bool open(MapHexCoordinate hex) =>
      _vacant(player, hex) && hazards.safeDestination(hex);

  final nearTarget = _nearby(order.target, visible, open);
  final nearUnit = _nearby(unit.coordinate, visible, open);
  return List.unmodifiable(
    {
      ...nearTarget.take(6),
      ...nearUnit.take(2),
      ...nearTarget,
      ...nearUnit,
    }.take(8),
  );
}

List<MapHexCoordinate> _nearby(
  MapHexCoordinate center,
  bool Function(MapHexCoordinate) visible,
  bool Function(MapHexCoordinate) open,
) {
  final seen = {center};
  var ring = {center};
  final results = <MapHexCoordinate>[];
  for (var depth = 0; depth <= 8 && ring.isNotEmpty; depth++) {
    for (final hex in ring.where(visible).where(open)) {
      results.add(hex);
      if (results.length == 8) return results;
    }
    ring = ring
        .expand(AonwOddQFlatTopGeometry.adjacent)
        .where(seen.add)
        .where(visible)
        .toSet();
  }
  return results;
}

bool _currentUnit(PlayerMapView player, VisibleUnitView unit) =>
    identical(player.controlledUnitById(unit.id), unit) &&
    player.fog.visibilityAt(unit.coordinate) == MapFogVisibilityView.visible;

bool _vacant(PlayerMapView player, MapHexCoordinate hex) =>
    player.controlledUnitAt(hex) == null &&
    !player.hasVisibleForeignTargetAt(hex);

bool _currentLogistics(
  PlayerMapView player,
  VisibleUnitView unit,
  UnitLogisticsOptionsView logistics,
) =>
    _currentUnit(player, unit) &&
    logistics.unitId == unit.id &&
    player.stamp.matches(logistics.stamp) &&
    logistics.movementUnitsPerPoint > 0;

List<TurnRouteAlternative> saferRoutes(
  PlayerMapView player,
  TurnRouteRisk risk,
  List<RoutePlanView> routes,
  UnitLogisticsOptionsView logistics,
) {
  final unit = risk.unit;
  final order = unit.queuedRoute ?? unit.merchantRoute;
  if (order == null || !_currentLogistics(player, unit, logistics)) {
    return const [];
  }
  final start = storedRouteStart(unit, order);
  if (start == null) return const [];
  final hazards = TurnRouteHazards(player);
  if (hazards.assess(unit, order.steps, order.stepTurns, start) == null) {
    return const [];
  }

  final choices = _merchant(unit)
      ? _cityChoices(player, unit, hazards, logistics, order)
      : _marchChoices(player, unit, hazards, routes);
  final remainingCost =
      order.steps.last.cumulativeCostUnits -
      order.steps[start].cumulativeCostUnits;
  final seen = <MapHexCoordinate>{};
  return rankTurnRoutes([
    for (final choice in choices)
      if (seen.add(choice.target))
        TurnRouteAlternative._(
          recipient: player,
          risk: risk,
          route: choice.route,
          cityId: choice.city,
          target: choice.target,
          targetDistance: _distance(order.target, choice.target),
          currentCostUnits: remainingCost,
          currentTurns: order.stepTurns.last,
          proposedCostUnits: choice.cost,
          proposedTurns: choice.turns,
          nearDangerStops: choice.nearDangerStops,
        ),
  ], TurnRoutePriority.safety);
}

typedef _Choice = ({
  RoutePlanView? route,
  String? city,
  MapHexCoordinate target,
  int cost,
  int turns,
  int nearDangerStops,
});

Iterable<_Choice> _marchChoices(
  PlayerMapView player,
  VisibleUnitView unit,
  TurnRouteHazards hazards,
  List<RoutePlanView> routes,
) sync* {
  for (final route in routes) {
    if (!_matches(player, unit, route)) continue;
    if (hazards.assess(unit, route.steps, route.stepTurns, 0) != null) continue;
    yield (
      route: route,
      city: null,
      target: route.target,
      turns: route.estimatedTurns,
      cost: route.totalCostUnits,
      nearDangerStops: hazards.nearDangerStops(route.steps, route.stepTurns, 0),
    );
  }
}

// The application validates engine timing. Also require a complete visible
// preview here so unknown or occupied approaches never count as safer.
bool _matches(
  PlayerMapView player,
  VisibleUnitView unit,
  RoutePlanView route,
) =>
    route.unitId == unit.id &&
    route.stamp.matches(player.stamp) &&
    route.target == route.destination &&
    _vacant(player, route.target) &&
    route.steps.length > 1 &&
    route.stepTurns.length == route.steps.length &&
    route.steps.first.coordinate == unit.coordinate &&
    route.steps.last.coordinate == route.target &&
    route.steps.every(
      (s) =>
          player.fog.visibilityAt(s.coordinate) == MapFogVisibilityView.visible,
    );

Iterable<_Choice> _cityChoices(
  PlayerMapView player,
  VisibleUnitView unit,
  TurnRouteHazards hazards,
  UnitLogisticsOptionsView options,
  StoredUnitRouteView order,
) sync* {
  // Logistics reports city, time and cost only. A single movement leg has
  // no undisclosed intermediate stops. A spent merchant waits through turn 1.
  final oneLeg = unit.movementUnits == 0 ? 2 : 1;
  for (final option in _cityOptions(player, unit, options)) {
    if (option.estimatedTurns != oneLeg ||
        option.cityId == unit.merchantRouteDestinationCityId) {
      continue;
    }
    final city = player.controlledCityById(option.cityId);
    if (city == null ||
        city.center == order.target ||
        city.center == unit.coordinate) {
      continue;
    }
    if (!_safeCity(player, hazards, city.center)) continue;
    yield (
      route: null,
      city: city.id,
      target: city.center,
      cost: option.totalCostUnits,
      turns: option.estimatedTurns,
      nearDangerStops: hazards.nearDanger(city.center) ? 1 : 0,
    );
  }
}

List<MerchantDestinationOptionView> _cityOptions(
  PlayerMapView player,
  VisibleUnitView unit,
  UnitLogisticsOptionsView options,
) {
  if (unit.merchantRoute != null) {
    if (!options.merchantRouteAvailability.canStart ||
        player.cityAt(unit.coordinate)?.ownerPlayerId != player.actorPlayerId) {
      return const [];
    }
    return options.merchantRouteDestinations;
  }
  return options.merchantTravelAvailability.canStart
      ? options.merchantTravelDestinations
      : const [];
}

bool _safeCity(
  PlayerMapView player,
  TurnRouteHazards hazards,
  MapHexCoordinate hex,
) =>
    player.fog.visibilityAt(hex) == MapFogVisibilityView.visible &&
    !player.hasVisibleForeignTargetAt(hex) &&
    hazards.safeDestination(hex);

/// Reorder the reviewed options locally. Their exact engine plans are
/// required by the coordinator when the player confirms a selection.
List<TurnRouteAlternative> rankTurnRoutes(
  List<TurnRouteAlternative> alternatives,
  TurnRoutePriority priority,
) {
  final ranked = alternatives.toList()
    ..sort((a, b) => _compare(priority, a, b));
  return List.unmodifiable(ranked);
}

int _compare(
  TurnRoutePriority priority,
  TurnRouteAlternative a,
  TurnRouteAlternative b,
) {
  final safety = a.nearDangerStops.compareTo(b.nearDangerStops);
  final duration = a.proposedTurns.compareTo(b.proposedTurns);
  final cost = a.proposedCostUnits.compareTo(b.proposedCostUnits);
  final primary = switch (priority) {
    TurnRoutePriority.safety => safety,
    TurnRoutePriority.speed => duration,
    TurnRoutePriority.cost => cost,
  };
  if (primary != 0) return primary;
  if (safety != 0) return safety;
  final distance = a.targetDistance.compareTo(b.targetDistance);
  if (distance != 0) return distance;
  if (duration != 0) return duration;
  if (cost != 0) return cost;
  final col = a.target.col.compareTo(b.target.col);
  return col == 0 ? a.target.row.compareTo(b.target.row) : col;
}

// Convert the odd-q offset to axial coordinates before measuring hex distance.
int _distance(MapHexCoordinate a, MapHexCoordinate b) {
  final q = a.col - b.col;
  final r = (a.row - a.col ~/ 2) - (b.row - b.col ~/ 2);
  return (q.abs() + r.abs() + (q + r).abs()) ~/ 2;
}
