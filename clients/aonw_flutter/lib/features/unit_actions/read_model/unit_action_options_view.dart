import '../../map/read_model/player_map_view.dart';
import 'active_unit_order_view.dart';
import 'unit_action_view.dart';
import 'unit_attack_options_view.dart';

export 'active_unit_order_view.dart';
export 'unit_attack_options_view.dart';

enum UnitRoutineActionRejectionCodeView {
  matchFinished,
  turnPlayerNotActive,
  unitNotControlled,
  stateRevisionOverflow,
  unitBusy,
  unitDefinitionMissing,
}

/// Selected-unit query facts, valid only for this recipient revision.
final class UnitActionOptionsView {
  const UnitActionOptionsView({
    required this.stamp,
    required this.unitId,
    required this.canFortify,
    required this.canSkip,
    required this.canCancel,
    required this.canHeal,
    required this.movementUnitsPerPoint,
    this.activeOrder,
    this.queuedMove,
    this.fortifyRejectionCode,
    this.skipRejectionCode,
    this.cancelRejectionCode,
    this.isTurnSkipped = false,
    this.hasCancelableOrder = false,
    this.movementUnits = 0,
    this.maximumMovementUnits,
    this.attack = const UnitAttackOptionsView.unavailable(),
  });

  final SessionStampView stamp;
  final String unitId;
  final bool canFortify;
  final bool canSkip;
  final bool canCancel;
  final bool canHeal;
  final ActiveUnitOrderView? activeOrder;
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
    // A routine cancel clears all orders. Worker controls use a narrower port.
    UnitActionKindView.cancel =>
      canCancel &&
          (activeOrder == null ||
              activeOrder!.cancelCommand ==
                  ActiveUnitOrderCancelCommandView.unitCancel),
  };
}
