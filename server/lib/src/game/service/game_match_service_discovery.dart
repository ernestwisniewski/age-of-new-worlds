part of 'game_match_service.dart';

const _publicLobbyPageSize = 32;

Future<GamePublicLobbyPage> _publicLobbies(
  Session session,
  int? beforeId,
) async {
  final user = _requireUser(session);
  if (beforeId != null && beforeId <= 0) {
    throw _error('invalid_cursor', 'The directory cursor must be positive.');
  }
  final listings = await GameLobbyListing.db.find(
    session,
    where: (table) =>
        table.visibility.equals('public') &
        (beforeId == null ? Constant.bool(true) : table.id < beforeId),
    orderBy: (table) => table.id,
    orderDescending: true,
    limit: _publicLobbyPageSize + 1,
  );
  final page = listings.take(_publicLobbyPageSize).toList(growable: false);
  final matches = <GamePublicLobbyView>[];
  for (final publication in page) {
    final view = await _discoverableLobby(session, publication, user);
    if (view != null) matches.add(view);
  }
  return GamePublicLobbyPage(
    matches: matches,
    beforeListingId: listings.length > _publicLobbyPageSize
        ? page.last.id
        : null,
  );
}

Future<GamePublicLobbyView?> _discoverableLobby(
  Session session,
  GameLobbyListing publication,
  String user,
) async {
  final match = await GameMatch.db.findById(session, publication.matchId);
  if (match == null || match.state != _matchStateLobby) return null;
  final claims = await _matchParticipants(session, match.id!);
  final active = claims.where(_isActiveParticipant).toList(growable: false);
  if (active.any((claim) => claim.userIdentifier == user)) return null;
  final host = active
      .where((claim) => claim.playerId == match.hostPlayerId)
      .firstOrNull;
  if (host == null) return null;
  final connected = await _connectedLobbyParticipants(session, match.id!);
  if (!connected.contains((host.id!, host.userIdentifier, host.joinedAt))) {
    return null;
  }
  final seats = _availableLobbySeats(match, claims);
  if (seats.isEmpty) return null;
  return GamePublicLobbyView(
    match: _view(match),
    name: publication.name,
    availableSeats: seats,
    occupiedSeats: active.length,
    totalSeats: active.length + seats.length,
  );
}
