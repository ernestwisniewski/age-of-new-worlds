part of 'engine_game_session_gateway.dart';

extension _EngineGameCombatSession on EngineGameSessionGateway {
  Future<T> _serializeCombat<T>({
    required int expectedRevision,
    required Future<T> Function(EngineGameSessionContextReader) operation,
    SessionStampView? previewStamp,
  }) async {
    try {
      final requested = _context();
      final loadGeneration = _loadGeneration;
      _validateCombatRequest(requested, expectedRevision, previewStamp);
      return await _serialize(
        () => operation(() => _currentCombatContext(requested, loadGeneration)),
      );
    } on EngineSessionTransportException catch (error) {
      throw CombatSessionException(
        code: error.code,
        message: 'The combat request could not be completed.',
        diagnosticCause: error.diagnosticCause,
        diagnosticStackTrace: error.diagnosticStackTrace,
        resyncedPlayer: error.resyncedPlayer,
      );
    } on FormatException catch (error, stackTrace) {
      throw CombatSessionException(
        code: 'invalid_session_protocol',
        message: 'The combat request no longer matches its recipient.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }

  EngineGameSessionContext _currentCombatContext(
    EngineGameSessionContext requested,
    int loadGeneration,
  ) {
    final current = _context();
    if (loadGeneration != _loadGeneration ||
        requested.generation != current.generation ||
        !identical(requested.session, current.session) ||
        requested.actorPlayerId != current.actorPlayerId ||
        requested.player.actorPlayerId != current.player.actorPlayerId ||
        !_sameQueuedCombatStamp(requested.player.stamp, current.player.stamp)) {
      throw const CombatSessionException(
        code: 'combat_request_superseded',
        message: 'A newer recipient replaced this queued combat request.',
      );
    }
    return current;
  }
}

void _validateCombatRequest(
  EngineGameSessionContext context,
  int expectedRevision,
  SessionStampView? previewStamp,
) {
  if (context.actorPlayerId != context.player.actorPlayerId ||
      context.player.stamp.revision != expectedRevision ||
      (previewStamp != null &&
          !_sameQueuedCombatStamp(previewStamp, context.player.stamp))) {
    throw const FormatException('Combat request recipient is stale.');
  }
}

bool _sameQueuedCombatStamp(SessionStampView left, SessionStampView right) =>
    left.revision == right.revision &&
    left.stateDigest == right.stateDigest &&
    left.mapHash == right.mapHash &&
    left.rulesetHash == right.rulesetHash;
