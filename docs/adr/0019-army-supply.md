# ADR 0019 · Army supply and fortified recovery

| Status | Date | Implementation |
| --- | --- | --- |
| Accepted | 2026-12-30 | Implemented |

A player deciding where to fortify needs to know whether a visible
enemy can interrupt recovery. Using the full world state for delivery
could reveal an unseen enemy through a change in the healing rate.

## Decision

The [engine](../../engine/crates/aonw_engine/src/army_supply.rs) uses
the same owner knowledge for the unit query and movement reset. Prefer
direct delivery, then a road connected to a friendly city. Break ties
by distance and hex coordinate. A city needs one open adjacent road
owned by the player before it can dispatch supplies. This keeps the
opening recovery rate at one hit point until the first investment in
roads. A single city can supply a branch before the player earns an
intercity bonus.

Report a cut only if removing visible wartime blockades would restore
delivery. Compute that alternative network lazily and reuse each
owner's road components within the reset. A subsequent command or turn
uses a fresh calculation. This keeps local play and simultaneous
settlement independent of the order in which the UI inspects units.

### Selected-unit map

Build [coverage and delivery paths](../../engine/crates/aonw_engine/src/army_supply/overlay.rs)
only for the selected unit. Expand the dispatching cities and active
roads once, giving cities priority where the two areas overlap. Retain
only discovered, passable land. Coverage answers whether a unit standing
there could receive supplies. Movement rules still decide whether the
unit can reach the tile.

For a road delivery, search back from the delivery point to the nearest
connected city in canonical neighbor order. Show the resulting path
from city to unit. For a cut, show the route that clearing visible
blockades would restore. Keep blockade markers separate from the path
because a city's only dispatch road can be blocked even when its direct
delivery corridor is clear. A threatened road still works.

Reuse a resolver across all owned units in a snapshot. Distinguish units
with supply, units needing supply and units outside the system. The
client can warn about wounded units before ending a turn without
requesting a map for every unit. The turn reset and internal planner
queries skip the overlay.

### Disruption overlay

Compute [network impact](../../engine/crates/aonw_engine/src/army_supply/disruptions.rs)
only for the selected unit query, after finding a safe return. Compare
the cached active and restored road components to identify disconnected
segments. The same resolver identifies owned units with status `cut`.
Check their local two-step corridors without searching the entire road
graph for each unit. Only the selected unit needs a delivery path.

Show which visible blockades must clear for this particular path,
including one canonical dispatch gate when the city has no other open
road. This is one way to restore delivery. Alternate roads may already
supply other units. The map shows current network conditions independently
of any recorded reason for a previous interruption.

### Bypassing a road blockade

Use the [worker planner](../../engine/crates/aonw_engine/src/worker/road_planning/bypass.rs)
for both ordinary construction and supply bypasses. A blockade may cut
an army off from its only city, so an order needs a way to finish away
from any city center. Identify the bypass by its anchor city and final
construction coordinate. Rust resolves the path from the worker and
revision and reserves the missing segments under the usual road rules.

Restrict candidate steps to current sight. Compare the worker's road
component with the same component without visible blockades. Reuse
the supply resolver on a temporary graph containing the proposed
segments. Rank by the number of cut units resupplied, then construction
time and new segments. Reconnecting a road can still be useful when no
unit needs supplies.

The report requests existing private worker options on demand. Check
up to eight nearby workers at a time. Skip foreign roads and known
unsafe starting positions. Let the player extend the search without
repeating earlier queries. Stop when the report closes or the selection
changes. Query the chosen worker again before opening a preview and
require explicit confirmation.
This leaves the map, order history and game revision untouched during
the search. Both runtimes execute the approved corridor under the same
[turn and persistence checks](../../engine/crates/aonw_server_runtime/tests/player_command_parity/supply_bypass.rs).

At the start of a playable turn, request a private review for each
visible bypass worker. Reuse the planner's threat checks and supply
forecast for both the remaining path and possible replacements. Only
offer routes that can continue from the current site. A replacement
must match the latest revision and a fresh engine offer. Preserve work
on the current segment and grant no additional movement. See the
[review parity tests](../../engine/crates/aonw_server_runtime/tests/player_command_parity/bypass_review.rs).

### Reporting an interrupted bypass

Opt in to `reportStop` on new and replacement bypass orders. Keep the
flag on the remaining job. An unmarked order retains its original
safety checks and digest, so existing replays still advance the same way.

