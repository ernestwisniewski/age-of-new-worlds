import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/odd_q_neighbors.dart';
import '../../map/read_model/player_map_view.dart';
import '../../workers/read_model/worker_view.dart';
import '../read_model/unit_action_options_view.dart';
import '../read_model/unit_action_view.dart';
import 'active_unit_order_view_mapper.dart';
import 'unit_attack_options_view_mapper.dart';

part 'army_supply_map_view_mapper.dart';

final class UnitActionOptionsViewMapper {
  const UnitActionOptionsViewMapper();

  UnitActionOptionsView options(
    AonwUnitActionOptionsResult wire, {
    required String unitId,
    required PlayerMapView expectedPlayer,
    required MapView map,
  }) {
    final unit = _validateRecipient(wire, unitId, expectedPlayer, map);
    _validateMovement(wire);
    final orders = const ActiveUnitOrderViewMapper().facts(
      wire,
      unit,
      expectedPlayer,
    );
    return UnitActionOptionsView(
      stamp: expectedPlayer.stamp,
      unitId: unitId,
      canFortify: wire.canFortify,
      canSkip: wire.canSkip,
      canCancel: wire.canCancel,
      canHeal: wire.canHeal,
      roadAction: _roadAction(wire, unit, expectedPlayer),
      roadImpact: wire.roadImpact,
      improvementImpact: _improvementImpact(wire, unit, expectedPlayer),
      supply: _supply(wire.supply, unit, map),
      supplyMap: _ArmySupplyMapMapper(expectedPlayer, map).fromWire(wire, unit),
      hitPoints: wire.hitPoints,
      maximumHitPoints: wire.maximumHitPoints,
      activeOrders: orders.activeOrders,
      queuedMove: orders.queuedMove,
      fortifyRejectionCode: _blocker(
        wire.canFortify,
        wire.fortifyRejectionCode,
        additional: AonwCommandRejectionCode.unitBusy,
      ),
      skipRejectionCode: _blocker(wire.canSkip, wire.skipRejectionCode),
      cancelRejectionCode: _blocker(
        wire.canCancel,
        wire.cancelRejectionCode,
        additional: AonwCommandRejectionCode.unitDefinitionMissing,
      ),
      isTurnSkipped: wire.isTurnSkipped,
      hasCancelableOrder: wire.hasCancelableOrder,
      movementUnits: wire.movementUnits,
      maximumMovementUnits: wire.maximumMovementUnits,
      movementUnitsPerPoint: wire.movementUnitsPerPoint,
      attack: const UnitAttackOptionsViewMapper().options(
        wire.attack,
        map: map,
        player: expectedPlayer,
      ),
    );
  }

  static ImprovementImpactView? _improvementImpact(
    AonwUnitActionOptionsResult wire,
    VisibleUnitView unit,
    PlayerMapView player,
  ) {
    final impact = wire.improvementImpact;
    if (impact == null) return null;
    final site = player.fieldImprovementAt(unit.coordinate);
    if (site == null ||
        player.fog.visibilityAt(unit.coordinate) !=
            MapFogVisibilityView.visible ||
        wire.movementUnits == 0 ||
        impact.repair != (unit.kind == VisibleUnitKind.worker) ||
        site.ownedByRecipient != impact.repair ||
        site.pillaged != impact.repair ||
        site.improvement.name != impact.improvement.name) {
      throw const FormatException(
        'Improvement action conflicts with the recipient.',
      );
    }
    return _mapImpact(impact, site);
  }

  static ImprovementImpactView _mapImpact(
    AonwImprovementImpact impact,
    FieldImprovementView site,
  ) {
    final yields = impact.yields;
    return ImprovementImpactView(
      action: impact.repair
          ? UnitActionKindView.repairImprovement
          : UnitActionKindView.pillageImprovement,
      improvement: site.improvement,
      yields: YieldValueView(
        food: yields.food,
        production: yields.production,
        gold: yields.gold,
        defense: yields.defense,
      ),
      resource: impact.resource == null
          ? null
          : MapResource.values.byName(impact.resource!.name),
      amountPerTurn: impact.amountPerTurn,
    );
  }

