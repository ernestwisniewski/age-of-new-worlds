part of 'protocol_query.dart';

const _orderLifecycleBlockers = {
  AonwCommandRejectionCode.matchFinished,
  AonwCommandRejectionCode.turnPlayerNotActive,
};

AonwCommandRejectionCode? _workerCancellationRejection(
  Object? raw,
  AonwCommandRejectionCode inactive,
) {
  if (raw == null) return null;
  final code = AonwCommandRejectionCode.fromWire(
    readString(raw, 'worker cancellation blocker'),
  );
  if (code != inactive &&
      code != AonwCommandRejectionCode.stateRevisionOverflow &&
      !_orderLifecycleBlockers.contains(code)) {
    throw const FormatException('Unrelated AoNW worker cancellation blocker.');
  }
  return code;
}

/// A queued path may coexist with other orders or a reversible turn skip.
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

void _validateInfrastructureAction(AonwUnitActionOptionsResult value) {
  final pillage = value.canPillageRoad || value.canPillageImprovement;
  final repair = value.canRepairRoad || value.canRepairImprovement;
  if ((pillage || repair) &&
      (pillage == repair ||
          value.movementUnits == 0 ||
          value.hasCancelableOrder ||
          _orderLifecycleBlockers.contains(value.cancelRejectionCode))) {
    throw const FormatException('Inconsistent AoNW infrastructure action.');
  }
}

void _validateUnitOrderFacts(AonwUnitActionOptionsResult value) {
  _validateInfrastructureAction(value);
  final generic = value.cancelRejectionCode;
  final job = value.workerJobCancelRejectionCode;
  final assignment = value.workerAssignmentCancelRejectionCode;
  if (!_consistentCancellationBlockers(generic, job, assignment)) {
    throw const FormatException('Inconsistent AoNW cancellation preflights.');
  }

  // An inactive worker slot does not imply anything about posture, stored
  // routes, or other activities disclosed by the owned-unit projection.
  if (value.hasCancelableOrder) return;
  if (value.isTurnSkipped ||
      value.queuedMove != null ||
      _hasWorkerSlot(job) ||
      _hasWorkerSlot(assignment)) {
    throw const FormatException('Inconsistent AoNW cancelable unit order.');
  }
}

bool _consistentCancellationBlockers(
  AonwCommandRejectionCode? generic,
  AonwCommandRejectionCode? job,
  AonwCommandRejectionCode? assignment,
) {
  final codes = {generic, job, assignment};
  // The same lifecycle check precedes all three commands.
  if (codes.any(_orderLifecycleBlockers.contains)) return codes.length == 1;

  // Overflow follows worker slot and unit definition checks. An earlier
  // rejection may mask it, but no cancellation can succeed at that revision.
  const overflow = AonwCommandRejectionCode.stateRevisionOverflow;
  if (!codes.contains(overflow)) return true;
  return !codes.contains(null) &&
      (generic == overflow ||
          generic == AonwCommandRejectionCode.unitDefinitionMissing);
}

bool _hasWorkerSlot(AonwCommandRejectionCode? blocker) =>
    blocker == null ||
    blocker == AonwCommandRejectionCode.stateRevisionOverflow;
