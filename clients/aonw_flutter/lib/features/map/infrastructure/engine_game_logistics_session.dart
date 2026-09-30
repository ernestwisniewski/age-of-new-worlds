part of 'engine_game_session_gateway.dart';

extension _EngineGameLogisticsSession on EngineGameSessionGateway {
  Future<T> _serializeLogistics<T>({
    required int expectedRevision,
    required Future<T> Function(EngineGameSessionContextReader) operation,
  }) async {
    try {
      final requested = _context();
      final loadGeneration = _loadGeneration;
      if (requested.actorPlayerId != requested.player.actorPlayerId ||
          requested.player.stamp.revision != expectedRevision) {
        throw const FormatException('Logistics request recipient is stale.');
      }
      return await _serialize(
        () => operation(
          () => _currentLogisticsContext(requested, loadGeneration),
        ),
      );
    } on EngineSessionTransportException catch (error) {
      throw UnitLogisticsSessionException(
        code: error.code,
        message: 'The logistics request could not be completed.',
        diagnosticCause: error.diagnosticCause,
        diagnosticStackTrace: error.diagnosticStackTrace,
        resyncedPlayer: error.resyncedPlayer,
      );
    } on FormatException catch (error, stackTrace) {
      throw UnitLogisticsSessionException(
        code: 'invalid_session_protocol',
        message: 'The logistics request no longer matches its recipient.',
        diagnosticCause: error,
        diagnosticStackTrace: stackTrace,
      );
    }
  }

  EngineGameSessionContext _currentLogisticsContext(
    EngineGameSessionContext requested,
    int loadGeneration,
  ) {
    final current = _context();
    if (loadGeneration != _loadGeneration ||
        requested.generation != current.generation ||
        !identical(requested.session, current.session) ||
        requested.actorPlayerId != current.actorPlayerId ||
        requested.player.actorPlayerId != current.player.actorPlayerId ||
        (
              requested.player.stamp.revision,
              requested.player.stamp.stateDigest,
              requested.player.stamp.mapHash,
              requested.player.stamp.rulesetHash,
            ) !=
            (
              current.player.stamp.revision,
              current.player.stamp.stateDigest,
              current.player.stamp.mapHash,
              current.player.stamp.rulesetHash,
            )) {
      throw const UnitLogisticsSessionException(
        code: 'unit_logistics_request_superseded',
        message: 'A newer recipient replaced this queued logistics request.',
      );
    }
    return current;
  }
}
