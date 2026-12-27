import 'dart:math' show min;

import 'package:flutter/foundation.dart' show mergeSort;

import '../../diplomacy/presentation/withdrawal_promises.dart';
import '../../map/presentation/map_route_review.dart';
import '../../map/presentation/visible_hostile_threats.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/movement_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../../map/read_model/stored_unit_route_view.dart';
import '../read_model/recipient_turn_view.dart';

typedef _Promise = ({String city, int due, int turn, bool destination});
typedef TurnRouteRisk = ({
  VisibleUnitView unit,
  _Promise? promise,
  int? threatTurn,
});

typedef _Order = (String, StoredUnitRouteKind, MapHexCoordinate);
typedef _Danger = ({_Promise? promise, int? threatTurn});
typedef _Review = ({int turn, Map<_Order, _Danger> risks});

/// Compare only consecutive playable snapshots for each local player.
/// Never keep the previous player's map or orders in the next player's UI.
final class TurnRouteMonitor {
  Object? _session;
  final _reviews = <String, _Review>{};

  List<TurnRouteRisk> review(PlayerMapView player, {required Object session}) {
    if (!identical(_session, session)) {
      _session = session;
      _reviews.clear();
    }
    if (!_active(player)) return const [];
    final actor = player.actorPlayerId;
    final previous = _reviews[actor];
    if (previous != null && previous.turn >= player.turn) return const [];

    final current = <_Order, _Danger>{};
    final alerts = <TurnRouteRisk>[];
    for (final risk in turnRouteRisks(player)) {
      final unit = risk.unit;
      final route = unit.queuedRoute ?? unit.merchantRoute!;
      final order = (unit.id, route.kind, route.target);
      final danger = (promise: risk.promise, threatTurn: risk.threatTurn);
      current[order] = danger;
      if (_newDanger(previous?.risks[order], danger)) alerts.add(risk);
    }
    _reviews[actor] = (turn: player.turn, risks: current);
    return List.unmodifiable(alerts);
  }
}

bool _newDanger(_Danger? before, _Danger now) {
  if (before == null) return true;
  if (now.threatTurn case final turn?) {
    if (before.threatTurn == null || turn < before.threatTurn!) return true;
  }
  return _newPromiseRisk(before.promise, now.promise);
}

bool _newPromiseRisk(_Promise? old, _Promise? next) {
  if (next == null) return false;
  if (old == null || old.city != next.city || old.due != next.due) return true;
  // A stop on the eve of the deadline can slip into a late departure.
  // Don't repeat a warning simply because the relative turn labels changed.
  return (next.destination && !old.destination) ||
      (old.turn < old.due && next.turn >= next.due);
}

bool _active(PlayerMapView player) =>
    player.turnView.ownState == RecipientTurnStateView.active &&
    !player.turnView.ownSubmitted &&
    !player.turnView.outcome.isTerminal;

/// All currently exposed orders, independent of previously shown alerts.
List<TurnRouteRisk> turnRouteRisks(PlayerMapView player) {
  if (!_active(player)) return const [];
  final hazards = TurnRouteHazards(player);
  if (hazards.isEmpty) return const [];

  final risks = <TurnRouteRisk>[];
  for (final unit in player.units) {
    final route = unit.queuedRoute ?? unit.merchantRoute;
    if (route == null || unit.ownerPlayerId != player.actorPlayerId) continue;
    if (player.fog.visibilityAt(unit.coordinate) !=
        MapFogVisibilityView.visible) {
      continue;
    }
    final current = storedRouteStart(unit, route);
    if (current == null) continue;
    final risk = hazards.assess(unit, route.steps, route.stepTurns, current);
    if (risk != null) risks.add(risk);
  }
  mergeSort(risks, compare: (a, b) => _priority(a).compareTo(_priority(b)));
  return List.unmodifiable(risks);
}

int _priority(TurnRouteRisk risk) {
  final due = risk.promise?.due;
  final threat = risk.threatTurn;
  if (due == null) return threat!;
  return threat == null ? due : min(due, threat);
}

/// Use the same visible hazards and stop rules for saved and proposed orders.
final class TurnRouteHazards {
  TurnRouteHazards(PlayerMapView player)
    : _turn = player.turn,
      _threats = visibleHostileThreats(player),
      _zones = WithdrawalPromises.forPlayer(player).near(
        (hex) => player.fog.visibilityAt(hex) == MapFogVisibilityView.visible,
      );

  final int _turn;
  final Set<MapHexCoordinate> _threats;
  final Map<MapHexCoordinate, List<WithdrawalCity>> _zones;

  bool get isEmpty => _threats.isEmpty && _zones.isEmpty;

  Iterable<MapHexCoordinate> get threatHexes => _threats;
  Iterable<MapHexCoordinate> get withdrawalHexes => _zones.keys;

  WithdrawalCity? withdrawalAt(MapHexCoordinate hex) => _zones[hex]?.first;

  bool safeDestination(MapHexCoordinate hex) =>
      !_threats.contains(hex) && !_zones.containsKey(hex);

  // Use only known zones and disclosed hostile ranges. Several nearby
  // threats still count as a single exposed stop for route comparison.
  bool nearDanger(MapHexCoordinate hex) =>
      MapStopRisk.at(
        hex,
        threatened: _threats.contains,
        inWithdrawal: _zones.containsKey,
      ) !=
      MapStopRisk.clear;

  int nearDangerStops(
    List<MovementStepView> steps,
    List<int> turns,
    int current,
  ) => _stops(
    turns,
    current,
  ).where((i) => nearDanger(steps[i].coordinate)).length;

  TurnRouteRisk? assess(
    VisibleUnitView unit,
    List<MovementStepView> steps,
    List<int> turns,
    int current,
  ) {
    int? threat;
    _Promise? promise;
    for (final index in _stops(turns, current)) {
      final destination = index == turns.length - 1;
      final hex = steps[index].coordinate;
      final stop = _turn + turns[index] - 1;
      if (_threats.contains(hex)) threat ??= stop;
      promise = _earliestPromise(promise, withdrawalAt(hex), stop, destination);
    }
    if (promise == null && threat == null) return null;
    return (unit: unit, promise: promise, threatTurn: threat);
  }
}

Iterable<int> _stops(List<int> turns, int current) sync* {
  for (var i = current + 1; i < turns.length; i++) {
    if (i == turns.length - 1 || turns[i] != turns[i + 1]) yield i;
  }
}

_Promise? _earliestPromise(
  _Promise? previous,
  WithdrawalCity? city,
  int stop,
  bool destination,
) {
  if (city == null || (!destination && stop + 1 < city.due)) return previous;
  // For equal deadlines the last stop leaves the least time to get clear.
  // This also keeps a risky destination from being masked by an earlier stop.
  if (previous != null && previous.due < city.due) return previous;
  return (city: city.name, due: city.due, turn: stop, destination: destination);
}

// Zeroes are merchant history. The first 1 is the current position. Only
// later steps are scheduled travel, even when they also carry the label 1.
int? storedRouteStart(VisibleUnitView unit, StoredUnitRouteView route) {
  final turns = route.stepTurns;
  final current = turns.indexOf(1);
  if (current < 0 ||
      current + 1 >= turns.length ||
      turns.length != route.steps.length ||
      route.steps[current].coordinate != unit.coordinate ||
      route.steps.last.coordinate != route.target) {
    return null;
  }
  if (turns.take(current).any((turn) => turn != 0)) return null;
  for (var i = current + 1; i < turns.length; i++) {
    final delta = turns[i] - turns[i - 1];
    if (delta < 0 || delta > 1) return null;
  }
  return current;
}
