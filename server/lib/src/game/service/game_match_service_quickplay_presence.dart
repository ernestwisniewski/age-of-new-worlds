part of 'game_match_service.dart';

Future<void> _refreshQuickplayLobby(
  Session session,
  String matchId,
) => session.db.transaction((transaction) async {
  final match = await _matchByPublicId(
    session,
    matchId,
    transaction: transaction,
    lock: true,
  );
  if (match.state != _matchStateLobby) return;
  final publication = await _listing(
    session,
    match.id!,
    transaction: transaction,
  );
  if (publication?.visibility != 'quickplay') return;
  final claims = await _matchParticipants(
    session,
    match.id!,
    transaction: transaction,
    lock: true,
  );
  final host = claims
      .where(
        (claim) =>
            claim.playerId == match.hostPlayerId && _isActiveParticipant(claim),
      )
      .firstOrNull;
  if (host == null) return;
  final connected = await _connectedLobbyParticipants(
    session,
    match.id!,
    transaction: transaction,
  );
  final now = DateTime.now().toUtc();
  final hostConnected = connected.contains((
    host.id!,
    host.userIdentifier,
    host.joinedAt,
  ));
  await GameLobbyListing.db.updateRow(
    session,
    publication!.copyWith(
      availableUntil: hostConnected ? now.add(_lobbyConnectionLifetime) : now,
    ),
    transaction: transaction,
  );
  // Use the same authoritative readiness/presence gate as a manual host start.
  if (_lobbyView(match, host, claims, connected).canStart) {
    await _activateLobby(session, transaction, match, now);
  }
});
