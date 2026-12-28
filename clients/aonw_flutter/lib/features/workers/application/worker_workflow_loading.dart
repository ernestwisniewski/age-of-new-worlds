part of 'worker_workflow.dart';

extension WorkerWorkflowLoading on WorkerWorkflow {
  Future<void> _load({
    required String unitId,
    required WorkerStateReader readState,
    required WorkerStatePublisher publish,
    required WorkerDisposed isDisposed,
  }) async {
    final current = _selectedWorker(readState(), unitId);
    if (current == null) return;
    final revision = current.recipient.stamp.revision;
    GameSessionReady? pendingRequest() {
      if (isDisposed()) return null;
      final ready = _selectedWorkerAtRevision(readState(), unitId, revision);
      return identical(ready?.interaction.worker, current.interaction.worker)
          ? ready
          : null;
    }

    try {
      final options = await _session.workerOptions(
        expectedRevision: revision,
        unitId: unitId,
      );
      final ready = pendingRequest();
      if (ready == null) return;
      if (!options.isCurrentFor(ready.recipient, unitId)) {
        throw const WorkerSessionException(
          code: 'invalid_session_protocol',
          message: 'Worker options do not match the selected worker.',
        );
      }
      publish(
        ready.withInteraction(
          ready.interaction.copyWith(
            worker: _loadedWorkerState(ready, options),
          ),
        ),
      );
    } on WorkerSessionException catch (error, stackTrace) {
      final ready = pendingRequest();
      if (ready == null) return;
      _report(error, stackTrace);
      publish(_loadFailure(ready, error));
    } on Object catch (error, stackTrace) {
      final ready = pendingRequest();
      if (ready == null) return;
      _diagnosticReporter('unexpected_worker_failure', error, stackTrace);
      publish(_unexpectedLoadFailure(ready));
    }
  }
}

GameSessionReady _loadFailure(
  GameSessionReady current,
  WorkerSessionException error,
) => current.withInteraction(
  current.interaction.copyWith(
    worker: WorkerState(
      unitId: current.interaction.selectedUnitId!,
      failure: WorkerFailureView(_failureCode(error.code)),
    ),
  ),
);

GameSessionReady _unexpectedLoadFailure(GameSessionReady current) =>
    current.withInteraction(
      current.interaction.copyWith(
        worker: WorkerState(
          unitId: current.interaction.selectedUnitId!,
          failure: const WorkerFailureView(WorkerFailureCode.requestFailed),
        ),
      ),
    );

WorkerState _loadedWorkerState(
  GameSessionReady current,
  WorkerOptionsView options,
) {
  final worker = current.interaction.worker!;
  final pending = current.recipient.pendingAction;
  final resumed =
      worker.loading &&
          pending is PendingWorkerActionSelectionView &&
          pending.unitId == worker.unitId
      ? pending
      : null;
  final preview = resumed?.improvement ?? worker.previewedImprovement;
  final validPreview = options.improvements.any(
    (option) => option.improvement == preview,
  );
  return worker.copyWith(
    loading: false,
    options: options,
    clearFailure: true,
    actionsOpen:
        (worker.actionsOpen && worker.previewedRoad == null) || resumed != null,
    previewedImprovement: preview,
    clearPreview: !validPreview,
  );
}
