import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../application/first_turn_guide_progress.dart';

/// A bounded archive of presentation preferences, separate from engine saves.
final class SharedPreferencesFirstTurnGuideStore
    implements FirstTurnGuideStore {
  SharedPreferencesFirstTurnGuideStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'aonw.guide.sessions';
  static const maximumSessions = 64;
  static const _maximumDocumentLength = 262144;
  final SharedPreferencesAsync _preferences;
  Future<void> _tail = Future<void>.value();

  @override
  Future<Map<String, FirstTurnGuideProgress>> load(String sessionKey) async {
    await _tail;
    return Map.unmodifiable((await _read())[sessionKey] ?? {});
  }

  @override
  Future<void> save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  ) {
    final snapshot = Map<String, FirstTurnGuideProgress>.of(progress);
    final result = _tail.then((_) => _save(sessionKey, snapshot));
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  Future<void> _save(
    String sessionKey,
    Map<String, FirstTurnGuideProgress> progress,
  ) async {
    _validateId(sessionKey);
    if (progress.length > 64) {
      throw const FormatException('Too many tutorial recipients.');
    }
    for (final player in progress.keys) {
      _validateId(player);
    }
    final sessions = await _read();
    sessions.remove(sessionKey);
    sessions[sessionKey] = progress;
    while (sessions.length > maximumSessions) {
      sessions.remove(sessions.keys.first);
    }
    final document = jsonEncode({
      'version': 1,
      'sessions': {
        for (final session in sessions.entries)
          session.key: {
            for (final player in session.value.entries)
              player.key: {
                'step': player.value.step.name,
                'status': player.value.status.name,
              },
          },
      },
    });
    if (document.length > _maximumDocumentLength) {
      throw const FormatException('Tutorial archive is too large.');
    }
    await _preferences.setString(storageKey, document);
  }

  Future<Map<String, Map<String, FirstTurnGuideProgress>>> _read() async {
    final document = await _preferences.getString(storageKey);
    if (document == null) return {};
    if (document.length > _maximumDocumentLength) {
      throw const FormatException('Tutorial archive is too large.');
    }
    final Object? value = jsonDecode(document);
    if (value is! Map<String, Object?> ||
        value.length != 2 ||
        value['version'] != 1 ||
        value['sessions'] is! Map<String, Object?>) {
      throw const FormatException('Invalid tutorial archive.');
    }
    final sessions = value['sessions']! as Map<String, Object?>;
    if (sessions.length > maximumSessions) {
      throw const FormatException('Too many tutorial sessions.');
    }
    return {
      for (final entry in sessions.entries)
        entry.key: _players(entry.key, entry.value),
    };
  }
}

Map<String, FirstTurnGuideProgress> _players(String key, Object? value) {
  _validateId(key);
  if (value is! Map<String, Object?> || value.length > 64) {
    throw const FormatException('Invalid tutorial recipients.');
  }
  return {
    for (final entry in value.entries)
      entry.key: _progress(entry.key, entry.value),
  };
}

FirstTurnGuideProgress _progress(String player, Object? value) {
  _validateId(player);
  if (value is! Map<String, Object?> || value.length != 2) {
    throw const FormatException('Invalid tutorial progress.');
  }
  final step = FirstTurnGuideStep.values
      .where((step) => step.name == value['step'])
      .firstOrNull;
  final status = FirstTurnGuideStatus.values
      .where((status) => status.name == value['status'])
      .firstOrNull;
  if (step == null || status == null) {
    throw const FormatException('Unknown tutorial progress.');
  }
  return FirstTurnGuideProgress(step: step, status: status);
}

void _validateId(String value) {
  if (value.isEmpty || value.length > 256) {
    throw const FormatException('Invalid tutorial identity.');
  }
}
