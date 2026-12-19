part of 'atomic_local_save_store.dart';

extension _AtomicLocalAutosave on AtomicLocalSaveStore {
  Future<LocalSaveSlotView> _writeAutomatic(
    LocalGameScenarioView scenario,
    bool privateHandoff,
    MatchTurnModeView turnMode,
    String document,
  ) => AtomicLocalSaveStore._translate(() async {
    final slot = LocalSaveSlotView(
      id: automaticSaveId(scenario, privateHandoff, turnMode),
      scenario: scenario,
      savedAt: _clock().toUtc(),
      automatic: true,
    );
    return write(slot, document);
  });
}
