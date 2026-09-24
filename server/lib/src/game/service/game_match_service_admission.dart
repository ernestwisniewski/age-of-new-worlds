part of 'game_match_service.dart';

/// Account admission is server-owned. Canonical seat identity comes from Rust;
/// neither discovering nor claiming a seat changes game state or its digest.
final class _LobbyPublication {
  const _LobbyPublication(this.visibility, this.name);

  factory _LobbyPublication.fromRequest(GameCreateMatchRequest request) {
    if (!const {
      'private',
      'public',
      'quickplay',
    }.contains(request.visibility)) {
      throw _error('invalid_visibility', 'Unknown lobby visibility.');
    }
    final name = request.name.trim();
    if (name.runes.length > 80 || name.contains(RegExp(r'[\x00-\x1f\x7f]'))) {
      throw _error('invalid_lobby_name', 'Lobby names must fit 80 characters.');
    }
    return _LobbyPublication(request.visibility, name);
  }

  final String visibility;
  final String name;

  GameLobbyListing listing(
    int matchId, {
    required String? matchmakingKey,
    required DateTime now,
  }) => GameLobbyListing(
    matchId: matchId,
    visibility: visibility,
    name: name,
    matchmakingKey: matchmakingKey,
    availableUntil: matchmakingKey == null
        ? null
        : now.add(const Duration(minutes: 1)),
    inviteCode: visibility == 'private' ? const Uuid().v4() : null,
  );
}

Future<GameLobbyListing?> _listing(
  Session session,
  int matchId, {
  Transaction? transaction,
}) => GameLobbyListing.db.findFirstRow(
  session,
  where: (table) => table.matchId.equals(matchId),
  transaction: transaction,
);

Future<void> _requireAdmission(
  Session session,
  Transaction transaction,
  GameMatch match,
  GameParticipant? existing,
  String? inviteCode,
) async {
  if (existing != null && _isActiveParticipant(existing)) return;
  final publication = await _listing(
    session,
    match.id!,
    transaction: transaction,
  );
  if (publication?.visibility == 'private' &&
      (inviteCode == null || inviteCode != publication!.inviteCode)) {
    throw _error(
      'invitation_required',
      'This lobby requires a valid invitation.',
    );
  }
}

Future<GameLobbyView> _publishedLobbyView(
  Session session,
  GameMatch match,
  GameParticipant caller,
  List<GameParticipant> claims,
  Set<_ConnectedLobbyParticipant> connected, {
  Transaction? transaction,
}) async {
  final publication = await _listing(
    session,
    match.id!,
    transaction: transaction,
  );
  return _lobbyView(match, caller, claims, connected).copyWith(
    visibility: publication?.visibility ?? 'private',
    name: publication?.name ?? '',
    inviteCode: match.state == _matchStateLobby
        ? publication?.inviteCode
        : null,
  );
}

Future<GameLobbyView> _joinInvitation(
  Session session,
  String rawCode,
  String? preferredCountry,
) async {
  final user = _requireUser(session);
  final code = _identifier(rawCode.trim(), 'inviteCode');
  final listing = await GameLobbyListing.db.findFirstRow(
    session,
    where: (table) => table.inviteCode.equals(code),
  );
  if (listing == null) {
    throw _error('invitation_not_found', 'Invitation is unavailable.');
  }
  final matchId = await session.db.transaction((transaction) async {
    final match = await GameMatch.db.findById(
      session,
      listing.matchId,
      transaction: transaction,
      lockMode: LockMode.forUpdate,
      lockBehavior: LockBehavior.wait,
    );
    if (match == null || match.state != _matchStateLobby) {
      throw _error('invitation_not_found', 'Invitation is unavailable.');
    }
    await _joinAvailableSeat(
      session,
      transaction,
      match,
      user,
      inviteCode: code,
      preferredCountry: preferredCountry,
    );
    return match.publicId;
  });
  return _lobby(session, matchId);
}

Future<void> _joinAvailableSeat(
  Session session,
  Transaction transaction,
  GameMatch match,
  String user, {
  String? inviteCode,
  String? preferredCountry,
}) async {
  final claims = await _matchParticipants(
    session,
    match.id!,
    transaction: transaction,
    lock: true,
  );
  final existing = claims
      .where(
        (claim) => claim.userIdentifier == user && _isActiveParticipant(claim),
      )
      .firstOrNull;
  final seats = _availableLobbySeats(match, claims);
  final preferred = seats
      .where((seat) => seat.country == preferredCountry)
      .firstOrNull;
  final playerId =
      existing?.playerId ?? preferred?.playerId ?? seats.firstOrNull?.playerId;
  if (playerId == null) {
    throw _error('lobby_full', 'All human seats are occupied.');
  }
  await _joinTransaction(
    session,
    transaction,
    _ParticipantClaim(
      userIdentifier: user,
      matchId: match.publicId,
      playerId: playerId,
      inviteCode: inviteCode,
    ),
  );
}

List<GameLobbySeatView> _availableLobbySeats(
  GameMatch match,
  List<GameParticipant> claims,
) {
  final occupied = claims
      .where(_isActiveParticipant)
      .map((claim) => claim.playerId)
      .toSet();
  return [
    for (final value in _canonicalParticipants(match))
      if (_object(value, r'$.participant') case final participant
          when participant['kind'] == 'human' &&
              !occupied.contains(participant['id']))
        GameLobbySeatView(
          playerId: _string(participant['id'], r'$.participant.id'),
          name: _string(participant['name'], r'$.participant.name'),
          country: _string(participant['country'], r'$.participant.country'),
          colorValue: _nonNegativeInt(
            participant['colorValue'],
            r'$.participant.colorValue',
          ),
        ),
  ];
}
