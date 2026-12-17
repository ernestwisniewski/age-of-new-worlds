import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../../map/read_model/player_map_view.dart';
import '../read_model/active_unit_order_view.dart';
import '../read_model/active_unit_orders.dart';

/// Joins the query and the owned projection after recipient and stamp checks.
final class ActiveUnitOrderViewMapper {
  const ActiveUnitOrderViewMapper();

  ({List<ActiveUnitOrderView> activeOrders, QueuedUnitMoveView? queuedMove})
  facts(
    AonwUnitActionOptionsResult wire,
    VisibleUnitView unit,
    PlayerMapView player,
  ) {
    final orders = activeUnitOrders(
      unit: unit,
      pendingAction: player.pendingAction,
      founderUnitId: player.cityFoundingDraft?.founderUnitId,
      canHeal: wire.canHeal,
      unitCancelRejection: _unitBlocker(wire.cancelRejectionCode),
      jobCancelRejection: _workerBlocker(
        wire.workerJobCancelRejectionCode,
        unit.workerJob != null,
        AonwCommandRejectionCode.workerJobNotActive,
      ),
      assignmentCancelRejection: _workerBlocker(
        wire.workerAssignmentCancelRejectionCode,
        unit.workerAssignment != null,
        AonwCommandRejectionCode.workerAssignmentNotActive,
      ),
    );
    if (!wire.hasCancelableOrder &&
        (orders.isNotEmpty ||
            wire.queuedMove != null ||
            wire.isTurnSkipped ||
            unit.merchantRouteDestinationCityId != null)) {
      throw const FormatException('Inconsistent cancelable unit order.');
    }
    return (activeOrders: orders, queuedMove: _queuedMove(wire.queuedMove));
  }

  QueuedUnitMoveView? _queuedMove(AonwQueuedUnitMove? wire) {
    if (wire == null) return null;
    final turns = wire.futureTurns;
    if (turns != null && (turns <= 0 || turns > 0xffffffff)) {
      throw const FormatException('Invalid queued unit move future turns.');
    }
    return QueuedUnitMoveView(futureTurns: turns);
  }
}

typedef _Blocker = ActiveUnitOrderCancellationRejectionCodeView;
typedef _Code = AonwCommandRejectionCode;

_Blocker? _unitBlocker(_Code? rejection) => switch (rejection) {
  null => null,
  _Code.unitDefinitionMissing => _Blocker.unitDefinitionMissing,
  _Code.unitNotControlled => _Blocker.unitNotControlled,
  _Code.matchFinished => _Blocker.matchFinished,
  _Code.turnPlayerNotActive => _Blocker.turnPlayerNotActive,
  _Code.stateRevisionOverflow => _Blocker.stateRevisionOverflow,
  _ => throw const FormatException('Unrelated cancellation blocker.'),
};

// Lifecycle checks run before slot validation. Otherwise an absent slot must
// have its own inactive code, and a present slot must never have that code.
_Blocker? _workerBlocker(_Code? rejection, bool present, _Code inactive) {
  if (rejection == _Code.matchFinished ||
      rejection == _Code.turnPlayerNotActive) {
    return _unitBlocker(rejection);
  }
  if (!present && rejection == inactive) return null;
  if (present &&
      (rejection == null || rejection == _Code.stateRevisionOverflow)) {
    return _unitBlocker(rejection);
  }
  throw const FormatException(
    'Worker cancellation does not match the owned unit.',
  );
}
