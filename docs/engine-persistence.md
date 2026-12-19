# Engine persistence

The Rust engine emits durable schema 3 and also reads schema 2 archives produced
by the same supported behavior fingerprint. Schema 3 adds bounded, recipient-specific
activity histories to saves and replay checkpoints. Schema 2 has no such histories;
recording starts at its verified checkpoint revision. There is no conversion of
canonical gameplay or reconstruction of events preceding that checkpoint.

`SaveGameDto` owns the complete canonical state, content identities, actor,
event offset, state digest and auxiliary activity journals. `ReplayLogDto` owns a
bounded chain of canonical checkpoints, journal checkpoints and exact command
context and results. The independently versioned client API remains unchanged by
this archive extension.

The current engine behavior is 5. Fortified units recover one health point at
their owner's turn reset; this changes subsequent transitions and therefore the
durable behavior identity. Archives carrying another behavior fingerprint are
rejected at header validation. The activity extension itself does not alter
behavior, canonical state, command results or the state digest. Auxiliary
histories use a separate version 1 envelope. Hosts restore them only after
verifying canonical content and identity; these records are not cryptographic
proofs of past events.

Native server host API 18 applies the same behavior identity to live persisted
checkpoints. Serverpod forwards `GameMatch.replayBehaviorFingerprint`, including
historical null, through player/system commands, timeout preparation, queries
and projection. Rust rejects incompatible or absent identity before restoration
or execution. The discovered resources introduced in client API 48 are a projection of
the distribution already stored in the economy. Loading an archive does not
repeat the start generator. Stored snapshots and command-ledger
responses remain readable without executing new rules.

### City founding history

New scenarios store the IDs of surviving cities in `cityFoundingOrder` in
canonical saves, replay checkpoints and server state. The list starts empty.
Each founding job appends its city when it completes. A capture preserves the
position and a destruction removes the ID. Reusing the same site starts a new
entry. The main city registry remains sorted by ID. Import requires each
existing city exactly once.

Behavior 5 and schema 3 remain in use. The field is optional on input. Its
presence adds a tagged sequence to the state digest, even for an empty list.
An older save omits it throughout subsequent play. Its digest and replay
receipts retain their original encoding. The [replay checks](../engine/crates/aonw_local_runtime/tests/local_session/replay_signature.rs)
pin both signatures and reject removal of the new field. Keep a backup before
upgrading. Older binaries reject new documents that contain the field.

### Recipient queries

Client API 49 changes the read-only [unit action query](multiplayer-protocol.md#unit-action-options).
The recipient view already contains the orders used by the toolbar. On restore,
Flutter uses that view and fresh cancellation checks to choose the primary
control under [ADR 0015](adr/0015-unit-order-priority.md). Toolbar priority
is never written to saves, replay checkpoints or the command journal. This
change preserves schema 3, behavior 5 and canonical state digests.

With client API 50, a founding preview, pending-work navigation and research
card sorting leave the journal untouched. [ADR 0016](adr/0016-recipient-queries-and-ui-policy.md)
explains how the reader verifies earlier lifecycle patches for imported
pending actions.

The [current verification path](../engine/crates/aonw_local_runtime/src/persistence/verification.rs)
identifies new receipts by the `projection-2:` prefix. Existing untagged
SHA-256 receipts retain their historical encoding during verification.
Older binaries cannot verify the new replay hashes. Save compatibility is
independent of this change. See [ADR 0017](adr/0017-recipient-facts-and-replay-receipts.md).

## Native write and restore contract

`PersistenceFileStore` is an I/O boundary in `aonw_local_runtime`; pure domain
and engine crates remain filesystem-free. A write uses this sequence:

1. Serialize and strictly decode the current save contract.
2. Write a unique temporary file beside the destination and sync its contents.
3. Move a valid primary to the last-known-good backup. A corrupt primary is
   rejected without replacing an existing good backup.
4. Atomically rename the synced temporary file to the primary path and sync the
   directory where the platform exposes directory syncing.
5. Roll the displaced primary back if installation fails.

Restore validates the primary against the supplied map and ruleset without
mutating the open session. If it fails, the backup must pass the same current
contract before it is opened and promoted to repair the primary. If both fail,
the caller's session remains unchanged.

Backup uses the same strict reader as the primary. A schema 2 backup remains
readable with its matching behavior; a subsequent write emits schema 3. Unknown
fields, duplicate fields and unsupported schema or behavior versions are rejected.

## Evidence

The restore matrix covers all ten strategic command families and eight
mid-workflow states. The corruption corpus covers truncated, oversized,
duplicate-field, unknown-field, content-hash, checkpoint-chain, and exact replay
drift failures. The host recovery drill proves primary writes, backup rotation,
backup promotion, repair, and rejection without session replacement.

Run the focused gate from the repository root:

```sh
make engine-quality-check
```

The machine-readable contracts live in
`engine/fixtures/persistence/manifest.json` and `restore-matrix.json`. They
describe the supported save, replay, restore, and corruption cases directly;
the runtime does not carry a second implementation inventory.

## Shared replay presentation

Local and online playback mount the production `MapScreen` and `MapHudPanels`
with read-only session capabilities. Each verified frame gets a fresh inspection
coordinator; the Flame game, camera and world remain mounted. Resource, research,
city, unit, worker and diplomacy details use the existing recipient queries.
Research selection, production, diplomatic actions, turn progression, automation,
handoff and save commands are unavailable in a viewer.

Starting a seek retires the previous coordinator and its pending queries, closes
its details and suspends pointer, keyboard and gamepad map input. This also applies
to a seek to the same entry. The returned frame creates a new inspection scope;
changing speed or pausing keeps the current scope. Map view changes survive seeks
and the persisted preference is read when another archive opens. Opening, jumping
and repeating clear command effects; observed forward steps retain their effect
history and playback waits for the shared map to present each command.

Playback controls occupy their own area below the map. Widget coverage exercises
both phone orientations, six languages and 200% text, plus same-entry seeks,
read-only terminal inspection, route/lifecycle pauses and observed command audio.
These checks do not replace native archive, privacy or performance gates.

`integration_test/replay_hud_native_test.dart` creates a fog-enabled match and AI
turn through the native Rust adapter, opens the resulting archive in the shared
HUD, and queries research at the initial and final positions. It checks the
recorded final digest, refreshed query stamps, retained Flame world, closed
previous details and absence of gameplay/save requests. The macOS run passed;
this case is included in `make flutter-client-device-test`.
