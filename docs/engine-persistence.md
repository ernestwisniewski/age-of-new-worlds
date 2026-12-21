# Saves and replay

A save resumes a game at one point. A replay verifies how the game
reached each recorded position. Both depend on matching content and
engine behavior.

| [Document](../engine/crates/aonw_contracts/src/persistence.rs) | Contents |
| --- | --- |
| `SaveGameDto` | Complete game state, content identities, actor, event offset, state digest and activity histories |
| `ReplayLogDto` | Checkpoints, activity journals, commands, context and recorded results |

Rust writes schema 3. It reads schema 2 with the same supported
[behavior fingerprint](../engine/crates/aonw_engine/src/lib.rs). Schema 2 has
no activity history, so recording starts at its verified checkpoint.
A load restores generated deposits and artifacts without rerunning setup.

The fingerprint identifies the rules that produce the next state. For
example, behavior 5 includes [fortified recovery](game-design/combat-preview.md#healing).
The [server](multiplayer-protocol.md#recovery-and-compatibility) checks the
same identity before restoring a live match.

## City founding history

`cityFoundingOrder` lists each surviving city once, in founding order.
Completion appends a city, capture preserves its position and destruction
removes it. The main city registry stays sorted by ID.

An empty list and an absent field have different digests. Older saves
without the field must continue to omit it. The [replay checks](../engine/crates/aonw_local_runtime/tests/local_session/replay_signature.rs)
cover both cases. Keep a backup before upgrading because older binaries
reject the new field.

## Replay verification

[Verification](../engine/crates/aonw_local_runtime/src/persistence/verification.rs)
checks the recipient's recorded command result as well as game state.
The `projection-2:` prefix identifies the current receipt encoding.
Untagged receipts retain their historical encoding during verification.
Older binaries cannot verify the new receipts. See [ADR 0017](adr/0017-recipient-facts-and-replay-receipts.md).

Read-only queries, toolbar choices, founding previews and card sorting leave
the journal untouched. [ADR 0016](adr/0016-recipient-queries-and-ui-policy.md)
covers earlier recorded results for pending actions.

## Native write and restore contract

[PersistenceFileStore](../engine/crates/aonw_local_runtime/src/persistence_file.rs)
handles file access outside the pure rules.

1. Serialize and validate the save.
2. Write a unique temporary file beside the destination and sync it.
3. Move a valid primary to the backup. Reject a corrupt primary before
   replacing a good backup.
4. Rename the temporary file atomically and sync the directory where supported.
5. Roll back the displaced primary if installation fails.

On restore, validate the primary against the map and ruleset before replacing
the open session. If the primary fails, validate the backup with the same
reader and promote it to repair the primary. If both fail, keep the current
session intact. Reject duplicate or unknown fields and unsupported versions.

See [browser storage](web.md) for IndexedDB and [online history](match-history.md)
for server checkpoints.

## Shared replay presentation

Each verified frame gets fresh inspection state. Keep the Flame world,
camera and map mounted. A seek closes details, retires outstanding queries
and pauses input, even if the player requested the same position. Pausing or
changing speed keeps the current inspection active.

Queries can inspect resources, cities, research, units and diplomacy.
Commands, saving, automation and handoff are disabled. Single forward
steps play command effects. Opening, jumping or repeating a frame clears
those effects.

## Tests

- `make engine-quality-check` covers [fixtures](../engine/fixtures/persistence/manifest.json),
  [restore scenarios](../engine/fixtures/persistence/restore-scenarios.json),
  corrupt files, backup recovery and rejected replacements.
- `make flutter-client-device-test` includes the [native replay test](../clients/aonw_flutter/integration_test/replay_hud_native_test.dart).
  It checks the final digest, fresh query identities and read-only playback.
