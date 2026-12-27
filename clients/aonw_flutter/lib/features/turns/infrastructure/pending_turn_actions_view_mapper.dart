import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/read_model/map_view.dart';
import '../../map/read_model/player_map_view.dart';
import '../read_model/end_turn_withdrawals.dart';
import '../read_model/pending_turn_actions_view.dart';

final class PendingTurnActionsViewMapper {
  const PendingTurnActionsViewMapper();

  PendingTurnActionsView fromWire(
    AonwPendingTurnActionsResult wire, {
    required MapView map,
    required PlayerMapView player,
    required int expectedRevision,
  }) {
    final stamp = wire.stamp;
    final current = player.stamp;
    if (expectedRevision != current.revision ||
        stamp.revision != expectedRevision ||
        (stamp.stateDigest, stamp.mapHash, stamp.rulesetHash) !=
            (current.stateDigest, current.mapHash, current.rulesetHash) ||
        stamp.mapHash != map.contentHash) {
      throw const FormatException(
        'Pending turn actions state identity is stale.',
      );
    }
    return PendingTurnActionsView(
      stamp: SessionStampView(
        revision: stamp.revision,
        stateDigest: stamp.stateDigest,
        mapHash: stamp.mapHash,
        rulesetHash: stamp.rulesetHash,
      ),
      actorPlayerId: player.actorPlayerId,
      canActivate: wire.canActivate,
      actions: _navigationOrder(wire.actions, map, player),
    );
  }
}

List<PendingTurnActionView> _navigationOrder(
  List<AonwPendingTurnAction> actions,
  MapView map,
  PlayerMapView player,
) {
  final identities = <String>{};
  final units = <_UnitCandidate>[];
  // Use exactly the same visible deadlines as the end-turn review. Never
  // add a unit that the engine did not include in the pending list.
  late final deadlines = {
    for (final risk in endTurnWithdrawals(player)) risk.unit.id: risk.due,
  };
  final cities = <PendingCityProductionTurnActionView>[];
  PendingResearchTurnActionView? research;
  for (final action in actions) {
    if (!identities.add(_identity(action))) {
      throw const FormatException(
        'Pending turn actions contain duplicate targets.',
      );
    }
    switch (action) {
      case AonwPendingUnitTurnAction():
        units.add(
          _unit(action, map, player, units.length, deadlines[action.unitId]),
        );
      case AonwPendingCityProductionTurnAction():
        cities.add(_city(action, map, player));
      case AonwPendingResearchTurnAction():
        research = const PendingResearchTurnActionView();
    }
  }
  units.sort(_compareUnits);
  return [for (final unit in units) unit.view, ...cities, ?research];
}

String _identity(AonwPendingTurnAction action) => switch (action) {
  AonwPendingUnitTurnAction(:final unitId) => 'unit:$unitId',
  AonwPendingCityProductionTurnAction(:final cityId) => 'city:$cityId',
  AonwPendingResearchTurnAction() => 'research',
};

// Within a deadline, keep the established role and sight preferences.
enum _UnitCategory { combat, worker, other }

typedef _UnitCandidate = ({
  PendingUnitTurnActionView view,
  _UnitCategory category,
  int originalIndex,
});

int _compareUnits(_UnitCandidate left, _UnitCandidate right) {
  final deadline = _compareDue(
    left.view.withdrawalDue,
    right.view.withdrawalDue,
  );
  if (deadline != 0) return deadline;
  final category = left.category.index.compareTo(right.category.index);
  if (category != 0) return category;
  if (left.view.seesForeignUnit != right.view.seesForeignUnit) {
    return left.view.seesForeignUnit ? -1 : 1;
  }
  return left.originalIndex.compareTo(right.originalIndex);
}

int _compareDue(int? left, int? right) {
  if (left == right) return 0;
  if (left == null) return 1;
  if (right == null) return -1;
  return left.compareTo(right);
}

_UnitCandidate _unit(
  AonwPendingUnitTurnAction value,
  MapView map,
  PlayerMapView player,
  int originalIndex,
  int? withdrawalDue,
) {
  final position = (col: value.coordinate.col, row: value.coordinate.row);
  final unit = player.controlledUnitById(value.unitId);
  if (unit == null ||
      unit.coordinate != position ||
      map.tileAt(position) == null) {
    throw const FormatException(
      'Pending turn action references an absent or foreign unit.',
    );
  }
  final category = value.hasBaseAttack
      ? _UnitCategory.combat
      : switch (unit.kind) {
          VisibleUnitKind.worker ||
          VisibleUnitKind.settler => _UnitCategory.worker,
          _ => _UnitCategory.other,
        };
  return (
    view: PendingUnitTurnActionView(
      unitId: value.unitId,
      coordinate: position,
      withdrawalDue: withdrawalDue,
      seesForeignUnit: value.seesForeignUnit,
    ),
    category: category,
    originalIndex: originalIndex,
  );
}

PendingCityProductionTurnActionView _city(
  AonwPendingCityProductionTurnAction value,
  MapView map,
  PlayerMapView player,
) {
  final position = (col: value.coordinate.col, row: value.coordinate.row);
  final city = player.cityById(value.cityId);
  if (city == null ||
      city.ownerPlayerId != player.actorPlayerId ||
      city.center != position ||
      map.tileAt(position) == null) {
    throw const FormatException(
      'Pending turn action references an absent or foreign city.',
    );
  }
  return PendingCityProductionTurnActionView(
    cityId: value.cityId,
    coordinate: position,
  );
}
