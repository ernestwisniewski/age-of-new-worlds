import '../../cities/read_model/city_view.dart';
import '../../map/read_model/map_view.dart';
import '../../map/read_model/pending_action_view.dart';
import '../../map/read_model/player_map_view.dart';
import 'active_unit_order_view.dart';
import 'army_supply_view.dart';
import 'unit_action_view.dart';
import 'unit_attack_options_view.dart';

export 'active_unit_order_view.dart';
export 'army_supply_view.dart';
export 'unit_attack_options_view.dart';

enum UnitRoutineActionRejectionCodeView {
  matchFinished,
  turnPlayerNotActive,
  unitNotControlled,
  stateRevisionOverflow,
  unitBusy,
  unitDefinitionMissing,
}

/// Nominal change to this tile. City output and enemy reserves are private.
final class ImprovementImpactView {
  const ImprovementImpactView({
    required this.action,
    required this.improvement,
    required this.yields,
    this.resource,
    this.amountPerTurn = 0,
  });

  final UnitActionKindView action;
  final FieldImprovementKind improvement;
  final YieldValueView yields;
  final MapResource? resource;
  final int amountPerTurn;
}

/// Selected-unit query facts, valid only for this recipient revision.
final class UnitActionOptionsView {
  UnitActionOptionsView({
    required this.stamp,
    required this.unitId,
    required this.canFortify,
    required this.canSkip,
    required this.canCancel,
    required this.canHeal,
    required this.movementUnitsPerPoint,
    this.roadAction,
    this.roadImpact,
    this.improvementImpact,
    List<ActiveUnitOrderView> activeOrders = const [],
    this.supply,
    this.supplyMap,
    this.hitPoints,
    this.maximumHitPoints,
    this.queuedMove,
    this.fortifyRejectionCode,
    this.skipRejectionCode,
    this.cancelRejectionCode,
    this.isTurnSkipped = false,
    this.hasCancelableOrder = false,
    this.movementUnits = 0,
    this.maximumMovementUnits,
    this.attack = const UnitAttackOptionsView.unavailable(),
  }) : assert(roadAction == null || roadAction.affectsRoad),
       assert((roadAction == null) == (roadImpact == null)),
       activeOrders = List.unmodifiable(activeOrders);

  final SessionStampView stamp;
  final String unitId;
  final bool canFortify;
  final bool canSkip;
  final bool canCancel;
  final bool canHeal;
  final UnitActionKindView? roadAction;
  final ({int cities, int units})? roadImpact;
  final ImprovementImpactView? improvementImpact;
  final ArmySupplyView? supply;
  final ArmySupplyMapView? supplyMap;
  final int? hitPoints;
  final int? maximumHitPoints;
  final List<ActiveUnitOrderView> activeOrders;
  ActiveUnitOrderView? get activeOrder => activeOrders.firstOrNull;
  final QueuedUnitMoveView? queuedMove;
  final UnitRoutineActionRejectionCodeView? fortifyRejectionCode;
  final UnitRoutineActionRejectionCodeView? skipRejectionCode;
  final UnitRoutineActionRejectionCodeView? cancelRejectionCode;
  final bool isTurnSkipped;
  final bool hasCancelableOrder;
  final int movementUnits;
  final int? maximumMovementUnits;
  final int movementUnitsPerPoint;
  final UnitAttackOptionsView attack;

  bool permits(UnitActionKindView action) => switch (action) {
    UnitActionKindView.fortify => canFortify,
    UnitActionKindView.skip => canSkip,
    UnitActionKindView.cancel => canCancel,
    UnitActionKindView.pillageImprovement ||
    UnitActionKindView.repairImprovement => action == improvementImpact?.action,
    UnitActionKindView.pillageRoad ||
    UnitActionKindView.repairRoad => action == roadAction,
  };
}
