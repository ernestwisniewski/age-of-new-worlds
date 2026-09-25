part of 'critical_e2e.dart';

extension _CriticalLobbyJourney on _CriticalE2e {
  Future<sp.GameResync> _joinAndStart(
    sp.Client owner,
    sp.Client guest,
    String matchId,
  ) async {
    final lobby = await _request(owner.game.lobby(matchId));
    _expect(
      lobby.visibility == 'private' && lobby.inviteCode != null,
      'New private matches must expose an invitation to their owner.',
    );
    final joined = await _request(guest.game.joinInvitation(lobby.inviteCode!));
    _expect(
      joined.participants.singleWhere((p) => p.isCurrentUser).playerId ==
          'player-2',
      'An invitation must claim the available canonical participant.',
    );
    await _watchConnected(owner, matchId);
    await _watchConnected(guest, matchId);
    await _request(owner.game.setReady(matchId, true));
    await _request(guest.game.setReady(matchId, true));
    final ready = await _request(owner.game.lobby(matchId));
    _expect(
      ready.canStart,
      'Both connected and ready participants must permit start.',
    );
    final started = await _request(owner.game.startMatch(matchId));
    _expect(
      started.match.state == 'running',
      'A ready lobby must enter gameplay.',
    );
    final reference = await _request(owner.game.exportMatchReference(matchId));
    final imported = await _request(
      owner.game.inspectMatchReference(reference),
    );
    _expect(
      imported.match.matchId == matchId && imported.replayAvailable,
      'Online references must preserve authorized archive identity.',
    );
    final frame = await _request(owner.game.replayFrame(matchId, 0));
    _expect(
      _object(jsonDecode(frame.frameJson))['entryCount'] == 0,
      'An active match must expose its initial recipient replay.',
    );
    return _request(guest.game.resync(matchId));
  }

  Future<void> _watchConnected(sp.Client client, String matchId) async {
    final connected = Completer<void>();
    final subscription = client.game
        .watchLobby(matchId)
        .listen(
          (lobby) {
            final own = lobby.participants.singleWhere((p) => p.isCurrentUser);
            if (own.isConnected && !connected.isCompleted) connected.complete();
          },
          onError: (Object error, StackTrace stack) {
            if (!connected.isCompleted) connected.completeError(error, stack);
          },
        );
    _lobbyWatches.add(subscription);
    await _request(connected.future);
  }
}
