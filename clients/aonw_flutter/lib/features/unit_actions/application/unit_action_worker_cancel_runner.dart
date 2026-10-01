part of 'unit_action_command_runner.dart';

extension _WorkerOrderCancellation on UnitActionCommandRunner {
  Future<UnitActionCommandCompletion> _cancelWorkerOrder({
    required int expectedRevision,
    required String unitId,
    required ActiveUnitOrderCancelCommandView command,
    UnitActionCompletionGuard? isCurrent,
  }) async {
    final session = _workerSession;
    if (session == null) {
      return const UnitActionCommandCompletion.failed(
        UnitActionFailure(UnitActionFailureViewCode.sessionUnavailable),
      );
    }
    try {
      final result = await session.executeWorkerAction(
        expectedRevision: expectedRevision,
        action: _workerCancellationAction(command, unitId),
      );
      return _workerCancellationCompletion(result, unitId);
    } on WorkerSessionException catch (error, stackTrace) {
      final cause = error.diagnosticCause;
      if (cause != null && (isCurrent?.call(error.resyncedPlayer) ?? true)) {
        _diagnosticReporter(
          error.code,
          cause,
          error.diagnosticStackTrace ?? stackTrace,
        );
      }
      return UnitActionCommandCompletion.failed(
        UnitActionFailure(_failureCode(error.code)),
        resyncedPlayer: error.resyncedPlayer,
      );
    } on Object catch (error, stackTrace) {
      if (isCurrent?.call(null) ?? true) {
        _diagnosticReporter(
          'unexpected_worker_cancel_failure',
          error,
          stackTrace,
        );
      }
      return const UnitActionCommandCompletion.failed(
        UnitActionFailure(UnitActionFailureViewCode.requestFailed),
      );
    }
  }
}

WorkerActionView _workerCancellationAction(
  ActiveUnitOrderCancelCommandView command,
  String unitId,
) => switch (command) {
  ActiveUnitOrderCancelCommandView.workerJobCancel => CancelWorkerJobActionView(
    unitId: unitId,
  ),
  ActiveUnitOrderCancelCommandView.workerAssignmentCancel =>
    CancelWorkerAssignmentActionView(unitId: unitId),
  ActiveUnitOrderCancelCommandView.unitCancel => throw StateError(
    'Generic cancellation uses the unit action port.',
  ),
};

UnitActionCommandCompletion _workerCancellationCompletion(
  WorkerCommandResultView result,
  String unitId,
) {
  if (result.accepted && result.player != null) {
    return UnitActionCommandCompletion.completed(
      UnitActionResultView.accepted(
        action: UnitActionKindView.cancel,
        unitId: unitId,
        player: result.player!,
      ),
    );
  }
  if (!result.accepted && result.rejectionCode != null) {
    return UnitActionCommandCompletion.failed(
      UnitActionFailure.workerRejected(result.rejectionCode!),
    );
  }
  return const UnitActionCommandCompletion.failed(
    UnitActionFailure(UnitActionFailureViewCode.responseIncompatible),
  );
}
