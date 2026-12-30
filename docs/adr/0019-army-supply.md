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

## Consequences

The [protocol](../multiplayer-protocol.md) exposes the delivery point
and recovery rate only to the owner. Visible health remains public.
Supply changes the result of a turn, so behavior 12 requires matching
hosts, saves and replays. The checkpoint needs no new field. The
[parity test](../../engine/crates/aonw_server_runtime/tests/player_command_parity/army_supply.rs)
checks an intact road and a broken road across both hosts, private
queries, settlement, save restoration and replay.
