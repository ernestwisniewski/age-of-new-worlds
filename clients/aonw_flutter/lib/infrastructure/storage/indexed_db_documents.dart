import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Reading the slot index never loads game documents.
final class IndexedDbDocuments {
  const IndexedDbDocuments({this.databaseName = 'aonw-local-games'});

  final String databaseName;
  static const _slots = 'slots';
  static const _primary = 'primary';
  static const _backup = 'backup';

  Future<Map<String, String>> metadata() async {
    late final web.IDBRequest keys;
    late final web.IDBRequest values;
    await _run(const [_slots], 'readonly', (tx) {
      final slots = tx.objectStore(_slots);
      keys = slots.getAllKeys();
      values = slots.getAll();
    });
    final ids = (keys.result as JSArray<JSString>).toDart;
    final entries = (values.result as JSArray<JSString>).toDart;
    return {
      for (var i = 0; i < ids.length; i++) ids[i].toDart: entries[i].toDart,
    };
  }

  Future<bool> contains(String key) async {
    late final web.IDBRequest primary;
    late final web.IDBRequest backup;
    await _run(const [_primary, _backup], 'readonly', (tx) {
      primary = tx.objectStore(_primary).getKey(key.toJS);
      backup = tx.objectStore(_backup).getKey(key.toJS);
    });
    return primary.result != null || backup.result != null;
  }

  Future<String?> read(String key, {required bool backup}) async {
    final store = backup ? _backup : _primary;
    late final web.IDBRequest request;
    await _run([store], 'readonly', (tx) {
      request = tx.objectStore(store).get(key.toJS);
    });
    return (request.result as JSString?)?.toDart;
  }

  /// Rotate inside the same read/write transaction, including across tabs.
  /// A quota error rolls back the index and both document copies together.
  Future<void> write(
    String key,
    String document, {
    String? metadata,
    bool create = false,
  }) {
    final stores = [_primary, _backup, if (metadata != null) _slots];
    return _run(stores, 'readwrite', (tx) {
      final primary = tx.objectStore(_primary);
      final id = key.toJS;
      if (create) {
        primary.add(document.toJS, id);
        if (metadata != null) tx.objectStore(_slots).add(metadata.toJS, id);
        return;
      }
      final previous = primary.get(id);
      previous.onsuccess = ((web.Event _) {
        final value = previous.result;
        if (value != null) tx.objectStore(_backup).put(value, id);
      }).toJS;
      primary.put(document.toJS, id);
      if (metadata != null) tx.objectStore(_slots).put(metadata.toJS, id);
    });
  }

  // Issue requests synchronously. Awaiting a Future between IDB calls can
  // let the browser commit a transaction before every request has been queued.
  Future<void> _run(
    List<String> stores,
    String mode,
    void Function(web.IDBTransaction) schedule,
  ) async {
    final db = await _open();
    try {
      final names = [for (final store in stores) store.toJS].toJS;
      final tx = db.transaction(names, mode);
      final done = Completer<void>();
      tx.oncomplete = ((web.Event _) => done.complete()).toJS;
      tx.onabort = ((web.Event _) {
        final reason = tx.error?.name ?? 'transaction aborted';
        done.completeError(StateError('IndexedDB: $reason'));
      }).toJS;
      try {
        schedule(tx);
      } on Object {
        tx.abort();
      }
      await done.future;
    } finally {
      db.close();
    }
  }

  Future<web.IDBDatabase> _open() {
    final result = Completer<web.IDBDatabase>();
    final open = web.window.indexedDB.open(databaseName, 1);
    open.onupgradeneeded = ((web.Event _) {
      final db = open.result as web.IDBDatabase;
      for (final name in const [_slots, _primary, _backup]) {
        db.createObjectStore(name);
      }
    }).toJS;
    open.onblocked = ((web.Event _) {
      if (!result.isCompleted) {
        result.completeError(StateError('IndexedDB upgrade blocked.'));
      }
    }).toJS;
    open.onerror = ((web.Event _) {
      if (!result.isCompleted) {
        result.completeError(StateError('IndexedDB: ${open.error?.name}'));
      }
    }).toJS;
    open.onsuccess = ((web.Event _) {
      final db = open.result as web.IDBDatabase;
      if (result.isCompleted) {
        db.close();
      } else {
        result.complete(db);
      }
    }).toJS;
    return result.future;
  }
}