  static UnitActionKindView? _roadAction(
    AonwUnitActionOptionsResult wire,
    VisibleUnitView unit,
    PlayerMapView player,
  ) {
    final offered = wire.canPillageRoad || wire.canRepairRoad;
    if (offered != (wire.roadImpact != null)) {
      throw const FormatException('Inconsistent road action forecast.');
    }
    if (!offered) return null;
    if (wire.canPillageRoad == wire.canRepairRoad ||
        wire.movementUnits == 0 ||
        wire.canRepairRoad != (unit.kind == VisibleUnitKind.worker) ||
        !_matchesRoad(player, unit.coordinate, repair: wire.canRepairRoad)) {
      throw const FormatException('Road action conflicts with the recipient.');
    }
    return wire.canRepairRoad
        ? UnitActionKindView.repairRoad
        : UnitActionKindView.pillageRoad;
  }

  static bool _matchesRoad(
    PlayerMapView player,
    MapHexCoordinate hex, {
    required bool repair,
  }) {
    if (player.fog.visibilityAt(hex) != MapFogVisibilityView.visible) {
      return false;
    }
    // Only the owner's operational segments carry network status.
    final road = player.roadAt(hex);
    if (road == null || road.network != null || road.ownedDamage != repair) {
      return false;
    }
    return road.condition ==
        (repair
            ? TransportConditionView.pillaged
            : TransportConditionView.operational);
  }

  static ArmySupplyView? _supply(
    AonwArmySupply? supply,
    VisibleUnitView unit,
    MapView map,
  ) {
    if (supply == null) return null;
    final origin = unit.coordinate;
    if (!map.contains(origin)) {
      throw const FormatException('Army supply unit is outside the map.');
    }
    MapHexCoordinate? source;
    if (supply.source case final hex?) {
      source = (col: hex.col, row: hex.row);
      if (!map.contains(source) ||
          oddQDistance(origin, source) != supply.distance) {
        throw const FormatException(
          'Army supply source conflicts with the map.',
        );
      }
    }
    return ArmySupplyView(
      status: ArmySupplyStatusView.values.byName(supply.status.name),
      source: source,
      distance: supply.distance,
      range: supply.range,
      recoveryPerTurn: supply.recoveryPerTurn,
    );
  }

  static VisibleUnitView _validateRecipient(
    AonwUnitActionOptionsResult wire,
    String unitId,
    PlayerMapView expectedPlayer,
    MapView map,
  ) {
    _validateIdentity(wire, unitId, expectedPlayer.stamp);
    final unit = expectedPlayer.controlledUnitById(unitId);
    if (unit == null || map.contentHash != expectedPlayer.stamp.mapHash) {
      throw const FormatException('Unit action options recipient is stale.');
    }
    if (unit.hitPoints != null &&
        (unit.hitPoints != wire.hitPoints ||
            unit.maximumHitPoints != wire.maximumHitPoints)) {
      throw const FormatException(
        'Unit action health conflicts with the recipient.',
      );
    }
    return unit;
  }

  static void _validateIdentity(
    AonwUnitActionOptionsResult wire,
    String unitId,
    SessionStampView expected,
  ) {
    final stamp = wire.stamp;
    if (wire.unitId != unitId || stamp.revision != expected.revision) {
      throw const FormatException('Unit action options identity is stale.');
    }
    final digest = RegExp(r'^[0-9a-f]{64}$');
    for (final (actual, expectedHash) in [
      (stamp.stateDigest, expected.stateDigest),
      (stamp.mapHash, expected.mapHash),
      (stamp.rulesetHash, expected.rulesetHash),
    ]) {
      if (actual != expectedHash || !digest.hasMatch(actual)) {
        throw const FormatException('Unit action options identity is stale.');
      }
    }
  }

  static void _validateMovement(AonwUnitActionOptionsResult wire) {
    for (final valid in [
      wire.movementUnits >= 0,
      (wire.maximumMovementUnits ?? 0) >= 0,
      wire.movementUnitsPerPoint > 0,
    ]) {
      if (!valid) {
        throw const FormatException('Unit action movement scale is invalid.');
      }
    }
  }

  static UnitRoutineActionRejectionCodeView? _blocker(
    bool available,
    AonwCommandRejectionCode? rejection, {
    AonwCommandRejectionCode? additional,
  }) {
    if (available != (rejection == null)) {
      throw const FormatException('Inconsistent unit action availability.');
    }
    if (rejection == null) return null;
    if (!_commonBlockers.contains(rejection) && rejection != additional) {
      throw const FormatException('Unrelated unit action blocker.');
    }
    return UnitRoutineActionRejectionCodeView.values.byName(rejection.name);
  }
}

const _commonBlockers = {
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.unitNotControlled,
  AonwCommandRejectionCode.stateRevisionOverflow,
};
