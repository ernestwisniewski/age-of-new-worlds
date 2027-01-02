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

## Behavior 12

The fingerprint identifies the rules that produce the next state.
[Army supply](game-design/road-network.md#army-supply) changes fortified
recovery at movement reset. The engine derives supply from the current
state and owner visibility. Schema 3 still stores only the resulting
health and posture for recovery. Loading a checkpoint never heals a
second time.

A monitored [return to supply](game-design/road-network.md#returning-to-supply)
stores `supplyRecovery: true` on the queued path. The digest distinguishes
it from an ordinary move with identical steps. A replay records the
explicit `returnToSupply` command. Existing orders omit this flag and
retain their original digest and movement behavior. Use a build supporting
client API 63 or later to open games containing these orders.

Client API 64 adds `reportStop: true` to new return commands and their
remaining paths. This distinguishes a return that can leave a private
`supplyReturnStop` reason from an older guarded order. Both the opt-in
and the actual reason have distinct digest tags. Old saves and replays
omit the opt-in and retain their original safety checks and digest.
Loading a save restores the recorded stop without rerunning movement.
Use client API 64 and host API 28 together for this feature.

A [road bypass](game-design/road-network.md#building-a-bypass) stores
`bypass` alongside the city ID in its command and active job. The endpoint
must match the last hex of the remaining path. Its distinct digest tag
preserves the meaning of older city orders. Saves resume construction
from the current segment. Replays resolve the endpoint against the
original revision. The projected supply gain is never persisted.
Client API 66 and host API 30 introduced bypass construction.
[Changing the route](game-design/road-network.md#reviewing-a-bypass) of
an active job uses the same command and job format. Replaying a change
requires the replacement rules in client API 67 and host API 31.
Loading a save recalculates the private forecast from the remaining path.

Client API 68 and host API 32 support [interruption reports](game-design/road-network.md#resuming-interrupted-construction).
A tracked bypass stores `reportStop: true` on the command and remaining
job. When construction stops, `bypassStop` stores the cause and former
endpoint on the worker. Loading the save restores that fact even if
conditions have since changed. Only fresh proposals use the current
map. The digest covers both the opt-in and the notice. Their absence
preserves the original order semantics and historical digests.

Client API 69 and host API 33 add [road actions](game-design/road-network.md#pillaging-and-repairing-roads).
Replays record `pillageRoad` and `repairRoad`. The transport segment
keeps its builder and stores its new condition. The acting unit carries
`roadActionSpent: true` until its next movement reset. This prevents
fortification followed by cancellation from refunding movement after
loading a save. Only a set flag contributes to the digest. Older units
omit the field and keep their original digest.

Client API 70 and host API 34 derive [road previews and damage markers](multiplayer-protocol.md#road-actions)
from the current position. Neither is stored in the save or submitted as
a command. Archived projection-2 receipts keep their original digest by
omitting the new ownership marker. Engine behavior remains at 12.

Client API 71 and host API 35 add [worker repair orders](multiplayer-protocol.md#worker-repair-orders).
A new order records the chosen site on `buildRoad`. The authoritative
state retains the approved path suffix, remaining time and original duration,
or the reason and endpoint of an interrupted repair. A saved worker never
silently switches to an alternative route. Absent repair fields leave
earlier behavior 12 states unchanged.

Client API 72 and host API 36 introduce [field improvement actions](multiplayer-protocol.md#field-improvement-actions).
A damaged site adds `pillaged: true` to the stored improvement. The
state digest uses the high bit of the improvement kind tag for damage.
Undamaged sites keep their previous tags and omit the extra field.
Both new commands use the existing spent-movement flag. Their forecasts
are computed per recipient and never persisted.

Client API 73 and host API 37 extend [worker repair orders](multiplayer-protocol.md#worker-repair-orders)
to pillaged improvements. The recorded command identifies the worker and
destination. A saved `improvementRepair` job also retains the improvement
kind, approved route suffix and turn counters. If the route becomes
unsafe, `improvementRepairStop` preserves the destination and reason.
The host computes benefits and shortages on demand. States without these
orders keep their existing behavior 12 digests.

Local saves, replays and live server matches require the matching engine
behavior. Keep a backup and the original binary for existing games. Finish
or archive active matches on the matching server before upgrading. Changing
the fingerprint by hand can invalidate a recorded result. There is no
automatic migration across this boundary.

The [local runtime](../engine/crates/aonw_local_runtime/tests/persistence_hardening.rs)
rejects behavior 11 and earlier saves and replays without replacing the open
session.
The [server](../engine/crates/aonw_server_runtime/tests/behavior_fingerprint.rs)
rejects incompatible commands and queries without changing the checkpoint.

## Behavior 11

Behavior 11 settles trade and [tank fuel](game-design/strategic-resource-economy.md#tank-fuel)
before movement resets and queued orders. A tank with reduced movement
stores `fuelLimited: true` in the canonical checkpoint. Other units omit
this field. The state digest includes the restriction even when both
tanks being compared have spent all their movement. Resuming a checkpoint
retains that restriction until the next settlement.

## Behavior 10

Behavior 10 introduced oil consumption after movement and trade. Schema 3
already stored the resulting stockpile. Restoring a checkpoint did not
charge deployed tanks again.

## Behavior 9

Behavior 9 added [multi-turn road orders](game-design/road-network.md#planning-a-road).
Schema 3 stores the worker's destination, remaining path and progress on
the current segment. A replay records the destination with the original
command. The engine computes the route again at that revision. Loading
a save instead resumes the approved path, including any travel still
required. Neither operation needs a client preview.

## Behavior 8

Behavior 8 added [road connections and wartime blockades](game-design/road-network.md).
The same orders can now produce different treasury balances and change
which units a city can train. Rust derives connections from the current
world each time it needs them. Saves still use schema 3 and store no
separate road graph. The [client and host APIs](multiplayer-protocol.md#recovery-and-compatibility)
advanced to 56 and 20 respectively.

## Behavior 7

In sequential matches, behavior 7 preserved each player's qualifying
[domination and cultural progress](game-design/scoring-and-outcomes.md)
when another player started a turn. A match could end on a different
turn even with the same orders. Schema 3 and the client and host APIs
were unchanged.

The [archive checks](parity/replay-compatibility.md) compare older recordings,
including a queued retreat that changed results between two behavior 6
builds. Keep the exact recording build for such matches.

## Behavior 6

Behavior 5 introduced [fortified recovery](game-design/combat-preview.md#healing).
Behavior 6 changed [city growth, field selection, conquest, unit supply and
starting experience](game-design/cities-and-production.md). Unit orders also
recognize [active imports](game-design/strategic-resource-economy.md#production-and-trade).

The [Starter test](../engine/crates/aonw_local_runtime/tests/packaged_start.rs)
checks rejection of the original behavior 5 files, then reissues the founding
order in a new session from the captured initial world. Its state digest must
match the archived result. The [server](multiplayer-protocol.md#recovery-and-compatibility)
also checks behavior before restoring a live match.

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
