import '../../map/read_model/pending_action_view.dart';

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
  unitNotControlled,
  stateRevisionOverflow,
}

/// One toolbar candidate with the availability of its exact command.
final class ActiveUnitOrderView {
  const ActiveUnitOrderView({
    required this.kind,
    this.pendingSelection,
    required this.cancelCommand,
    required this.cancellationRejectionCode,
  });

  final ActiveUnitOrderKindView kind;
  final PendingActionView? pendingSelection;
  final ActiveUnitOrderCancelCommandView cancelCommand;
  final ActiveUnitOrderCancellationRejectionCodeView? cancellationRejectionCode;

  bool get canCancel => cancellationRejectionCode == null;
}

/// Queued movement fact and native ETA beyond the current turn.
final class QueuedUnitMoveView {
  const QueuedUnitMoveView({required this.futureTurns});

  final int? futureTurns;
}
