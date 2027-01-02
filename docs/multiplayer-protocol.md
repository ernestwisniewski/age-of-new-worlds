# Multiplayer protocol

![Signal fires connect watchtowers on opposite shores of a fjord.](images/beacons.jpg)

[GameEndpoint](../server/lib/src/game/game_endpoint.dart) requires an authenticated
Serverpod session. [Flutter](../clients/aonw_flutter/lib/features/multiplayer/infrastructure/)
sends intent through the generated client. Serverpod checks membership and
owns the PostgreSQL transaction. The [Rust runtime](../engine/crates/aonw_server_runtime/)
validates rules and builds each player's private view.

For setup see [local multiplayer](README.md#local-multiplayer).
For playback see [match history and replay](match-history.md).

## Joining a match

| Mode | Admission |
| --- | --- |
| Private | Default for new matches. Members see an invitation code. An active member can reconnect without it. |
| Public | [Discovery](../server/lib/src/game/service/game_match_service_discovery.dart) shows open human seats for connected hosts. It excludes private matches and the caller's memberships. A listing reserves no seat. |
| Quickplay | [Matching](../server/lib/src/game/service/game_match_service_quickplay.dart) groups compatible human rosters, rules, scenarios, fog, content hashes and engine behavior. A retry can resume an existing match. |

The server checks claims under a match lock. Public pages scan up to 32
listings. Follow the cursor even if every entry was filtered out. Quickplay
serializes claims per queue with a PostgreSQL advisory lock and checks up to
64 candidates. A country preference can yield a different seat. Display the
country and color returned by the server.

[Presence](../server/lib/src/game/service/game_match_service_presence.dart)
is separate from membership and readiness. Each `watchLobby` subscription
renews its own 15-second lease every two seconds. Closing one window must
leave another connected. Reclaiming a seat invalidates its previous leases.

To start, every human seat must be claimed, connected and ready. Quickplay
marks joining players ready and uses the same start check. After start,
resolve the map and ruleset from the lobby. Verify the match, player and both
content hashes before applying a fresh `resync`.

## Command flow

`applyCommand` sends a player action. `submitTurn` handles turn submission.
Both go through [`_submitTransaction`](../server/lib/src/game/service/game_match_service_commands.dart).
Serverpod locks the running match and identifies the player before looking
up the command in the [ledger](../server/lib/src/game/models/game_command_ledger.spy.yaml).

Flutter is the current online client. If the [future Godot client](../clients/aonw_godot/README.md#two-paths-into-rust)
adds online play, it will need a Serverpod transport that preserves the
same command ID across retries. Godot's existing gameplay adapter connects
only to the local Rust runtime.

```mermaid
sequenceDiagram
  accTitle: Online command and retry across game clients
  accDescr: Flutter uses this protocol today. A future Godot transport could use the same Serverpod endpoint. Retries read committed results from PostgreSQL.
  participant C as Game client
  participant S as Serverpod
  participant D as PostgreSQL
  participant R as Rust
  Note over C: Flutter today<br/>Godot (future option)
  C->>S: Command and ID
  S->>D: Lock match and check ledger
  alt First submission
    S->>R: State, player and command
    R-->>S: Outcome and player views
    S->>D: Commit changes and receipt
  else Retry after commit
    D-->>S: Stored receipt
  end
  S-->>C: Caller's result
```

**Use a fresh `clientCommandId` for each new action.** The lookup key is
the match, player and command ID. The server returns a stored result
without comparing the new payload to the original. On a retryable error,
[Flutter](../clients/aonw_flutter/lib/features/multiplayer/infrastructure/serverpod_game_transport.dart)
reconnects and resends the same request with the same ID. If the first
transaction committed and the match is still running, the retry skips Rust.
If the command ended the match, [the match status check](../server/lib/src/game/service/game_match_service_support.dart)
returns `match_finished` before the ledger lookup.

Serverpod checks the recipients and writes state, snapshots, activity,
events, offsets, replay entries and the receipt in one transaction.
Only the caller's view goes back to the client. A failed transaction
publishes no partial update.

The server owns [timeout deadlines](../server/lib/src/game/service/game_match_service_timeout.dart).
Under the match lock, `prepare_turn_timeout` asks Rust which participants
remain in scope. It returns a command without advancing the game. Persist
the exact command and timestamp used at settlement. Sequential, finished
and fully submitted turns have no timeout work.

## Recovery and compatibility

`resync` returns the caller's snapshot and visible events after its applied
offset. Keep event offsets separate from state revisions. Never reconstruct
a private view from another player's history.

| Boundary | Contract |
| --- | --- |
| Client and Rust | [`CLIENT_API_VERSION`](../engine/crates/aonw_contracts/src/client/mod.rs) 73 |
| Serverpod and native host | [`SERVER_HOST_API_VERSION`](../engine/crates/aonw_contracts/src/server.rs) 37 |
| Stored state and replay | [Schema 3 and behavior 12](engine-persistence.md#behavior-12) |

Both native adapters require an exact version match. Serverpod forwards
query JSON without negotiating the client API. Coordinate client, SDK,
server and native library releases even for a read-only query change.

Every request that restores a live match carries its stored
`behaviorFingerprint`. A missing key fails decoding. A null, empty or
incompatible value fails before Rust executes rules. Never fill in the
current fingerprint for a missing value. Lobby activation also checks the
checkpoint. Stored snapshots and command receipts can be returned without
executing new rules.

Behavior 12 uses [army supply](game-design/road-network.md#army-supply)
for fortified recovery. There is no automatic migration from behavior 11.
Finish or archive older matches on their original server build before upgrading.

Client API 64 and server host API 28 add durable stop reporting to the
[`returnToSupply` command](#return-to-supply) introduced in API 63.
Schema 3 and behavior 12 remain compatible with earlier saves and replays.
Upgrade both hosts before sending the new field.

Unit production options and unit details report `oilUpkeep` when the unit
will consume oil after deployment. The value is a positive integer per turn.
Omission means zero. Resource options still cover the initial reservation.

## Player snapshots and patches

For a land combat unit the owner receives exactly one supply flag in
`ownedDetails`. Rust sends `hasArmySupply` when supplied and
`needsArmySupply` otherwise. Each flag permits only `true`. Omit both
for ineligible units. A unit upsert replaces the record, so omission
clears a previous flag. A patch without an upsert leaves the prior unit
unchanged. Flutter uses `needsArmySupply` and current health to review
wounded units before ending a turn, even if they cannot move.

Flutter compares matching owned unit IDs across successive revisions
to group supply losses and restorations. Flutter skips new and removed
units and resets the comparison when the recipient changes. Notices
have no event offset and add nothing to the command ledger.

Player queries expose [tank fuel](game-design/strategic-resource-economy.md#tank-fuel)
in the recipient's oil balance. When deployed units need oil, `unitUpkeep`
contains the full `perTurn` demand, the projected `shortfall` at the next
settlement and `turnsCovered`. The latter is null when current supply
covers demand indefinitely. Omit the object when demand is zero.

When this turn's allowance is reduced, `unitUpkeep.movementPenaltyUnits`
is 2 (one movement point). Omission means full movement. The previous
settlement determines this field. Do not infer the current effect from
the next projected shortfall. Both count towards a single resource alert.

`netPerTurn` already deducts demand and assumes agreed shipments arrive.
A fuel gap and a production `shortage` can coexist. Each resource contributes
at most one balance warning. The forecast reveals no foreign stockpiles.

Snapshots and fog patches can contain `fog.discoveredResources`. Each item
contains `col`, `row` and `resource` in column-major order. These are additional
deposits from the match's initial distribution. The engine includes only
deposits revealed by the recipient's research and, when fog is enabled, only
on previously discovered tiles. An absent list within a fog object means no
known deposits. A null fog patch preserves the entire prior fog view.
The base map and its content hash stay unchanged.

In worlds with [founding history](engine-persistence.md#city-founding-history),
each city in a snapshot or patch carries an `origin` record. Its `foundingOwnerPlayerId` is
nullable. The zero-based `knownOrder` counts only cities disclosed to that
recipient. Discovering or losing a city can therefore update the positions of
other known cities in the same patch. Entity lists remain sorted by ID.
An older world omits `origin` on every city. The client rejects mixed,
duplicate, out-of-range or unknown origin records after merging the patch.
Only Flutter chooses which city names receive a star.

[Road connections](game-design/road-network.md) add two optional fields
to snapshots and patches. Rust omits each field when it does not apply.

- A [road](../engine/crates/aonw_contracts/src/client/response/worker.rs)
  carries `network` only for an operational segment built by the recipient.
  Its value is `connected`, `isolated` or `blockaded`. A blockade requires a
  visible enemy land combat unit at war with the recipient. The segment's
  `condition` stays operational.
- A connected [city](../engine/crates/aonw_contracts/src/client/response/city.rs)
  carries `ownedDetails.roadConnection` only for its owner. The object gives
  `gold` per turn and `supply` before the map limit. Both values are 1.

An upsert replaces the previous record, so a missing field also clears a
previous benefit or road marker. The [city economy query](../engine/crates/aonw_contracts/src/client/response/city_economy.rs)
always ends its `sources` list with `roadConnection` after `wealthProject`.
Its `count` and `value.gold` are both 1 for a connected city and 0 otherwise.

`completedTechnologies` entries contain `technologyId` and `catalogColumn`.
Each improvement tells the player whether they own it through
`ownedByRecipient`. The economy forecast supplies
balances and rates. The victory payload includes `missingControlHexes` and
`targetProgressPercent` for each disclosed domination entry. The percentage is
relative to the configured objective and capped at 100. Live payloads omit
`victory.status`, `victory.guidance` and `economy.forecast.treasuryWarning`.

The [stored response adapter](../server/lib/src/game/service/stored_recipient_projection.dart)
handles previous snapshots at resync and reads old duplicate command responses
without executing a command. [ADR 0017](adr/0017-recipient-facts-and-replay-receipts.md)
covers compatibility limits, including client rollback.

## Read-only previews and planning

See [the query and UI decision](adr/0016-recipient-queries-and-ui-policy.md)
for what each side computes.

The optional `draft` in `cityFoundingOptions` contains both
`selectedControlledHexes` and a nullable `toggle`. Omit the draft to read
the saved selection. The result includes a required boolean `canConfirm`.
A valid selection may still be ineligible for submission. A preview never
advances the revision or enters the command ledger.

Each pending unit includes `hasBaseAttack` and `seesForeignUnit`.
The turn lifecycle field `canEndTurn` expresses eligibility. The client
decides when to show the action. The research query returns scores and
catalog coordinates for every available option. Wire order carries no HUD
priority.

## Movement and attack queries

Rust validates the recipient and revision. Reachability includes the effective
`availableMovementUnits`, reachable tiles and a required `hasQueuedPath` flag.
A queued order still exists when its geometry cannot be projected. Rust
accounts for leaving fortification and supplies the costs, `stepTurns` and
`roadStepIndices` for [route presentation](game-design/movement-and-route-preview.md).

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
Flutter formats the [technology details](game-design/research.md#inspecting-a-technology)
without recalculating cost or eligibility.

## Unit action options

`unitActionOptions` is a read-only query for an owned unit at a specific
revision. Serverpod authenticates the recipient and returns the native
result directly. The server stores no toolbar choice or query result in the
command ledger.

The result includes `hitPoints` and `maximumHitPoints` for the queried unit.
Both keys are required. If the definition is unavailable, both values are
null. Flutter uses these facts for the selected unit at the matching revision.

The result includes three required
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

### Road actions

Both hosts require `canPillageRoad` and
`canRepairRoad` in every `unitActionOptions` response. At most one can
be true. Both commands take only `unitId` and `expectedRevision`. The
engine reads the current tile, the original builder and the diplomatic
relation from the authoritative position. It checks the same
[action rules](game-design/road-network.md#pillaging-and-repairing-roads)
again when it receives `pillageRoad` or `repairRoad`.

The response includes `roadImpact` exactly when one of the two flags is
true. It contains two nonnegative integer counts, `cities` for connection
bonuses and `units` for army deliveries. Repair counts gains in the
actor's network. Pillage estimates losses after the raider leaves, using
visible roads and visible wartime opponents. Two zeroes for pillage mean
no loss could be inferred. The impact report contains no target IDs,
road owners or private enemy network state. The client discards a stale preview and
never sends these counts back with the order.

The recipient patch updates known roads and units. A builder sees a
change in road condition even in fog. Other recipients need current
sight for that road update. Only the builder receives `ownedDamage: true`
on a pillaged road, in both patches and snapshots. Omit the field for
all other roads. A pillaged road never carries a `network` value. A repair
replaces that road and clears the marker. The patch discloses neither a
hidden attacker nor another player's private network status. See the [parity tests](../engine/crates/aonw_server_runtime/tests/player_command_parity/road_actions.rs).

Movement uses the existing [discovered road rules](../engine/crates/aonw_engine/src/movement/route_roads/tests.rs).
A route across previously explored terrain can still show a change in
travel cost or road discounts beyond current sight.

### Field improvement actions

The optional `improvementImpact` in `unitActionOptions` offers one on-site
action. It can coexist with a road offer. Its `action` is `pillage` or
`repair`. The `improvement` identifies the site and `yields` gives the
nonnegative food, production, gold and defense bonuses on that tile.
Only a repair can report `amountPerTurn: 1` with `resource` set to `oil`
or `aluminium` for the corresponding known deposit. Otherwise
`amountPerTurn` is zero and `resource` is absent.

Send `pillageImprovement` or `repairImprovement` with `unitId` and
`expectedRevision`. Both hosts verify the unit, movement, current field
condition, visibility and ownership. Pillaging also requires war.
The commands use the same movement lock as road actions. Only the chosen
layer changes.

Owners receive damage even outside sight. Other players receive only
currently visible fields. In both `fieldImprovements` and
`upsertedFieldImprovements`, `pillaged: true` marks damage. A healthy
replacement omits the flag and clears any prior damage on that tile.
See [local and online parity tests](../engine/crates/aonw_server_runtime/tests/player_command_parity/field_actions.rs).

### Worker repair orders

A private `workerOptions` query returns up to eight safe [repair routes](game-design/road-network.md#planning-repairs)
per layer. Empty lists are omitted. Each `path` starts at the worker
and ends on an owned damaged site. Its `turns` equals the number of edges.
A one-coordinate path is an immediate repair. The same destination can
appear once in each list. Sending a crew reserves the site for both layers.

| Offer | Forecast | Confirmation with `expectedRevision` and `unitId` | Job type | Owner's stop field |
| --- | --- | --- | --- | --- |
| `repairPlans` | `cities` and `units` restored | `buildRoad` with the coordinate in `repair`. Omit `destination`, `bypass` and `reportStop`. | `roadRepair` | `repairStop` |
| `improvementRepairPlans` | `impact` and `shortage` | `planImprovementRepair` with the coordinate in `target` | `improvementRepair` | `improvementRepairStop` |

The field forecast uses the [on-site impact](#field-improvement-actions)
with `action: repair`. Only known extraction that helps a current shortage
or a projected fuel shortfall can set `shortage` to true. Both hosts
recompute the offer before moving. A client submits neither the path nor
the forecast. The separate on-site commands remain available.

Only the owner receives the active job in `ownedDetails.workerJob`.
A field job identifies the original `improvement` kind. Both job types
have `target` at the worker's position, the untraveled `path` including that position,
`remainingTurns` equal to its length and `totalTurns` equal to the original
forecast. A one-tile suffix means the crew is waiting to repair the site.
`cancelWorkerJob` cancels the order. A safety interruption replaces the
job with the corresponding stop in `ownedDetails`, containing the original `endpoint`
and a visible `reason`. Repair stops have no city anchor and cannot carry
`anchorLost`. See the parity and replay tests for [roads](../engine/crates/aonw_server_runtime/tests/player_command_parity/repair_orders.rs)
and [improvements](../engine/crates/aonw_server_runtime/tests/player_command_parity/improvement_orders.rs).

### Army supply map

The owner's `unitActionOptions` response includes `supply` and `supplyMap`
together for a land combat unit. Both fields share the query stamp.
Omit both keys for an ineligible unit. A client must discard a layer
when the selected unit, recipient or revision changes.

| `supply.status` | `source`, `distance` and `range` | `recoveryPerTurn` while fortified |
| --- | --- | --- |
| `city` | City center, distance 0–2, range 2 | 2 |
| `road` | Delivery tile, distance 0–1, range 1 | 2 |
| `cut`, `noRoad` or `outOfRange` | All three fields explicitly null | 1 |

The [wire example](../engine/fixtures/client_protocol/unit_action_options_response.json)
shows all five required coordinate arrays in `supplyMap`. Use empty
arrays for layers without entries.

| Array | Contents |
| --- | --- |
| `city` | Known passable land with direct city delivery. |
| `road` | Remaining known passable land with road delivery. |
| `path` | Consecutive neighboring hexes from the owner's dispatch city to the selected unit, including both endpoints. |
| `blockades` | Visible enemy positions interrupting supply roads or owned units' delivery corridors. |
| `threatened` | Working supply roads next to a visible enemy land combat unit at war with the owner. |

Each array has unique coordinates. Only `path` uses travel order. The
other arrays use column then row order. The coverage pair and the hazard
pair are each disjoint. Each pair and the path have separate limits of
1,200 coordinates. A hazard can overlap coverage.

For an active delivery, counting `distance` steps back from the end of
`path` gives `source`. A unit on the dispatch city has a one-hex path.
For `cut`, the path assumes visible blockades have cleared. A blockade
on the dispatch road can lie outside that path. For `noRoad` and
`outOfRange`, the path is empty. With incomplete fog, only the owner's
known endpoints and own roads may appear on an undiscovered part of a path.
The map carries no enemy unit IDs.

### Supply disruptions

Client API 65 and server host API 29 add three private arrays to the
same `supplyMap` query. Omitted arrays are empty. Entries are unique.
No new command, checkpoint field or turn rule is involved.

| Array | Scope and order |
| --- | --- |
| `cutUnitIds` | All of the recipient's land combat units with status `cut`, sorted by unit ID. Excludes units merely outside supply range. |
| `disconnectedRoads` | Known operational roads owned by the recipient that reconnect to a city when visible blockades are lifted, including the occupied segments. Sorted by column and row. |
| `pathBlockades` | For a selected `cut` unit, the subset of `blockades` along the displayed delivery in travel order. One required dispatch road adjacent to the source city may precede the path blockers. |

A disconnected road cannot also be `threatened`. The two sets together
contain at most 1,200 coordinates. Unit IDs must refer to the current
owner's unsupplied units. The first two arrays describe the network
even when the selected unit has an open route. Clients must discard
the report on selection, revision or recipient change.

### Return to supply

`supplyMap.recovery` is optional. Omit the key when the unit is supplied,
cannot move, has queued movement or has no safe return. A present value
must be an object with all four fields.

| Field | Meaning |
| --- | --- |
| `path` | 2–1,200 distinct, consecutive visible hexes from the unit to a tile in `city` or `road`. |
| `estimatedTurns` | Arrival turn counting the current turn as 1, at most the number of moves. |
| `totalCostUnits` | Total cost in fixed-point movement units, at least one per move. |
| `recoveryPerTurn` | Potential HP restored per turn when fortified at the destination, currently 2. |

The starting hex lies outside coverage. When `supplyMap.path` describes
an interrupted delivery, its last hex equals the first hex of
`recovery.path`. Every subsequent hex must be vacant and clear of
foreign cities, blockades, threatened roads and visible hostile attack
ranges. These checks use the owner's view at the query stamp.

The [search](adr/0019-army-supply.md#returning-to-supply) proposes one
ordinary route. Recheck the target, path, cost and timing against
`routePlan` before showing the move for confirmation. Discard a stale
proposal. On explicit confirmation send `returnToSupply` with
`expectedRevision`, `unitId`, `target` and `reportStop: true`. Omitting
`reportStop` preserves the API 63 order without a durable notice.
The engine computes its own proposal and verifies the target and path. An ordinary `moveUnit`
to the same hex retains the standard movement rules.

The owner's `ownedDetails.queuedPath` includes `supplyRecovery: true`
only while a monitored trip is queued. Omit the field for normal orders.
A stopped return clears the queued path, preserves the refreshed movement
budget and uses the existing owner-filtered `invalidatedOrderUnitIds`
evidence. The next `unitActionOptions` query can offer a new route. A
preview never issues a replacement order.

An interrupted reporting order sets `ownedDetails.supplyReturnStop` in
the owner's snapshot and unit patches. The wire value is one of
`lostSight`, `occupied`, `blockade`, `threatenedRoad`, `enemyRange`,
`supplyLost` or `routeUnavailable`. It includes no opponent identity
or hidden position. Omit the field for supplied units, active routes and
other recipients. A resync can restore the stop without the original
turn response. The reason refers to the interruption, so request fresh
options before offering a different route.

## Empire and worker queries

Client API 68 and server host API 32 add
[interrupted bypass reports](game-design/road-network.md#resuming-interrupted-construction).

- Set `reportStop: true` on `buildRoad` with both a city and a `bypass`
  endpoint. The same opt-in applies when replacing the route. Omit the
  flag on ordinary road orders and when replaying earlier commands.
- The worker's `ownedDetails.bypassStop` contains `endpoint` and `reason`
  while the notice is current. The endpoint is the last planned site.
  The reason is `lostSight`, `occupied`, `blockade`, `enemyRange`,
  `anchorLost`, `routeUnavailable` or `displaced`. The report does not
  disclose an enemy ID or the position of a hidden obstacle.
- The owner's snapshot and patches can carry the notice. Query fresh
  `workerOptions` at the current revision for a new offer. A report
  never authorizes reuse of an old path or automatic construction.

Client API 67 and server host API 31 add
[active bypass reviews](game-design/road-network.md#reviewing-a-bypass).

- The owner's `workerOptions` query returns `bypassReview` for an
  active bypass, even when the worker has spent its movement. The
  `reason` is `onTrack`, `unsafe`, `unneeded` or `betterRoute`.
  `turns`, `segments` and `restoredUnits` describe the remaining order.
  `roadPlans` contains only eligible replacements for this worker.
- To switch routes, submit `buildRoad` at the reviewed revision with
  the proposed destination and `bypass` endpoint. Rust checks the
  current offers again and carries the current leg's progress into
  the new order. The worker receives no movement. Keep the existing
  order by sending nothing, or use the usual worker cancellation command.
- Only a confirmed command changes state. The turn review and its
  forecasts are private queries and create no replay entries.

Client API 66 and server host API 30 extend road planning with
[construction around blockades](game-design/road-network.md#building-a-bypass).

- The owner's `workerOptions.roadPlans` can include up to three bypasses
  after the city routes. Each has a distinct `bypass` coordinate, the
  last entry in both `path` and `buildHexes`. Here `destination` is an
  owned anchor city. `restoredUnits` counts currently cut units that
  would receive deliveries after the new segments open.
- Submit `buildRoad` with the worker, revision, `destination` and
  `bypass`. The engine recomputes the options and requires a matching
  city and endpoint. Omit both fields for a single segment. A bypass
  without an anchor, a null endpoint or a client-supplied path is invalid.
- The owner sees the endpoint in an active `roadConstruction` job.
  [Saves and replays](engine-persistence.md#behavior-12) keep this
  coordinate. Ordinary intercity orders omit it.

Client API 57 and server host API 21 add [road planning](game-design/road-network.md#planning-a-road).

- For intercity routes, `workerOptions.roadPlans` contains one
  proposal per destination. Each lists `destination`, `path`, `buildHexes`,
  estimated `turns`, extra `gold` per turn and `supply` before the map limit.
  The path starts at the worker and ends next to the destination city.
  The field is absent when there are no proposals.
- Send `buildRoad` with the worker, expected revision and `destination`
  city ID. Rust recomputes the plan and checks eligibility at that
  revision. Omit `destination` for the single-tile command.
- Only the owner receives `destination` and the remaining `path` on an
  active `roadConstruction` job. Completed roads remain if work stops.
  Resuming after an interruption requires a fresh command.

Client API 55 and server host API 19 extend two read-only queries. The
save and replay formats stay the same.

- `empireOverview` includes `movementUnitsPerPoint` so clients can express
  each unit's remaining movement in the same units as the action panel.
- `workerOptions` returns the build time, `yieldDelta` and `recommended`
  flag for each legal improvement on the current tile. Rust ranks these
  choices using the automation priority. Automation may target another
  tile. Its movement cost applies to that target.
- `blockedImprovements` groups improvement names by a shared `reason`.
  A missing resource and an undiscovered deposit give the same feedback.
  Only entries in the top-level `improvements` list can be selected.
- `roadBuildTurns` is present and positive when `canBuildRoad` is true.
  Otherwise it is null. A visible blocked road can carry a
  `roadRejectionCode`. A null reason alone never authorizes construction.

## Merchant logistics query

`unitLogisticsOptions` includes `movementUnitsPerPoint`, separate typed
`merchantRouteAvailability` and `merchantTravelAvailability`, and each city's
`estimatedTurns`. Rust derives candidate timing from the same movement plan used
to create the accepted order. Calendar timing includes the partially spent
current turn. Clients format the returned values without estimating routes.

Read-only queries can retain owned destination facts after a match finishes or
an actor submits their turn, while the availability reports the authoritative
lifecycle blocker. Cyclic routes require an owned origin city. One-time travel
can start outside a city and replace queued travel. An existing cyclic route
blocks one-time travel. Physical availability checks are
shared by queries and command validation.

Both merchant destination lists contain only native pathing candidates. Each
candidate requires `cityId`, unsigned `totalCostUnits`, and positive
`estimatedTurns`. The query requires a positive `movementUnitsPerPoint` for
displaying fixed-point costs. Unknown availability values, missing fields, and
foreign contract versions fail closed in the client SDK.

`merchantRouteAvailability` and `merchantTravelAvailability` share the following
values.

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
coexist with physically reachable city candidates for read-only inspection.
The presence of candidates alone does not authorize a command. A non-merchant
has neither merchant destination list.

## Changing the protocol

1. Follow [the compatibility policy](adr/0004-versioned-multiplayer-protocol.md).
   Update the Rust types, strict readers and all affected clients together.
2. [Regenerate Serverpod output](../CONTRIBUTING.md#generated-files) for exposed
   endpoint or model changes. Include new SQL and the registry for persisted changes.
3. Test invalid identities, stale revisions, retries, recipient privacy,
   disconnects, timeouts and rollback. Verify that supported stored responses
   remain readable without reapplying a command.
4. Run `make serverpod-ops-check`, `make server-integration-test` and
   `make test-start-online`. Follow the [staging checklist](multiplayer-testflight.md)
   before deploying.
