part of 'multiplayer_coordinator.dart';

extension MultiplayerDiscovery on MultiplayerCoordinator {
  MultiplayerDiscoveryPort get _discovery => switch (_session) {
    final MultiplayerDiscoveryPort port => port,
    _ => throw const MultiplayerSessionException(
      code: 'discovery_unavailable',
      message: 'Lobby discovery is unavailable.',
    ),
  };

  Future<void> loadPublicLobbies({bool nextPage = false}) async {
    final current = _state;
    if (current is! MultiplayerLobby || current.busy) return;
    final cursor = nextPage ? current.directory?.beforeListingId : null;
    if (nextPage && cursor == null) return;
    final generation = _generation;
    _setState(current.copyWith(busy: true, clearFailure: true));
    try {
      final page = await _discovery.publicLobbies(beforeListingId: cursor);
      if (!_isCurrent(generation)) return;
      _setState(
        current.copyWith(
          busy: false,
          directory: _appendDirectory(
            nextPage ? current.directory : null,
            page,
            cursor,
          ),
        ),
      );
    } on Object catch (error, stackTrace) {
      _waitingFailure(
        current,
        generation,
        'multiplayer_discovery_failed',
        error,
        stackTrace,
      );
    }
  }

  Future<void> joinInvitation(String code) => _discoverLobby(
    (_) => _discovery.joinInvitation(code.trim()),
    'multiplayer_invitation_failed',
  );

  Future<void> quickplay(MultiplayerMatchSetupView setup) =>
      _discoverLobby((generation) async {
        final documents = await _documents.load(setup);
        if (!_isCurrent(generation)) return null;
        return _discovery.quickplay(documents);
      }, 'multiplayer_quickplay_failed');

  Future<void> _discoverLobby(
    Future<MultiplayerMatchLobbyView?> Function(int generation) operation,
    String failureCode,
  ) async {
    final current = _state;
    if (current is! MultiplayerLobby || current.busy) return;
    final generation = _generation;
    _setState(current.copyWith(busy: true, clearFailure: true));
    try {
      final lobby = await operation(generation);
      if (!_isCurrent(generation) || lobby == null) return;
      _validateLobby(lobby, matchId: lobby.match.matchId);
      if (lobby.match.phase == MultiplayerMatchPhase.lobby) {
        _setState(
          MultiplayerWaitingRoom(account: current.account, lobby: lobby),
        );
      } else if (lobby.match.phase == MultiplayerMatchPhase.running) {
        await _openStartedMatch(current.account, lobby, generation);
      } else {
        throw const FormatException('The discovered lobby is already closed.');
      }
    } on Object catch (error, stackTrace) {
      _waitingFailure(current, generation, failureCode, error, stackTrace);
    }
  }
}

PublicLobbyPageView _appendDirectory(
  PublicLobbyPageView? previous,
  PublicLobbyPageView page,
  int? cursor,
) {
  if (cursor != null &&
      page.beforeListingId != null &&
      page.beforeListingId! >= cursor) {
    throw const FormatException('The directory cursor did not advance.');
  }
  final entries = <String, PublicLobbyView>{
    for (final match in previous?.matches ?? <PublicLobbyView>[])
      match.match.matchId: match,
    for (final match in page.matches) match.match.matchId: match,
  };
  return PublicLobbyPageView(
    matches: List.unmodifiable(entries.values),
    beforeListingId: page.beforeListingId,
  );
}
