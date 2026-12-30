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

Reuse a resolver across all owned units in a snapshot. Mark supplied
units in the owner's view so the client can detect changes without
requesting a map for every unit. The turn reset and internal planner
queries skip the overlay.

## Consequences

The [protocol](../multiplayer-protocol.md) exposes the delivery point
and recovery rate only to the owner. Visible health remains public.
Client API 61 and server host API 25 carry the map and include
`ownedDetails.hasArmySupply` only when true. Behavior 12 still governs
recovery. The map, destination preview and supply notices need no new
checkpoint field, replay entry or behavior fingerprint. The
[parity test](../../engine/crates/aonw_server_runtime/tests/player_command_parity/army_supply.rs)
checks the map and supply flag for intact and broken roads across
both hosts, private queries, settlement, save restoration and replay.
The [overlay tests](../../engine/crates/aonw_engine/src/road_network/tests/army_supply/overlay.rs)
compare coverage with individual delivery checks and exercise fog,
blockades and alternate routes.
