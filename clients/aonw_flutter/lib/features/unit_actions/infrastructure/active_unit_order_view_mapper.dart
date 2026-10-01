import 'package:aonw_engine_client/aonw_engine_client.dart';

import '../read_model/active_unit_order_view.dart';

final class ActiveUnitOrderViewMapper {
  const ActiveUnitOrderViewMapper();

  ({ActiveUnitOrderView? activeOrder, QueuedUnitMoveView? queuedMove}) facts(
    AonwUnitActionOptionsResult wire,
  ) {
    if (!wire.hasCancelableOrder &&
        (wire.activeOrder != null ||
            wire.queuedMove != null ||
            wire.isTurnSkipped)) {
      throw const FormatException('Inconsistent cancelable unit order.');
    }
    return (
      activeOrder: _activeOrder(wire),
      queuedMove: _queuedMove(wire.queuedMove),
    );
  }

  ActiveUnitOrderView? _activeOrder(AonwUnitActionOptionsResult wire) {
    final order = wire.activeOrder;
    if (order == null) return null;
    final rejection = order.cancellationRejectionCode;
    if (!_validActiveOrder(wire, order)) {
      throw const FormatException('Inconsistent active unit order facts.');
    }
    return ActiveUnitOrderView(
      kind: ActiveUnitOrderKindView.values.byName(order.kind.name),
      cancelCommand: ActiveUnitOrderCancelCommandView.values.byName(
        order.cancelCommand.name,
      ),
      cancellationRejectionCode: rejection == null
          ? null
          : ActiveUnitOrderCancellationRejectionCodeView.values.byName(
              rejection.name,
            ),
    );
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

AonwActiveUnitOrderCancelCommand _command(AonwActiveUnitOrderKind kind) =>
    switch (kind) {
      AonwActiveUnitOrderKind.workerJob =>
        AonwActiveUnitOrderCancelCommand.workerJobCancel,
      AonwActiveUnitOrderKind.workerAssignment =>
        AonwActiveUnitOrderCancelCommand.workerAssignmentCancel,
      _ => AonwActiveUnitOrderCancelCommand.unitCancel,
    };

const _commonBlockers = <AonwCommandRejectionCode?>{
  null,
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.stateRevisionOverflow,
};

bool _validActiveOrder(
  AonwUnitActionOptionsResult wire,
  AonwActiveUnitOrder order,
) =>
    _healingFact(order.kind, wire.canHeal) &&
    _cancellationBlocker(order) &&
    order.cancelCommand == _command(order.kind) &&
    _cancellationFact(order, wire.cancelRejectionCode);

bool _healingFact(AonwActiveUnitOrderKind kind, bool canHeal) => switch (kind) {
  AonwActiveUnitOrderKind.healing => canHeal,
  AonwActiveUnitOrderKind.fortification => !canHeal,
  _ => true,
};

bool _cancellationBlocker(AonwActiveUnitOrder order) =>
    _commonBlockers.contains(order.cancellationRejectionCode) ||
    (order.cancelCommand == AonwActiveUnitOrderCancelCommand.unitCancel &&
        order.cancellationRejectionCode ==
            AonwCommandRejectionCode.unitDefinitionMissing);

bool _cancellationFact(
  AonwActiveUnitOrder order,
  AonwCommandRejectionCode? genericRejection,
) =>
    order.cancelCommand != AonwActiveUnitOrderCancelCommand.unitCancel ||
    order.cancellationRejectionCode == genericRejection;
