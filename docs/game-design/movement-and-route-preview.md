# Movement and route preview

[Pathfinding](../../engine/crates/aonw_engine/src/movement/) uses the destination
tile, movement domain, terrain and applicable roads. Use the same Rust costs
for a preview, a direct move, a queued path and a merchant journey.

A unit with positive movement left can spend its remainder on a more
expensive legal step. It stops at zero. For example, a unit with one point
left can cross a legal two-point tile this turn. Its next step belongs to
the following turn.

## Fuel and tank movement

The [fuel settlement](strategic-resource-economy.md#tank-fuel) sets the
allowance before a queued move can spend it. Leaving fortification also
uses the reduced allowance. A shortage changes neither terrain costs nor
tile eligibility. Multi-turn estimates use the current restriction for
later resets. Actual travel can speed up again when fuel arrives.

## Finding a withdrawal tile

Select an at-risk unit on the map, in **Empire** or in the end-turn warning.
While choosing a move, a green outline with a check marks each visible tile
the unit can reach this turn that meets both conditions below.

- It is more than two tiles from every visible city covered by an unbroken
  withdrawal promise, including promises due in later turns.
- It is outside the reported attack range of visible hostile units.

The other available moves keep their cyan corners. No marker guarantees
safety in fog or after an opponent moves.

Select the **Withdrawal tiles** count above the toolbar, or open unit details
on a small screen. The first preview centers the map on the tile with the
lowest movement cost. Select the count again to cycle through the other
options in order of cost, then column and row. After the last tile, the
preview returns to the first one. A tile you preview directly on the map
also sets the position in this list.

When only one tile qualifies, selecting its counter again brings the
destination back into view without requesting a new route. The counter
never issues an order. Confirm the move separately or cancel the preview
to return to the unit.

## Comparing longer withdrawals

If no tile qualifies this turn, the panel explains why. The unit may have
spent its movement points. For a unit that can move, there may be no
free visible tile in reach, all the options may still be inside a promised
area or within hostile range, or both restrictions may apply across the
available tiles.

Select **Find a longer route** to compare up to eight nearby destinations.
The search starts just beyond this turn's reachable tiles and looks up to
eight rings farther, sampling different terrain. It skips destinations in
known promise areas and visible hostile ranges. The engine checks each
route. The panel only proposes routes that stay in sight and reach the
requested destination. If none qualifies, you can still plan a move on
the map.

The preview shows the city with the smallest time margin, the projected
turn of departure from its area and the deadline. The unit can leave that
area several turns before it arrives at the destination. Only stops between
turns count for other cities it passes along the way.

| Deadline risk | Projected departure |
| --- | --- |
| Low risk | Before the deadline |
| Tight deadline | On the due turn, when the promise may be checked before the unit moves |
| High risk | After the deadline |

The comparison favors the lowest risk and, when all options are late,
the shortest delay. It then prefers fewer stops in visible hostile range,
more time to spare, fewer turns and lower cost. The panel flags the first
exposed stop separately. The suggestion reflects current visibility and
orders. Select it to recenter the map, then confirm or cancel the move.

## Checking orders at the start of a turn

At the start of each playable turn the Flutter client checks the remaining
stops on queued marches and merchant routes. It uses the engine's stored
schedule and current visibility. It skips past steps, the unit's current
position and tiles crossed without stopping.

**Routes at risk** lists a unit when a visible enemy can attack a planned
stop, a stop leaves no time to spare before a withdrawal deadline, or
the destination lies inside a promised area. The destination matters even
when arrival is early because the unit can stay there. Each row shows the
relevant turn and any affected city and deadline.

Select a unit to inspect its route on the map or close the list to keep
playing. Both actions preserve the orders and pause automatic navigation
until the game state advances. The end-turn review still checks urgent
promises when you explicitly finish the turn.

The first check after loading a game includes existing risks. Later checks
report new or worsening risks and skip unchanged warnings. In hot-seat
games the client keeps a separate history for each player and waits until
the next player accepts control before showing the list.

### Comparing a safer order

Select **Find a safer route** on a warning to compare the remaining
travel time, movement points and risks for that unit. The estimates
include the current turn and exclude steps already travelled. The inset
shows the current order in amber and the proposed one in green. An
exclamation mark identifies the stop behind each warning.

For a march the client checks up to eight visible destinations with the
engine. Only fully visible plans that clear all known stop warnings qualify.
A different destination is a new endpoint. The unit will stop there without
continuing to the old one. The list shows how many tiles separate that
endpoint from the original destination.

When several destinations qualify, choose a priority to reorder them and
preview the first result. Each route keeps its number. Select any row to
inspect a different route. Neither action requests new paths or moves a unit.

| Priority | First choice |
| --- | --- |
| Safety (default) | Fewest stops near known danger |
| Speed | Fewest turns to arrival |
| Movement cost | Fewest movement points for the whole remaining trip |

A stop counts once if it is adjacent to a visible enemy attack range or
in or next to a known withdrawal zone. An early stop inside a zone can
still allow enough time to leave. Ties favor fewer such stops, a destination
closer to the original, fewer turns and then lower movement cost.

For a merchant the engine provides cost and timing for candidate cities
without a path. Only a direct trip to a visible owned city qualifies, so
the inset marks the proposed city alone. An existing trade route stays
cyclic and can be reassigned only from an owned city. The comparison
covers the next journey.

**Back** or **Escape** returns to the warnings without issuing a command.
Confirming sends one replacement order for the reviewed game state.
A stale preview cannot change orders. After an accepted change the
client checks any remaining alerts against the updated map.

### Inspecting alternatives on the main map

Choose **Preview on map** in the comparison. The top arrows switch between
the same routes in the chosen priority order. The green line follows the
proposed march. Each numbered marker shows the game turn when the unit
ends its move there. The filled marker is the destination. For a merchant
the map shows the destination and arrival turn without guessing a path.

Red hatching marks visible enemy attack ranges. Amber outlines mark areas
covered by a withdrawal promise. These are current threats. The map cannot
predict enemy movement or reveal hidden units.

Pan or zoom to inspect the terrain. Tap a stop or use the lower arrows to
center it. The center control returns to the route overview. On long routes
the zoom limit may leave some stops off screen. At low zoom a dot can
stand in for a crowded label. Focusing that stop reveals its turn.

**Compare** or **Escape** restores the previous camera view and keeps the
selected route and priority. Only the confirmation button replaces an order.
When it says **Change destination**, the unit will stop at the new endpoint.

### Comparing two routes together

If the unit has more than one alternative, choose **Add route** on the
map. The green solid line and round markers identify the selected order.
The second route starts with the next alternative in the priority list.
It uses a dashed blue line and square markers. The upper arrows now change
only the blue alternative. With exactly two routes there is no need to cycle.

A white segment connects two neighboring tiles used by both routes, even
when they run in opposite directions. A single crossing tile does not count.
Merchant comparisons show only the two known cities and their arrival turns.

The signed time difference is the blue travel time minus the green travel
time. For example, −1 turn means the blue route arrives one turn earlier.
An exclamation mark identifies a stop in or near a known danger area.
This includes early stops inside a withdrawal zone that still leave time
to meet the deadline. The lower arrows visit both routes in arrival order,
green first on a tie. Select a marker to see its route, turn and risk.

Use the swap button to select the blue route for confirmation. The green
check and the number on the confirmation button follow the selection.
Removing the second route keeps the selected one. Returning to the list
preserves the pair until you choose a route or change the priority.

### Playing both routes turn by turn

Choose **Timeline** while comparing two routes. The slider starts at the end
of the current turn, or at the turn of a stop you were inspecting. Drag it,
step in either direction or press Play. Seeking pauses playback. Playback
stops at the later arrival. A deadline after both arrivals is still reachable
with the slider or **Key events**. Both positions then stay at their targets.

The circles above the slider mark events for the green route. The squares
below it mark events for the blue route. Open **Key events** to pause and
choose a turn. Each row lists both routes' events for that turn, including
first contact with danger, the last exit, the withdrawal deadline and arrival.
The list also shows a separate departure when the unit leaves a promised
zone before it clears another danger. Past deadlines remain visible but
cannot be selected. Closing the list leaves the simulation paused.

The map shows the position at the end of the selected turn. A unit that
crosses a danger zone in one turn can enter and leave it in the same row.

The green circle and blue square show the projected positions on the same
turn. They nest when the two routes coincide. A unit without movement stays
at its origin until it can move. A unit that arrives early stays at its
destination while the other route finishes. The two columns identify the
tiles even when the map is zoomed in.

The exit turn is the last departure from a visible enemy range or withdrawal
zone, including re-entry. A promise's buffer is its due turn minus the turn
the unit leaves that zone. Zero leaves no time to spare because the diplomatic
check may precede movement. A negative buffer indicates a projected delay.
The tightest promise determines the city and margin shown. As in the route
ranking, the origin and overnight stops matter for deadlines. Passing through
a zone in a single turn does not create an overnight stop.

The simulation uses the reviewed routes and currently visible threats.
It cannot predict enemy movement. For a merchant it shows only known
positions and never infers an exit or deadline margin from an undisclosed
path. **Back to routes** or **Escape** returns to the same pair. Playback
never moves the unit, submits an order or advances the game turn.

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