The worker phase and movement phase check the route against the owner's
sight. Check sight before checking occupation. A hidden opponent cannot
change a missing-visibility report into a blockade report. Release the
worker and store the observed cause and original endpoint when the
corridor fails. Completing the road and manually canceling work leave
no notice. A forced retreat preserves its notice through the worker's
first movement reset.

The owner's map can explain a stop from the first snapshot after a load
or reconnect. Reuse the normal planner to find a fresh bypass, favoring
the old endpoint when offered. Check the revision and the full proposal
again before showing the map preview. Require an explicit command to
restart. The Empire panel groups affected units by ID using the same
owner-visible facts. For unmarked jobs, Flutter can still infer a generic
stop from consecutive snapshots of one seat and an incomplete path.

[Local and server tests](../../engine/crates/aonw_server_runtime/tests/player_command_parity/bypass_stop.rs)
exercise the order, recipient view, saved state and replay.

### Returning to supply

For an unsupplied unit, [collect destinations](../../engine/crates/aonw_engine/src/army_supply/recovery.rs)
from current city and road coverage. The unit must be active or fortified,
able to move, visible to its owner and free of queued movement. An
unresolved action or founding draft also blocks the offer.

Use [one movement search](../../engine/crates/aonw_engine/src/movement/route_search/safe_destination.rs)
across those destinations. Rank by arrival turn, total movement cost,
step count, column and row. Track safety along each path. After the
origin, require every hex to be visible and vacant. Exclude foreign
cities, blockades, threatened roads and visible hostile attack ranges.
The origin itself may be under attack.

An ordinary move specifies only a target. Removing dangerous shortcuts
from the search could produce a detour that the command would never
take. Check the first settled path to each destination and skip that
destination if its path is unsafe. Return the first safe proposal.
Previewing it leaves the turn and existing orders unchanged.

### Monitoring a confirmed return

Only an explicit `returnToSupply` records the return intent. The client
sends the same target fields as a normal move. The engine verifies the
suggested path at the command revision and marks any remaining queued
steps. This avoids inferring the player's intent from the destination.

At [each movement reset](../../engine/crates/aonw_engine/src/movement/turn/supply_orders.rs),
check the owner's current visibility, supply, threats and units,
including moves already applied in the same reset. Check both the saved
steps and the new plan. Stop before moving if either is unsafe, the unit
already has supply or the target has lost it. Preserve all movement
points. Do not select another destination without consent.

### Explaining a stop after reconnect

The SDK opts into a durable reason with `reportStop: true`. The engine
records one reason on the unit when it interrupts a return. Regaining
supply ends the order quietly. If a remaining step is hidden, loss of
sight takes precedence so the message cannot reveal a hidden obstacle.
Next check delivery to the destination. Then inspect the saved steps
and the current plan in order. Record the first visible hazard, or
report an unavailable route if no exact path remains.

The owner's snapshot and patches expose the reason only while the unit
still lacks supply. A new order or the owner's next movement reset
clears it. A sequential handoff also retires the outgoing player's stop
so the next round cannot repeat it before that seat's reset.

Flutter deduplicates dialogs per session, player, turn and unit. A first
snapshot after loading or reconnecting works without an earlier map.
Unit details retain the explanation after dismissal. Selecting a warning
requests a current proposal that the player must confirm.

## Consequences

The [protocol](../multiplayer-protocol.md) exposes the delivery point
and recovery rate only to the owner. Visible health remains public.
Client API 64 and server host API 28 expose the stop only to the owner.
Schema 3 and behavior 12 remain unchanged. A missing `reportStop` flag
preserves the API 63 order, its original digest and its safety checks.
Only a confirmed move enters the command history. Projection 2 replay
receipts omit `needsArmySupply` and `supplyReturnStop`. The digest covers
the canonical reason, and live views and replay frames derive the owner's
message from that state. The
[parity test](../../engine/crates/aonw_server_runtime/tests/player_command_parity/army_supply.rs)
checks the map, return proposal and supply flags across
both hosts, private queries, settlement, save restoration and replay.
The [overlay tests](../../engine/crates/aonw_engine/src/road_network/tests/army_supply/overlay.rs)
compare coverage with individual delivery checks and exercise fog,
blockades and alternate routes. The
[return tests](../../engine/crates/aonw_engine/src/road_network/tests/army_supply/recovery.rs)
compare the suggestion with the ordinary route and executed move.
