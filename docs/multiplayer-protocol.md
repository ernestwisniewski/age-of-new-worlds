# Multiplayer protocol

The generated Serverpod client exposes authenticated game operations over HTTP.
PostgreSQL owns match membership, canonical Rust state, recipient snapshots,
events, command outcomes, and monotonic offsets. Rust is the only gameplay
authority; Dart validates the authenticated request, executes the database
transaction, and persists the Rust result.

The recipient client contract is version 54. The native server host contract
is version 18. Both native boundaries reject older and newer wire versions.
Serverpod transports a player query and its outcome as JSON without
negotiating the client API version. Deploy the Flutter client with its matching
SDK and native library, and the server with its matching native host.
Coordinate both updates before allowing clients to use the new query shape.

Client API 53 and host API 17 extended the read-only `researchOptions` and
[`unitActionOptions`](#unit-action-options) results. Their new keys are
required. They carry no presentation instructions. These transient fields
leave snapshots, persisted command outcomes and replay receipts unchanged.

Snapshots and fog patches can contain `fog.discoveredResources`. Each item
contains `col`, `row` and `resource` in column-major order. These are additional
deposits from the match's initial distribution. The engine includes only
deposits revealed by the recipient's research and, when fog is enabled, only
on previously discovered tiles. An absent list within a fog object means no
known deposits. A null fog patch preserves the entire prior fog view.
The base map and its content hash stay unchanged.

On game start or reconnect, the Flutter client resolves the map and ruleset
from the lobby. It checks the recipient, match and both content hashes before
applying a snapshot or command response, including responses to retried commands.

Every native host request that restores persisted canonical state carries the
match's stored `behaviorFingerprint`. The key is required and its value is
nullable to represent historical rows honestly. Rust rejects null, empty or
incompatible values with `behavior_fingerprint_mismatch` before restoring state
or executing rules. A missing key or a value of another type fails strict
request decoding. Dart forwards the locked match value without substituting the
current engine identity.

This boundary covers player commands, the dedicated turn submission, system
commands, timeout preparation, player queries and projection. Replay retains
its separate strict behavior check and passes that validated identity into
internal command requests. Immutable content preparation and new-match creation
need no input fingerprint; creation returns the engine-authored identity.

Lobby activation also validates its persisted checkpoint through native
projection. Quickplay includes the engine-authored fingerprint in its queue
identity so new games do not claim a lobby from another engine behavior.
Stored resync snapshots and already persisted idempotency outcomes
remain readable because returning them executes no new engine behavior.

The persisted-state regression matrix exercises all six boundaries through
the real Rust and packaged Dart FFI adapters. Server integration tests use an
isolated PostgreSQL database and compare persisted rows after rejected commands,
queries, timeout processing, lobby activation and quickplay retries. They also
verify legacy queue isolation and preserved stored resync/idempotency responses.

## Player snapshots and patches

Client API 52 and host API 16 introduced city origins. In worlds with
[founding history](engine-persistence.md#city-founding-history) each city in a
snapshot or patch carries an `origin` record. Its `foundingOwnerPlayerId` is
nullable. The zero-based `knownOrder` counts only cities disclosed to that
recipient. Discovering or losing a city can therefore update the positions of
other known cities in the same patch. Entity lists remain sorted by ID.
An older world omits `origin` on every city. The client rejects mixed,
duplicate, out-of-range or unknown origin records after merging the patch.
Only Flutter chooses which city names receive a star.

Client API 51 replaces the old research profile with `completedTechnologies`
entries containing `technologyId` and `catalogColumn`. An improvement carries
`ownedByRecipient` in place of its sprite column. The economy forecast supplies
balances and rates. The victory payload includes `missingControlHexes` and
`targetProgressPercent` for each disclosed domination entry. The percentage is
relative to the configured objective and capped at 100. New payloads omit
`victory.status`, `victory.guidance` and `economy.forecast.treasuryWarning`.

The [stored response adapter](../server/lib/src/game/service/stored_recipient_projection.dart)
handles previous snapshots at resync and reads old duplicate command responses
without executing a command. [ADR 0017](adr/0017-recipient-facts-and-replay-receipts.md)
covers migration limits, including client rollback.

## Read-only previews and planning

Client API 50 and native host API 14 introduce [recipient query changes](adr/0016-recipient-queries-and-ui-policy.md).
The optional `draft` in `cityFoundingOptions` contains both
`selectedControlledHexes` and a nullable `toggle`. Omit the draft to read
the saved selection. The result includes a required boolean `canConfirm`.
A valid selection may still be ineligible for submission. A preview never
advances the revision or enters the command ledger.

Each pending unit now includes `hasBaseAttack` and `seesForeignUnit`.
The turn lifecycle field `canEndTurn` expresses eligibility. The client
decides when to show the action. The research query returns scores and
catalog coordinates for every available option. Wire order carries no HUD
priority.

## Movement and attack queries

Client API 54 and native host API 18 remove `canStartTargeting` and
`canRetainTargeting` from reachability and `canStartTargeting` from attack
options. Both query shapes are read-only. Behavior 5, save schema 3, replay
receipts and stored command outcomes are unchanged.

Rust validates the recipient and revision. Reachability includes the effective
`availableMovementUnits`, reachable tiles and a required `hasQueuedPath` flag.
A queued order still exists when its geometry cannot be projected. Rust
accounts for leaving fortification and supplies the costs, `stepTurns` and
`roadStepIndices` for [route presentation](parity/route-presentation.md).

Flutter starts movement targeting for a controlled unit with movement left,
no queued path and neither automatic exploration nor automatic work active.
An existing cursor can stay active with zero movement. Flutter enables attack
targeting when `supportsAttack` is true and `rejectionCode` is null, even if
the current list of legal targets is empty. Rust validates the actual command
against the current state. Serverpod authenticates the player, forwards
queries to the native host and persists command outcomes. Selection, previews
and animation timing remain local to the client.

## Research options

Each `researchOptions` entry includes the technology's `era`, ordered
`effects` and `boosts`. Each effect identifies its kind and numeric
parameters. Each boost describes an improvement count or control of one of
the listed resources and its potential `discountBasisPoints`. Empty arrays
mean the definition contains no effects or boosts. The separate
`boostDiscountBasisPoints` reports the actual discount used by Rust.
Flutter formats the [technology details](parity/research-recommendations.md#inspecting-a-technology)
without recalculating cost or eligibility.

## Unit action options

`unitActionOptions` is a read-only query for an owned unit at a specific
revision. Serverpod authenticates the recipient and returns the native
result directly. The server stores no toolbar choice or query result in the
command ledger.

The result includes `hitPoints` and `maximumHitPoints` for the queried unit.
Both keys are required. If the definition is unavailable, both values are
null. Flutter uses these facts for the selected unit at the matching revision.

Client API 49 removes `activeOrder`. The result includes three required
nullable fields. A null value means that the corresponding cancellation
passes command validation at the queried revision.

| Command | Result field |
| --- | --- |
| `cancelUnitAction` | `cancelRejectionCode` |
| `cancelWorkerJob` | `workerJobCancelRejectionCode` |
| `cancelWorkerAssignment` | `workerAssignmentCancelRejectionCode` |

The worker fields report `worker_job_not_active` or
`worker_assignment_not_active` for an absent activity when the player can
act. A lifecycle blocker such as `turn_player_not_active` takes precedence.
`canCancel` describes general cancellation only. A blocked worker command
must never trigger a broader cancellation.

Flutter combines `canHeal`, `isTurnSkipped`, `queuedMove` and the cancellation
results with the matching recipient view. That view already carries the
unit's activities, `pendingAction` and `cityFoundingDraft`. The client chooses
which order to emphasize under [ADR 0015](adr/0015-unit-order-priority.md).

## Merchant logistics query

`unitLogisticsOptions` includes `movementUnitsPerPoint`, separate typed
`merchantRouteAvailability` and `merchantTravelAvailability`, and each city's
`estimatedTurns`. Rust derives candidate timing from the same movement plan used
to create the accepted order. Calendar timing includes the partially spent
current turn. Clients format the returned values without estimating routes.

Read-only queries can retain owned destination facts after a match finishes or
an actor submits their turn, while the availability reports the authoritative
lifecycle blocker. Cyclic routes require an owned origin city; one-time travel
does not. Existing queued travel can be replaced by a native travel command;
travel is blocked by an existing cyclic route. Physical availability checks are
shared by queries and command validation.

Both merchant destination lists contain only native pathing candidates. Each
candidate requires `cityId`, unsigned `totalCostUnits`, and positive
`estimatedTurns`. The query requires a positive `movementUnitsPerPoint` for
displaying fixed-point costs. Unknown availability values, missing fields, and
foreign contract versions fail closed in the client SDK.

`merchantRouteAvailability` and `merchantTravelAvailability` use this shared
public enum:

| Wire value | Meaning |
| --- | --- |
| `available` | At least one destination is available for this action. |
| `notMerchant` | The queried controlled unit does not support merchant orders. |
| `matchFinished` | The authoritative match result is terminal. |
| `turnPlayerNotActive` | The actor cannot issue gameplay commands in the current lifecycle. |
| `stateRevisionOverflow` | The authoritative revision cannot advance. |
| `working` | A persisted activity prevents manual movement. |
| `fortified` | The merchant is fortified. |
| `routeConflict` | One-time travel conflicts with a saved cyclic route. |
| `merchantNotInCity` | A cyclic route has no owned origin city at the merchant's position. |
| `noDestination` | There is no other owned destination city for this action. |
| `noPath` | Owned destinations exist, but native pathing finds no legal route. |

`available` requires a nonempty corresponding list. A lifecycle blocker can
coexist with physically reachable city candidates for read-only inspection;
the presence of candidates alone does not authorize a command. A non-merchant
has neither merchant destination list.

`estimatedTurns` uses calendar turns: the partially spent current turn is one,
and a merchant with no movement remaining starts traversing steps in turn two.
This is the same timing used by stored route `stepTurns`, including steps that
exhaust a positive movement remainder. It is not a division of route cost by a
guessed per-turn capacity.

## Code map

| Area | Location |
| --- | --- |
| Flutter network session | `clients/aonw_flutter/lib/game/` |
| Generated auth and game client | `packages/aonw_server_client/` |
| Serverpod game endpoint and transactions | `server/lib/src/game/` |
| Dart-to-Rust host | `packages/aonw_server_native/` |
| Rust request and response contracts | `engine/crates/aonw_contracts/src/server.rs` |
| Authoritative game runtime | `engine/crates/aonw_server_runtime/` |
| Native ABI | `engine/crates/aonw_server_native/` |

## Endpoint contract

`GameEndpoint` requires an authenticated Serverpod session and provides five
operations:

| Operation | Purpose |
| --- | --- |
| `createMatch` | Create canonical Rust state, persist the owner and return the owner's private view. |
| `joinMatch` | Add an authenticated participant and return a private resync payload. |
| `listMatches` | Return only matches visible to the authenticated account. |
| `submitTurn` | Apply an idempotent command in Rust and persist every recipient projection atomically. |
| `resync` | Return the caller's latest private snapshot plus events newer than its applied offset. |

Every state-changing request carries exact content and protocol identity. The
server rejects unknown fields, incompatible identity, invalid canonical state,
unauthorized actors, stale revisions, and reused command ids with different
payloads.

## Command flow

```mermaid
sequenceDiagram
  participant C as Authenticated client
  participant S as Serverpod game service
  participant R as Rust runtime
  participant DB as PostgreSQL

  C->>S: submitTurn(commandId, revision, command)
  S->>DB: Begin transaction and lock match
  S->>S: Authenticate participant and check command ledger
  S->>R: Canonical state + authenticated request
  R-->>S: Outcome + canonical state + recipient projections
  S->>DB: Persist state, outcome, events, offsets, snapshots
  DB-->>S: Commit
  S-->>C: Caller-safe GameCommandOutcome

  alt identical retry
    C->>S: Same id and same payload
    S-->>C: Stored outcome
  else id reused for another payload
    C->>S: Same id and different payload
    S-->>C: Reject
  end
```

The command id is the idempotency identity. Event offsets and state revisions
remain separate monotonic values. A failed transaction publishes no partial
canonical state or recipient projection.

## Recovery and recipient projection

`resync` is the authoritative recovery operation. It returns the latest
snapshot projected for the authenticated participant and the caller-visible
events newer than that snapshot's applied offset. The client replaces its
network state from this payload; it never reconstructs canonical state from
another participant's history.

Rust returns one projection for every participant affected by an accepted
command. Dart verifies the exact recipient set before writing any result.
Private units, routes, commands, and coordinates therefore cannot cross the
network boundary through create, submit, retry, or recovery paths.

## Changing the protocol

An online behavior or wire-shape change must:

1. update the exact Rust contract and its strict validation;
2. update Serverpod YAML models and regenerate output when their exposed shape changes;
3. add Rust runtime and ABI tests for accepted and rejected inputs;
4. add server transaction tests for authorization, idempotency, persistence,
   recipient isolation, and restart recovery;
5. update the single initial schema when the persisted model changes;
6. update affected Flutter network-session fixtures before deployment.

Run:

```sh
make generated-code-check
make serverpod-ops-check
make server-integration-test
```
