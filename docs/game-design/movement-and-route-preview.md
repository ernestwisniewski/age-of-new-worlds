# Movement and route preview

[Pathfinding](../../engine/crates/aonw_engine/src/movement/) uses the destination
tile, movement domain, terrain and applicable roads. Use the same Rust costs
for a preview, a direct move, a queued path and a merchant journey.

A unit with positive movement left can spend its remainder on a more
expensive legal step. It stops at zero. For example, a unit with one point
left can cross a legal two-point tile this turn. Its next step belongs to
the following turn.

## Drawing a route

The [query](../multiplayer-protocol.md#movement-and-attack-queries) returns
a coordinate list, `stepTurns` and `roadStepIndices`. Keep them together.
Changing timing or roads invalidates cached geometry even when the path
itself stays the same.

| Turn value | Meaning |
| --- | --- |
| 0 | Already travelled part of a stored itinerary |
| 1 | Current position and steps reachable this turn |
| 2 or later | Future steps, including the first step when movement is exhausted |

Check one turn per coordinate and mark each turn boundary. Draw roads only
at the supplied destination indices. Rust filters hidden, broken and
ineligible connections under the [road rules](../adr/0006-transport-infrastructure.md).
A queued order may still exist when its geometry is unavailable.
Use `hasQueuedPath` to decide whether to start a new move.

The destination label shows the engine's turn estimate. Tapping the label
leaves the preview open. Confirm with the button below the route cost or
select the destination tile again. Canceling a preview keeps the unit
selected and sends no order. A separate labeled control cancels a queued
march.

Use the same visible deposits for the selected tile and the resource icons.
Do not disclose terrain or deposits at an unexplored destination. Keep
coordinates in the data model and out of player-facing text and speech.

[Merchant travel](../multiplayer-protocol.md#merchant-logistics-query) can
start outside a city. A cyclic route needs an owned origin city. Both use
the engine's calendar estimate, including a partially spent first turn.

## Animation

Animate only the [movement evidence](../../clients/aonw_flutter/lib/features/map/infrastructure/map_movement_evidence_index.dart)
disclosed to this player. Keep execution order. Hidden segments can suppress
an entire route. Empty evidence gives no animation. A recovery snapshot
updates positions without replaying the journey. Reduced motion changes
the animation while preserving the resulting positions.
