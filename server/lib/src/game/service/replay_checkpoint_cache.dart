import 'dart:convert';

/// Process-local, bounded storage for server-only, fully verified replay states.
/// A proof identifies all journal/input bytes and the authenticated recipient.
final class ReplayCheckpointCache {
  ReplayCheckpointCache({
    this.maximumBytes = 32 * 1024 * 1024,
    this.capacity = 128,
  }) {
    if (maximumBytes < 1 || capacity < 1) {
      throw ArgumentError('Invalid replay cache budget.');
    }
  }

  final int maximumBytes;
  final int capacity;
  final _entries = <(String, int), String>{};
  var _retainedBytes = 0;
  var _hits = 0;

  int get retainedBytes => _retainedBytes;
  int get length => _entries.length;
  int get hits => _hits;

  ({int position, Map<String, Object?> result})? nearest(
    String proof,
    int position,
  ) {
    (String, int)? selected;
    for (final key in _entries.keys) {
      if (key.$1 == proof &&
          key.$2 <= position &&
          (selected == null || key.$2 > selected.$2)) {
        selected = key;
      }
    }
    if (selected == null) return null;
    final document = _entries.remove(selected)!;
    _entries[selected] = document;
    _hits++;
    return (
      position: selected.$2,
      result: jsonDecode(document) as Map<String, Object?>,
    );
  }

  void store(String proof, int position, Map<String, Object?> result) =>
      _storeDocument((proof, position), jsonEncode(result));

  /// Called only after every staged checkpoint has passed terminal validation.
  void mergeVerified(ReplayCheckpointCache staged) {
    for (final entry in staged._entries.entries) {
      _storeDocument(entry.key, entry.value);
    }
  }

  void _storeDocument((String, int) key, String document) {
    final bytes = _storageBytes(key, document);
    if (bytes > maximumBytes) return;
    final previous = _entries.remove(key);
    if (previous != null) _retainedBytes -= _storageBytes(key, previous);
    while (_entries.isNotEmpty &&
        (_retainedBytes + bytes > maximumBytes ||
            _entries.length >= capacity)) {
      final oldest = _entries.keys.first;
      _retainedBytes -= _storageBytes(oldest, _entries.remove(oldest)!);
    }
    _entries[key] = document;
    _retainedBytes += bytes;
  }

  // Two bytes per UTF-16 code unit plus a conservative entry/key allowance.
  static int _storageBytes((String, int) key, String document) =>
      2 * (document.length + key.$1.length) + 512;
}
