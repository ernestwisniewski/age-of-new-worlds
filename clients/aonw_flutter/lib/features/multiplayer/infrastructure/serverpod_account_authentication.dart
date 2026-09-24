part of 'serverpod_multiplayer_session.dart';

extension _ServerpodAccountAuthentication on ServerpodMultiplayerSession {
  MultiplayerAccountView _accountView(auth.AuthSuccess value) {
    final userId = value.authUserId.toString();
    if (userId.isEmpty || userId != _userId) {
      throw const MultiplayerSessionException(
        code: 'invalid_authentication_response',
        message: 'The restored account identity is invalid.',
      );
    }
    return MultiplayerAccountView(userId: userId);
  }

  Future<MultiplayerAccountView> _installAuthentication(
    auth.AuthSuccess value,
  ) async {
    final refreshToken = value.refreshToken;
    if (value.token.isEmpty || refreshToken == null || refreshToken.isEmpty) {
      throw const MultiplayerSessionException(
        code: 'invalid_authentication_response',
        message: 'The server returned incomplete authentication credentials.',
      );
    }
    final userId = value.authUserId.toString();
    if (userId.isEmpty) {
      throw const MultiplayerSessionException(
        code: 'invalid_authentication_response',
        message: 'The server returned an empty account identifier.',
      );
    }
    await _tokenStore.writeRefreshToken(refreshToken);
    _authProvider.token = value.token;
    _refreshToken = refreshToken;
    _userId = userId;
    return MultiplayerAccountView(userId: userId);
  }

  Future<auth.AuthSuccess> _rotate(String refreshToken) async {
    final previousUserId = _userId;
    final next = await _client.jwtRefresh.refreshAccessToken(
      refreshToken: refreshToken,
    );
    final account = await _installAuthentication(next);
    if (previousUserId != null && previousUserId != account.userId) {
      await _clearCredentials();
      throw const MultiplayerSessionException(
        code: 'authentication_identity_changed',
        message: 'The refreshed session changed account identity.',
      );
    }
    return next;
  }

  Future<void> _clearCredentials() async {
    _authProvider.token = null;
    _refreshToken = null;
    _userId = null;
    await _tokenStore.clear();
  }
}

extension _SessionReconnection on ServerpodMultiplayerSession {
  Future<void> _reconnectAuthentication() async {
    _ensureOpen();
    final refreshToken = _refreshToken ?? await _tokenStore.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const MultiplayerSessionException(
        code: 'authentication_required',
        message: 'The authenticated session is unavailable.',
      );
    }
    try {
      await _rotate(refreshToken);
    } on Object catch (error, stackTrace) {
      throw _translate(error, stackTrace);
    }
  }
}
