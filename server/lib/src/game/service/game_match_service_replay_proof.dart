part of 'game_match_service.dart';

/// Rechecks immutable source bytes even on a cache hit. This catches edited,
/// missing or additional rows without replaying all commands again in Rust.
Future<String> _replayProof(
  Session session,
  _ReplayAccess access,
  String build,
) async {
  final match = access.match;
  final rows = await session.db.unsafeQuery(
    '''SELECT count(*), encode(sha256(convert_to(COALESCE(string_agg(
      encode(sha256(convert_to(jsonb_build_array("revision", "actorPlayerId",
        "commandKind", "commandJson", "stateDigest", "initialEventOffset",
        "finalEventOffset")::text, 'UTF8')), 'hex'), '' ORDER BY "revision"), ''),
      'UTF8')), 'hex')
      FROM aonw_game_replay_entry WHERE "matchId" = @matchId AND "revision" <= @revision''',
    parameters: QueryParameters.named({
      'matchId': match.id!,
      'revision': access.throughRevision,
    }),
    transaction: access.transaction,
  );
  if (rows.single[0] != access.entryCount) throw _error('replay_mismatch');
  final head = access.throughRevision == match.revision;
  final snapshot = head
      ? await _snapshot(
          session,
          match.id!,
          access.playerId,
          transaction: access.transaction,
        )
      : null;
  return sha256
      .convert(
        utf8.encode(
          jsonEncode([
            build,
            match.publicId,
            access.playerId,
            access.throughRevision,
            match.mapDocument,
            match.mapHash,
            match.rulesetId,
            match.rulesetHash,
            match.replayBehaviorFingerprint,
            match.initialRevision,
            match.initialStateDigest,
            match.initialStateJson,
            rows.single[1],
            if (head) ...[
              match.canonicalStateJson,
              match.eventOffset,
              snapshot!.snapshotJson,
            ],
          ]),
        ),
      )
      .toString();
}
