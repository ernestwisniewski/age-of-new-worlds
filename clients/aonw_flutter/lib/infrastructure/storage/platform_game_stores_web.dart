import 'dart:convert';

import '../../features/local_game/application/local_game_catalog.dart';
import '../../features/map/read_model/player_map_view.dart';
import '../../features/replay/application/local_replay_store.dart';
import '../../features/save_game/application/local_autosave_store.dart';
import '../../features/save_game/application/local_save_store.dart';
import '../../features/save_game/infrastructure/local_save_slots.dart';
import 'indexed_db_documents.dart';

LocalSaveStore createLocalSaveStore() =>
    const BrowserSaveStore(IndexedDbDocuments());

LocalReplayStore createLocalReplayStore() =>
    const BrowserReplayStore(IndexedDbDocuments());

/// Persist the engine's exact JSON string. Dart owns only the slot metadata.
final class BrowserSaveStore implements LocalSaveStore, LocalAutosaveStore {
  const BrowserSaveStore(this._documents);

  final IndexedDbDocuments _documents;

  @override
  Future<List<LocalSaveSlotView>> list() => _translate(() async {
    final metadata = await _documents.metadata();
    final slots = <LocalSaveSlotView>[];
    for (final entry in metadata.entries) {
      final inferred = saveSlotFromId(entry.key);
      if (inferred != null) slots.add(_decodeSlot(inferred, entry.value));
    }
    slots.sort((left, right) => right.savedAt.compareTo(left.savedAt));
    return List.unmodifiable(slots);
  });

  LocalSaveSlotView _decodeSlot(LocalSaveSlotView inferred, String metadata) {
    try {
      final value = jsonDecode(metadata);
      if (value is Map<String, Object?> &&
          value['savedAtUtc'] is String &&
          value['name'] is String?) {
        return LocalSaveSlotView(
          id: inferred.id,
          scenario: inferred.scenario,
          automatic: inferred.automatic,
          savedAt: DateTime.parse(value['savedAtUtc']! as String).toUtc(),
          name: normalizeSaveName(value['name'] as String?),
        );
      }
    } on FormatException {
      // A damaged index entry must not hide a recoverable save or backup.
    }
    return inferred;
  }

  @override
  Future<String?> read(LocalSaveSlotView slot, LocalSaveCopyView copy) =>
      _translate(() async {
        validateSaveSlot(slot);
        final document = await _documents.read(
          slot.id,
          backup: copy == LocalSaveCopyView.backup,
        );
        if (document != null) validateSaveDocument(document);
        return document;
      });

  @override
  Future<LocalSaveSlotView> create({
    required LocalGameScenarioView scenario,
    required String? name,
    required String document,
  }) => _translate(() {
    final slot = LocalSaveSlotView(
      id: manualSaveId(scenario, newSaveSuffix()),
      scenario: scenario,
      savedAt: DateTime.now().toUtc(),
      name: normalizeSaveName(name),
    );
    return _save(slot, document, create: true);
  });

  @override
  Future<LocalSaveSlotView> write(LocalSaveSlotView slot, String document) =>
      _translate(() {
        final updated = LocalSaveSlotView(
          id: slot.id,
          scenario: slot.scenario,
          savedAt: DateTime.now().toUtc(),
          name: normalizeSaveName(slot.name),
          automatic: slot.automatic,
        );
        return _save(updated, document);
      });

  @override
  Future<LocalSaveSlotView> writeAutomatic({
    required LocalGameScenarioView scenario,
    required bool privateHandoff,
    required MatchTurnModeView turnMode,
    required String document,
  }) => _translate(() {
    final slot = LocalSaveSlotView(
      id: automaticSaveId(scenario, privateHandoff, turnMode),
      scenario: scenario,
      savedAt: DateTime.now().toUtc(),
      automatic: true,
    );
    return _save(slot, document);
  });

  Future<LocalSaveSlotView> _save(
    LocalSaveSlotView slot,
    String document, {
    bool create = false,
  }) async {
    validateSaveSlot(slot);
    validateSaveDocument(document);
    await _documents.write(
      slot.id,
      document,
      create: create,
      metadata: jsonEncode({
        'name': slot.name,
        'savedAtUtc': slot.savedAt.toIso8601String(),
      }),
    );
    return slot;
  }

  Future<T> _translate<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on LocalSaveStoreException {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw LocalSaveStoreException(
        code: 'save_storage_failed',
        message: 'The save storage operation failed.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }
}

final class BrowserReplayStore implements LocalReplayStore {
  const BrowserReplayStore(this._documents);

  final IndexedDbDocuments _documents;

  String _key(LocalGameScenarioView scenario) => 'replay-${scenario.name}';

  @override
  Future<bool> contains(LocalGameScenarioView scenario) =>
      _translate(() => _documents.contains(_key(scenario)));

  @override
  Future<String?> read(
    LocalGameScenarioView scenario,
    LocalReplayCopyView copy,
  ) => _translate(() async {
    final document = await _documents.read(
      _key(scenario),
      backup: copy == LocalReplayCopyView.backup,
    );
    if (document != null) _validate(document);
    return document;
  });

  @override
  Future<void> write(LocalGameScenarioView scenario, String document) =>
      _translate(() {
        _validate(document);
        return _documents.write(_key(scenario), document);
      });

  void _validate(String document) {
    if (document.isEmpty ||
        utf8.encode(document).length > maxLocalReplayDocumentBytes) {
      throw const LocalReplayStoreException(
        code: 'replay_size_invalid',
        message: 'The replay document has an invalid byte length.',
      );
    }
  }

  Future<T> _translate<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on LocalReplayStoreException {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw LocalReplayStoreException(
        code: 'replay_storage_failed',
        message: 'The replay storage operation failed.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }
}
