# Online match history and replay

[GameEndpoint](../server/lib/src/game/game_endpoint.dart) checks the authenticated
account on every read. History and replay use durable membership. A resigned
or removed participant can still view their own history. This does not restore
permission to play or reconnect to the live game.

| Operation | Purpose |
| --- | --- |
| `matchHistory` | List completed games, newest membership first, up to 50 at a time. Pass `nextBeforeParticipantId` for the next page. |
| `matchArchive` | Check access and replay availability for one match. A lobby has no replay until play begins. |
| `exportMatchReference` and `inspectMatchReference` | Export or validate an online reference for the current player. |
| `replayFrame` and `replayQuery` | Read a position or inspect it in a running or completed game. |

## Online references

An [online reference](../server/lib/src/game/service/game_match_service_reference.dart)
identifies a match, participant, content and engine behavior. It contains no
credentials, canonical state or private orders. Import uses the configured
server origin and checks all fields against the account's membership.
A reference cannot grant access. Changing accounts clears imported cards
and invalidates outstanding requests.

## Recording a match

The server keeps an initial checkpoint with the canonical state, digest,
revision and behavior fingerprint. Games without a checkpoint may appear in
history with replay unavailable. Never reconstruct their start from the final state.

Each command that advances the revision adds a [journal entry](../server/lib/src/game/service/game_match_service_replay_journal.dart)
in the same transaction as the state, snapshots and events. It records
the actor or trusted system command, digest, revision and event offsets.
Timeouts preserve participant scope and timestamp. Retries, rejections and
no-ops add no steps. A failed journal write rolls back the transaction.

## Reading a replay

1. The first request fixes `throughRevision`. Keep this boundary on every seek
   and query so later moves in a live game cannot change the viewer's timeline.
2. The [reader](../server/lib/src/game/service/game_match_service_replay_reader.dart)
   verifies the journal through that boundary in a repeatable-read transaction.
   Rust checks identity, revision continuity, digests and offsets. At the live
   head the result must also match the stored state and recipient snapshot.
3. Return only the authenticated player's snapshot, filtered events and
   command evidence. Canonical continuations stay on the server.
   [Playback controls](engine-persistence.md#shared-replay-presentation) work
   the same way for online and local games.

A cold read verifies the whole requested range before sharing checkpoints.
The [cache](../server/lib/src/game/service/replay_checkpoint_cache.dart) keeps
verified positions every 128 commands and at viewed positions, up to 128
entries and 32 MiB of counted storage. Each request still checks authorization
and the [journal proof](../server/lib/src/game/service/game_match_service_replay_proof.dart).
A changed journal invalidates cached results. Warm reads save command execution
but still scan the journal in PostgreSQL.

Run `make server-integration-test` for membership, corruption and checkpoint
cases and `make test-start-online` for the [client journey](critical-e2e.md).
