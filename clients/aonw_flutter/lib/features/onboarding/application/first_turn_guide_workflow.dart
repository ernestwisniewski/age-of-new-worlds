import 'dart:async';
import '../../map/application/client_session_identity.dart';
import 'first_turn_guide_progress.dart';

typedef FirstTurnGuideDiagnostic =
    void Function(Object error, StackTrace stackTrace);

/// Retains interface progress across recipients, routes and persisted archives.
final class FirstTurnGuideWorkflow {
  FirstTurnGuideWorkflow({
    required FirstTurnGuideStore store,
    required void Function() onChanged,
    required FirstTurnGuideDiagnostic onFailure,
  }) : _store = store,
       _onChanged = onChanged,
       _onFailure = onFailure;
  final FirstTurnGuideStore _store;
  final void Function() _onChanged;
  final FirstTurnGuideDiagnostic _onFailure;
  ClientSessionIdentity? _identity;
  Map<String, FirstTurnGuideProgress> _players = {};
  Future<void> _writes = Future<void>.value();
  bool _loaded = false;
  bool _disposed = false;
  int _generation = 0;

  bool get loaded => _loaded;
  bool hasProgress(String playerId) => _players.containsKey(playerId);
  FirstTurnGuideProgress progress(String playerId) =>
      _players[playerId] ?? const FirstTurnGuideProgress();

  Future<void> observe(ClientSessionIdentity identity) async {
    if (_disposed) return;
    final previous = _identity;
    _identity = identity;
    if (identical(previous?.instance, identity.instance)) {
      if (_loaded &&
          !identity.storageKeys.every(previous!.storageKeys.contains)) {
        _persist();
      }
      return;
    }
    final generation = ++_generation;
    _players = {};
    _loaded = identity.restoreKey == null;
    if (_loaded) {
      _onChanged();
      return;
    }
    await _restore(identity, generation);
  }

  Future<void> _restore(ClientSessionIdentity identity, int generation) async {
    try {
      await _writes;
      final players = await _store.load(identity.restoreKey!);
      if (_disposed || generation != _generation) return;
      _players = Map.of(players);
    } on Object catch (error, stackTrace) {
      if (_disposed || generation != _generation) return;
      _onFailure(error, stackTrace);
    }
    if (_disposed || generation != _generation) return;
    _loaded = true;
    if (!_identity!.storageKeys.every(identity.storageKeys.contains)) {
      _persist();
    }
    _onChanged();
  }

  void update(String playerId, FirstTurnGuideProgress progress) {
    if (_disposed || !_loaded || _identity == null) return;
    _players[playerId] = progress;
    _onChanged();
    _persist();
  }

  void _persist() {
    final keys = _identity!.storageKeys.toList();
    final snapshot = Map<String, FirstTurnGuideProgress>.unmodifiable(_players);
    _writes = _writes.then((_) async {
      for (final key in keys) {
        try {
          await _store.save(key, snapshot);
        } on Object catch (error, stackTrace) {
          if (!_disposed) _onFailure(error, stackTrace);
        }
      }
    });
  }

  Future<void> flush() => _writes;
  void dispose() {
    _disposed = true;
    _generation += 1;
  }
}
