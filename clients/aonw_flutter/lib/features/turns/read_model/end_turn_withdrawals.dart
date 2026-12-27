import 'package:collection/collection.dart' show mergeSort;

import '../../diplomacy/read_model/withdrawal_promises.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';

typedef EndTurnWithdrawal = ({
  VisibleUnitView unit,
  List<String> cities,
  int due,
  bool planned,
});

/// Only urgent promises interrupt turn submission. The engine can replan
/// queued movement, so neither the current nor the next stop is a verdict.
List<EndTurnWithdrawal> endTurnWithdrawals(PlayerMapView player) {
  if (player.diplomacy.messages.isEmpty) return const [];
  final promises = WithdrawalPromises.forPlayer(player);
  if (promises.isEmpty) return const [];

  final stops = _stops(player);
  final positions = <MapHexCoordinate>{
    for (final entry in stops.entries) ...[entry.key.coordinate, ?entry.value],
  };
  final nearby = promises.near(positions.contains);
  final risks = <EndTurnWithdrawal>[];
  for (final entry in stops.entries) {
    final unit = entry.key;
    final here = nearby[unit.coordinate];
    final current = here != null && here.first.due <= player.turn + 1;
    final matches = current ? here : nearby[entry.value];
    if (matches == null || matches.first.due > player.turn + 1) continue;
    risks.add((
      unit: unit,
      cities: List.unmodifiable(
        matches.where((c) => c.due <= player.turn + 1).map((c) => c.name),
      ),
      due: matches.first.due,
      planned: !current,
    ));
  }
  mergeSort(risks, compare: (a, b) => a.due.compareTo(b.due));
  return List.unmodifiable(risks);
}

Map<VisibleUnitView, MapHexCoordinate?> _stops(PlayerMapView player) =>
    <VisibleUnitView, MapHexCoordinate?>{
      for (final unit in player.units)
        if (player.controlledUnitById(unit.id) != null &&
            player.fog.visibilityAt(unit.coordinate) ==
                MapFogVisibilityView.visible)
          unit: _nextStop(unit),
    };

MapHexCoordinate? _nextStop(VisibleUnitView unit) {
  final route = unit.queuedRoute ?? unit.merchantRoute;
  if (route == null || route.stepTurns.length != route.steps.length) {
    return null;
  }
  // Skip traversed steps (0) and the unit's current position (first 1).
  // A newly assigned merchant can still have movement left, so its first
  // remaining leg may be labelled 1 instead of 2. Only check that leg.
  final current = route.stepTurns.indexOf(1);
  if (current < 0 ||
      current + 1 >= route.steps.length ||
      route.steps[current].coordinate != unit.coordinate) {
    return null;
  }
  final leg = route.stepTurns[current + 1];
  final stop = route.stepTurns.lastIndexOf(leg);
  return route.steps[stop].coordinate;
}
