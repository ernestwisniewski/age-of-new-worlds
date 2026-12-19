import 'dart:async';
import 'dart:js_interop';

import 'package:aonw_flutter/features/local_game/application/local_game_catalog.dart';
import 'package:aonw_flutter/features/map/read_model/player_map_view.dart';
import 'package:aonw_flutter/features/replay/application/local_replay_store.dart';
import 'package:aonw_flutter/features/save_game/application/local_save_store.dart';
import 'package:aonw_flutter/features/save_game/infrastructure/local_save_slots.dart';
import 'package:aonw_flutter/infrastructure/storage/indexed_db_documents.dart';
import 'package:aonw_flutter/infrastructure/storage/platform_game_stores_web.dart';
import 'package:web/web.dart' as web;

const _scenario = LocalGameScenarioView.dravonia;

void _check(bool condition, String reason) {
  if (!condition) throw StateError(reason);
}

Future<({String save, String replay})> roundTripStorage(
  String save,
  String replay,
) => withIsolatedStorage((db) async {
  const scenario = LocalGameScenarioView.starterDuel;
  await BrowserSaveStore(
    db,
  ).create(scenario: scenario, name: 'Engine', document: save);
  await BrowserReplayStore(db).write(scenario, replay);
  final reopened = IndexedDbDocuments(databaseName: db.databaseName);
  final saves = BrowserSaveStore(reopened);
  final slot = (await saves.list()).single;
  final restored = await saves.read(slot, LocalSaveCopyView.primary);
  final recording = await BrowserReplayStore(
    reopened,
  ).read(scenario, LocalReplayCopyView.primary);
  if (restored == null || recording == null) {
    throw StateError('Missing stored engine document.');
  }
  return (save: restored, replay: recording);
});

Future<void> checkBrowserStorage() => withIsolatedStorage((db) async {
  await _namedSlots(db);
  await _autosaves(db);
  await _replays(db);
  final reopened = BrowserSaveStore(db);
  final slots = await reopened.list();
  _check(slots.length == 5, 'Save and replay namespaces overlap.');
  _check(slots.where((slot) => slot.automatic).length == 3, 'Autosave count');
  for (var i = 1; i < slots.length; i++) {
    _check(!slots[i].savedAt.isAfter(slots[i - 1].savedAt), 'Slot order');
  }
});

Future<T> withIsolatedStorage<T>(
  Future<T> Function(IndexedDbDocuments) run,
) async {
  final name = 'aonw-storage-test-${newSaveSuffix()}';
  try {
    return await run(IndexedDbDocuments(databaseName: name));
  } finally {
    final deleted = Completer<void>();
    final request = web.window.indexedDB.deleteDatabase(name);
    request.onsuccess = ((web.Event _) => deleted.complete()).toJS;
    request.onerror = ((web.Event _) {
      deleted.completeError(StateError('Could not delete test database.'));
    }).toJS;
    await deleted.future.timeout(const Duration(seconds: 5));
  }
}

Future<void> _namedSlots(IndexedDbDocuments db) async {
  const opaque = '{"city":"Łódź","seed":9223372036854775807}';
  final saves = BrowserSaveStore(db);
  final slot = await saves.create(
    scenario: _scenario,
    name: '  Wyprawa  ',
    document: opaque,
  );
  final other = await saves.create(
    scenario: _scenario,
    name: null,
    document: 'other',
  );
  _check(slot.id != other.id, 'Two saves used the same slot.');
  _check(await saves.read(slot, LocalSaveCopyView.backup) == null, 'Backup');
  final updated = await saves.write(slot, 'new');
  final reopened = BrowserSaveStore(db);
  final slots = await reopened.list();
  final restored = slots.singleWhere((entry) => entry.id == updated.id);
  _check(restored.name == 'Wyprawa', 'Save name was lost.');
  _check(restored.savedAt == updated.savedAt, 'Save timestamp was lost.');
  try {
    await saves.write(slot, '');
    throw StateError('An empty save overwrote a valid save.');
  } on LocalSaveStoreException catch (error) {
    _check(error.code == 'save_size_invalid', 'Save size error');
  }
  try {
    await db.write(slot.id, 'duplicate', create: true, metadata: '{}');
    throw const FormatException('Duplicate insertion should abort.');
  } on StateError catch (error) {
    _check(error.message.contains('IndexedDB'), 'Unexpected insert error');
  }
  _check(
    await reopened.read(restored, LocalSaveCopyView.primary) == 'new',
    'Primary',
  );
  _check(
    await reopened.read(restored, LocalSaveCopyView.backup) == opaque,
    'Backup',
  );
  _check(
    await reopened.read(other, LocalSaveCopyView.primary) == 'other',
    'Isolation',
  );
}

Future<void> _autosaves(IndexedDbDocuments db) async {
  final saves = BrowserSaveStore(db);
  Future<LocalSaveSlotView> auto(
    String document, {
    bool hotseat = false,
    MatchTurnModeView mode = MatchTurnModeView.sequential,
  }) => saves.writeAutomatic(
    scenario: _scenario,
    privateHandoff: hotseat,
    turnMode: mode,
    document: document,
  );
  final first = await auto('one');
  await auto('two');
  final last = await auto('three');
  _check(first.id == last.id, 'Autosave slot grew unbounded.');
  await auto('private', hotseat: true);
  await auto('parallel', mode: MatchTurnModeView.simultaneous);
  _check(
    await saves.read(last, LocalSaveCopyView.primary) == 'three',
    'Autosave',
  );
  _check(await saves.read(last, LocalSaveCopyView.backup) == 'two', 'Rotation');
}

Future<void> _replays(IndexedDbDocuments db) async {
  final replays = BrowserReplayStore(db);
  _check(!await replays.contains(_scenario), 'Unexpected replay');
  await replays.write(_scenario, 'one');
  await replays.write(_scenario, 'two');
  final reopened = BrowserReplayStore(db);
  _check(await reopened.contains(_scenario), 'Replay disappeared.');
  _check(
    await reopened.read(_scenario, LocalReplayCopyView.primary) == 'two',
    'Replay',
  );
  _check(
    await reopened.read(_scenario, LocalReplayCopyView.backup) == 'one',
    'Backup',
  );
}
