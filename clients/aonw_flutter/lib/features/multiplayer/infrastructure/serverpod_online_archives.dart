part of 'serverpod_multiplayer_session.dart';

extension _ServerpodOnlineArchives on ServerpodMultiplayerSession {
  Future<MatchHistoryEntryView> _readArchive(String matchId) =>
      _archiveRequest((client) async {
        final result = _decodeArchiveEntry(
          await client.game.matchArchive(matchId),
        );
        if (result.match.matchId != matchId) {
          throw const FormatException('Archive match identity changed.');
        }
        return result;
      });

  Future<T> _archiveRequest<T>(Future<T> Function(server.Client) action) async {
    _ensureAuthenticated();
    final user = _userId;
    final token = _refreshToken;
    final client = server.Client(
      _config.host,
      connectionTimeout: _config.requestTimeout,
    )..authKeyProvider = _FixedAccountAuthProvider(_authProvider.token!);
    try {
      final result = await action(client);
      _ensureAuthenticated();
      if (_userId != user || _refreshToken != token) {
        throw const MultiplayerSessionException(
          code: 'history_session_changed',
          message: 'The archive account changed.',
        );
      }
      return result;
    } on Object catch (error, stackTrace) {
      throw _translate(error, stackTrace);
    } finally {
      client.close();
    }
  }

  Future<String> _exportReference(String matchId) =>
      _archiveRequest((client) async {
        final document = await client.game.exportMatchReference(matchId);
        return OnlineReferenceEnvelope.wrap(
          origin: _config.host,
          document: document,
        );
      });

  Future<MatchHistoryEntryView> _inspectReference(String document) async {
    final reference = OnlineReferenceEnvelope.unwrap(
      origin: _config.host,
      document: document,
    );
    return _archiveRequest(
      (client) async => _decodeArchiveEntry(
        await client.game.inspectMatchReference(reference),
      ),
    );
  }
}
