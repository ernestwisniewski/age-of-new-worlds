part of 'map_coordinator.dart';

extension MapCoordinatorLocalSave on MapCoordinator {
  bool get canTransferLocalSaves => _saveWorkflow.canTransfer;
  bool get canTransferOnlineSaves => _saveWorkflow.onlineTransfer != null;
  Future<LocalSaveTransferResultView> exportOnlineSave(String matchId) async =>
      await _saveWorkflow.onlineTransfer?.exportReference(matchId) ??
      const LocalSaveTransferResultView.failed(
        LocalSaveTransferFailureViewCode.unavailable,
      );

  Future<bool> hasLocalSave() => _saveWorkflow.hasSave();

  Future<List<LocalSaveSummaryView>> listLocalSaves() =>
      _saveWorkflow.listSaves();

  Future<LocalSaveTransferResultView> importLocalSave() =>
      _saveWorkflow.importSave();

  Future<LocalSaveTransferResultView> exportLocalSave(LocalSaveSlotView slot) =>
      _saveWorkflow.exportSave(slot);

  Future<LocalResumeResultView> resumeLocalGame(LocalSaveSlotView slot) =>
      _resumeLocalGame(() => _saveWorkflow.resume(slot));

  Future<LocalResumeResultView> resumeLatestLocalGame() =>
      _resumeLocalGame(_saveWorkflow.resumeLatest);

  Future<LocalResumeResultView> _resumeLocalGame(
    Future<LocalResumeAttemptView> Function() resume,
  ) async {
    if (_disposed || readOnly) {
      return const LocalResumeResultView.failed(
        LocalResumeFailureViewCode.unavailable,
      );
    }
    final previous = _state;
    final generation = ++_loadGeneration;
    _interactionGeneration += 1;
    _setCursor(null);
    _setState(const GameSessionLoading());
    final viewMode = await _initialMapViewMode();
    if (!_isCurrent(generation)) {
      return const LocalResumeResultView.failed(
        LocalResumeFailureViewCode.unavailable,
      );
    }
    final attempt = await resume();
    if (!_isCurrent(generation)) {
      return const LocalResumeResultView.failed(
        LocalResumeFailureViewCode.unavailable,
      );
    }
    if (!attempt.started) {
      _setState(previous);
      return LocalResumeResultView.failed(attempt.failure!);
    }
    final ready = _restoredState(attempt, viewMode);
    if (ready == null) {
      _setState(previous);
      return const LocalResumeResultView.failed(
        LocalResumeFailureViewCode.incompatible,
      );
    }
    _clientSessionIdentity = ClientSessionIdentity(
      restoreKey: 'local:${attempt.slot!.id}',
    );
    _localGameEntry = attempt.entry;
    _localSaveSlot = attempt.slot?.automatic == true ? null : attempt.slot;
    _localControlPlan = attempt.controlPlan;
    _setState(ready);
    return const LocalResumeResultView.started();
  }

  GameSessionReady? _restoredState(
    LocalResumeAttemptView attempt,
    MapViewMode viewMode,
  ) {
    final ready = GameSessionReady.initial(attempt.scene!, viewMode: viewMode);
    final controlPlan = attempt.controlPlan!;
    if (!controlPlan.requiresPrivateHandoff) return ready;
    final actor = controlPlan.participant(ready.recipient.actorPlayerId);
    if (actor == null || actor.control != LocalPlayerControlView.human) {
      return null;
    }
    return ready.withLocalHandoff(
      LocalHandoffState.awaitingConfirmation(
        playerId: actor.id,
        playerName: actor.name,
      ),
    );
  }

  void saveLocalGame() => unawaited(saveLocalGameAndWait());

  Future<bool> saveLocalGameAndWait() async {
    if (readOnly) return false;
    final current = _state;
    if (current is! GameSessionReady || _localFlowBusy(current)) return false;
    final entry = _localGameEntry;
    if (entry == null) {
      _setState(
        current.withLocalSave(
          const LocalSaveState.failed(LocalSaveFailureViewCode.unavailable),
        ),
      );
      return false;
    }
    final generation = _loadGeneration;
    _setState(current.withLocalSave(const LocalSaveState.saving()));
    final result = await _saveWorkflow.save(
      entry,
      slot: _localSaveSlot,
      isCurrent: () => _isCurrent(generation),
    );
    if (!_isCurrent(generation)) return false;
    if (result.saved) {
      _localSaveSlot = result.slot;
      _clientSessionIdentity = _clientSessionIdentity?.withSave(
        result.slot!.id,
      );
      await _captureReplay(entry);
      if (!_isCurrent(generation)) return false;
    }
    final ready = _state;
    if (ready is! GameSessionReady) return false;
    _setState(
      ready.withLocalSave(
        result.saved
            ? const LocalSaveState.saved()
            : LocalSaveState.failed(result.failure!),
      ),
    );
    return result.saved;
  }

  bool _localFlowBusy(GameSessionReady current) =>
      current.localSave.inFlight ||
      current.localAiTurn.blocksGameplay ||
      current.localHandoff.blocksGameplay;

  Future<void> _captureReplay(LocalGameCatalogEntryView entry) async {
    try {
      await _replayCapture?.captureReplay(entry);
    } on Object catch (error, stackTrace) {
      _diagnosticReporter(
        'unexpected_replay_capture_failure',
        error,
        stackTrace,
      );
    }
  }
}

LocalSaveWorkflow _createSaveWorkflow(
  GameSessionCapabilities capabilities,
  LocalSaveStore? store,
  LocalSaveTransferPort? transfer,
  OnlineArchivePort? online,
  MapDiagnosticReporter? reporter,
) => LocalSaveWorkflow(
  session: capabilities.readOnly ? null : capabilities.save,
  store: capabilities.readOnly ? null : store,
  transfer: capabilities.readOnly ? null : transfer,
  onlineTransfer: !capabilities.readOnly && online != null && transfer != null
      ? OnlineSaveTransferWorkflow(archive: online, transfer: transfer)
      : null,
  diagnosticReporter: reporter ?? _ignoreDiagnostic,
);
