enum ActiveUnitOrderKindView {
  founding,
  autoExplore,
  autoWork,
  workerJob,
  workerAssignment,
  excavation,
  healing,
  fortification,
  other,
}

enum ActiveUnitOrderCancelCommandView {
  unitCancel,
  workerJobCancel,
  workerAssignmentCancel,
}

enum ActiveUnitOrderCancellationRejectionCodeView {
  matchFinished,
  turnPlayerNotActive,
  unitDefinitionMissing,
  stateRevisionOverflow,
}

/// Engine-selected replacement mode; unrelated native activity may coexist.
final class ActiveUnitOrderView {
  const ActiveUnitOrderView({
    required this.kind,
    required this.cancelCommand,
    required this.cancellationRejectionCode,
  });

  final ActiveUnitOrderKindView kind;
  final ActiveUnitOrderCancelCommandView cancelCommand;
  final ActiveUnitOrderCancellationRejectionCodeView? cancellationRejectionCode;

  bool get canCancel => cancellationRejectionCode == null;
}

/// Queued movement fact and native ETA beyond the current turn.
final class QueuedUnitMoveView {
  const QueuedUnitMoveView({required this.futureTurns});

  final int? futureTurns;
}
