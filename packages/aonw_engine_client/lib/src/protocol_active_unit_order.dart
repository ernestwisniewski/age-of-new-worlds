part of 'protocol_query.dart';

enum AonwActiveUnitOrderKind {
  founding,
  autoExplore,
  autoWork,
  workerJob,
  workerAssignment,
  excavation,
  healing,
  fortification,
  other;

  factory AonwActiveUnitOrderKind.fromJson(Object? source) {
    final value = readString(source, 'active unit order kind');
    return values.firstWhere(
      (kind) => kind.name == value,
      orElse: () =>
          throw FormatException('Unknown AoNW active unit order $value.'),
    );
  }
}

enum AonwActiveUnitOrderCancelCommand {
  unitCancel,
  workerJobCancel,
  workerAssignmentCancel;

  factory AonwActiveUnitOrderCancelCommand.fromJson(Object? source) {
    final value = readString(source, 'active unit order cancel command');
    return values.firstWhere(
      (command) => command.name == value,
      orElse: () =>
          throw FormatException('Unknown AoNW order cancel command $value.'),
    );
  }
}

/// Native-selected source replacement mode and its precise cancellation.
final class AonwActiveUnitOrder {
  const AonwActiveUnitOrder({
    required this.kind,
    required this.cancelCommand,
    required this.cancellationRejectionCode,
  });

  factory AonwActiveUnitOrder.fromJson(Object? source) {
    final value = readObject(source, 'active unit order');
    requireKeys(value, const {
      'kind',
      'cancelCommand',
      'cancellationRejectionCode',
    }, 'active unit order');
    final kind = AonwActiveUnitOrderKind.fromJson(value['kind']);
    final command = AonwActiveUnitOrderCancelCommand.fromJson(
      value['cancelCommand'],
    );
    final raw = value['cancellationRejectionCode'];
    final rejection = raw == null
        ? null
        : AonwCommandRejectionCode.fromWire(
            readString(raw, 'active unit order cancellation blocker'),
          );
    if (command != _activeOrderCancelCommand(kind) ||
        !_activeOrderCancellationBlocker(command, rejection)) {
      throw const FormatException('Inconsistent AoNW active unit order.');
    }
    return AonwActiveUnitOrder(
      kind: kind,
      cancelCommand: command,
      cancellationRejectionCode: rejection,
    );
  }

  final AonwActiveUnitOrderKind kind;
  final AonwActiveUnitOrderCancelCommand cancelCommand;
  final AonwCommandRejectionCode? cancellationRejectionCode;
}

AonwActiveUnitOrderCancelCommand _activeOrderCancelCommand(
  AonwActiveUnitOrderKind kind,
) => switch (kind) {
  AonwActiveUnitOrderKind.workerJob =>
    AonwActiveUnitOrderCancelCommand.workerJobCancel,
  AonwActiveUnitOrderKind.workerAssignment =>
    AonwActiveUnitOrderCancelCommand.workerAssignmentCancel,
  _ => AonwActiveUnitOrderCancelCommand.unitCancel,
};

bool _activeOrderCancellationBlocker(
  AonwActiveUnitOrderCancelCommand command,
  AonwCommandRejectionCode? rejection,
) =>
    _activeOrderCommonBlockers.contains(rejection) ||
    (command == AonwActiveUnitOrderCancelCommand.unitCancel &&
        rejection == AonwCommandRejectionCode.unitDefinitionMissing);

const _activeOrderCommonBlockers = <AonwCommandRejectionCode?>{
  null,
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
  AonwCommandRejectionCode.stateRevisionOverflow,
};

/// A queued path may coexist with an exclusive mode or reversible turn skip.
final class AonwQueuedUnitMove {
  const AonwQueuedUnitMove({required this.futureTurns});

  factory AonwQueuedUnitMove.fromJson(Object? source) {
    final value = readObject(source, 'queued unit move');
    requireKeys(value, const {'futureTurns'}, 'queued unit move');
    final raw = value['futureTurns'];
    final turns = raw == null
        ? null
        : readUnsigned(raw, 'queued unit move future turns');
    if (turns != null && (turns == 0 || turns > 0xffffffff)) {
      throw const FormatException(
        'AoNW queued unit move future turns must be a positive u32.',
      );
    }
    return AonwQueuedUnitMove(futureTurns: turns);
  }

  final int? futureTurns;
}

void _validateUnitOrderFacts(AonwUnitActionOptionsResult value) {
  final order = value.activeOrder;
  if (!_cancelableOrderMetadata(value)) {
    throw const FormatException('Inconsistent AoNW cancelable unit order.');
  }
  if (order == null) return;
  if (!_activeOrderHealingFact(order.kind, value.canHeal) ||
      !_activeOrderCancellationFact(order, value.cancelRejectionCode)) {
    throw const FormatException('Inconsistent AoNW unit order facts.');
  }
}

bool _cancelableOrderMetadata(AonwUnitActionOptionsResult value) =>
    value.hasCancelableOrder ||
    (value.activeOrder == null &&
        value.queuedMove == null &&
        !value.isTurnSkipped);

bool _activeOrderHealingFact(AonwActiveUnitOrderKind kind, bool canHeal) =>
    switch (kind) {
      AonwActiveUnitOrderKind.healing => canHeal,
      AonwActiveUnitOrderKind.fortification => !canHeal,
      _ => true,
    };

bool _activeOrderCancellationFact(
  AonwActiveUnitOrder order,
  AonwCommandRejectionCode? genericRejection,
) =>
    order.cancelCommand != AonwActiveUnitOrderCancelCommand.unitCancel ||
    order.cancellationRejectionCode == genericRejection;
