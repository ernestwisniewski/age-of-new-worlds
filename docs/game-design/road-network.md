# Road networks

Use a worker to build a continuous line of roads between two of your city
centers. Start and finish on tiles next to the centers. A road can share a
tile with a farm or mine. Your cities join the roads around them, but two
adjacent cities alone earn no bonus.

Each city with a link to another city earns **+1 gold per turn** after
modifiers and adds **+1 unit supply capacity** before the map limit.
Each city counts once. Three cities connected in a loop earn three gold
per turn, even when your empire has reached the map's
[supply limit](../../engine/crates/aonw_engine/src/production/supply.rs).

## Army supply

Wounded land combat units recover **2 HP per turn** while fortified
with supplies and **1 HP** without them. Select your unit and open its
details to see its current source, delivery distance and range. The
[healing control](combat-preview.md#healing) shows the current rate.
The engine checks again when your units recover.

| Status | How to secure delivery |
| --- | --- |
| City | Stay within two hexes of your own city center with an open road next to it. At distance two, at least one intermediate hex must be explored, passable by land and open to your supplies. |
| Road | Stand on or next to an operational road you built that connects to one of your cities. Even a branch leading out from a single city works. |
| No road | Build a road next to your city center. A road under the center alone does not count. |
| Cut | Clear a visible wartime blockade or open another route. A free route keeps supplies moving even when the shortest route is blocked. |
| Out of range | Move closer to a city, extend your network or build a detour around a damaged road. A road disconnected from all your cities cannot deliver supplies. |

Direct delivery takes priority. The road distance counts only the last
step from the road to the unit. Visible territory controlled by a known
foreign city blocks transit. A hidden enemy never breaks a supply line.
No bonuses stack. Supplying a unit consumes no stockpile and does not
increase the recruitment limit.

### Reading the supply map

Select a land combat unit and choose **Show supply on map** from the
toolbar or the unit details. Choose **Hide supply on map** to clear the
layer. You can inspect a destination before issuing a movement order.

| Mark | Meaning |
| --- | --- |
| Green area | A city can supply a unit here directly. |
| Blue hatching | A road can deliver here beyond direct city coverage. |
| Solid line | Supplies travel from the marked city to your unit. |
| Dashed line | The route would work if you cleared the blockade. |
| Mint dots ending at + | Suggested return to supply. A movement preview replaces these dots. |
| Outlined × | A visible enemy blocks a road or a delivery corridor somewhere in your network. |
| Filled red × | Clear this blockade to use the selected unit's displayed route. The city's only dispatch road can be blocked even if it lies beside the dashed line. |
| Solid red hex | A road is blocked or has lost its connection to all your cities. A bypass may still supply nearby units. |
| Dashed amber hex and ! | A visible enemy stands next to a working supply road. The road still delivers. |
| Red − beside a unit | At least one of your units here would regain supply if visible blockades were lifted. |

When the layer shows trouble, choose **Supply disruptions** above the map.
If there are only threats, choose **Threatened roads** instead. The counts
cover your whole network, even when the selected unit still receives
supplies. Stacked units share one marker but have separate entries in
the report.

Select a road or blockade to center the map without changing orders.
Select a cut-off unit to inspect its own delivery. The report lists
obstacles on the selected route first. You can try to clear those
obstacles, build a bypass or choose **Preview route to supply** if a safe
return is available. Movement still requires confirmation. The report
updates with your current map. It does not mark the last known position
of an enemy that has disappeared into fog.

Preview a move to see **+** for a supplied destination, **−** for one
outside coverage or **?** for unexplored terrain. The preview uses the
current network. A route that takes several turns may lose coverage
before you arrive. Use the movement preview to check whether the unit
can reach the tile.

A brief **Supply lost** or **Supply restored** notice counts your units
whose access changed. Switching between city and road delivery keeps
the unit supplied.

### Building a bypass

Open **Supply disruptions** and choose **Find a bypass** for a blockaded
road. The report checks up to eight ready workers nearest the blockades.
Choose **Check more workers** to include the next group in the comparison.
A worker needs movement left and must be on or next to a city or road in
the affected network. A worker on the isolated side can also help. To
check a specific worker, select it and open its road plans.

Each row shows the worker's best proposal. More units back in supply
ranks first, then fewer turns and fewer new segments. The forecast
assumes units and blockades stay in place. A route can reconnect part of
the network even when no unit immediately regains supply. Any extra gold
and supply come from restored city connections, before the map limit.

Choose a worker to preview the route on the map. The label names the
supplying city and gives the coordinates of the last construction site.
Use the destination selector to compare up to three bypasses per worker.
Choose **Build bypass** to issue the order. The worker follows the
approved path even if the original blockade lifts. Cancel the job to
stop early and keep completed segments.

The [search](../../engine/crates/aonw_engine/src/worker/road_planning/bypass.rs)
uses fully visible terrain and avoids known threats. It examines up to
32 possible endpoints within the road planner's search budget. If no
safe route appears, scout around the blockade or reposition a worker.

### Reviewing a bypass

At the start of your turn, the game checks each visible worker building a
bypass. A warning appears if part of the route is unsafe or out of sight,
the bypass no longer helps, or another route offers a better result. A
worker on track needs no attention. The check runs even when automatic
unit selection is off.

Compare the remaining turns, unfinished segments and units expected to
regain supply. The estimate assumes current positions and blockades. An
unsafe route may stop before that time. A safer alternative must start
at the current site. The game favors more units resupplied, then fewer
turns, then fewer segments.

- **Keep building** leaves the order in place. The normal safety checks
  still apply before the worker advances.
- **Preview alternative** shows the proposed path on the map. Only
  **Confirm new route** changes the order. The worker keeps progress on
  the current segment and stays in place. To review the offer later,
  select the worker and choose **Change bypass**.
- **Stop construction** asks for confirmation. Completed roads stay on
  the map and the worker loses progress on the unfinished segment.

### Resuming interrupted construction

The start-of-turn review explains why a worker stopped and shows the
last planned construction site. A tile may have gone out of sight, a
unit may occupy it, or a blockade or enemy attack range may have made
the route unsafe. The worker may also have retreated, lost the supplying
city or reached a step it could no longer build.

**Preview route to original target** opens a new proposal to the same
site. The path can change. If the site is missing from the current
offers, **Preview alternative** opens the best available bypass. Check
the destination, turns, remaining segments and units resupplied before
choosing **Build bypass**. Finished roads remain on the map. A stopped
job loses its unfinished work. A worker without movement must wait.

The warning survives saving and reconnecting for orders issued with
stop reporting. Closing it leaves the reason in the worker's details.
Open **Empire** and select **Supply disruptions** to locate interrupted
workers and units out of supply, including stopped returns. Each unit
appears once. A new order or the end of the owner's turn retires the
notice. Older orders can still generate a general warning when the map
observes two consecutive turns.

### Returning to supply

Select an unsupplied land combat unit. If it can move and has no queued
route, the game searches for a safe return, even at full health. Choose
**Resupply** on the toolbar or **Preview route to supply** in unit
details. Compare the travel time and movement cost with the change in
fortified healing from **1 to 2 HP per turn**. Only confirming the move
sends the unit. Fortify after arrival to benefit from the faster healing.

The search prefers the earliest arrival, then the lowest movement cost
and the fewest steps. A road can make a farther tile quicker to reach.
The entire route must be in sight. After leaving its starting tile, the
unit avoids occupied hexes, foreign cities, visible hostile attack ranges,
blockades and threatened roads. If the usual route to a tile crosses
danger, the game checks other destinations.

Confirming **Resupply** also protects the rest of a multi-turn trip.
Before the next move the unit checks its remaining path, the route it
would take now and the destination's supply. If any tile becomes unsafe
or falls out of sight, or if delivery fails, the unit stops without
spending movement. The return also ends if supplies reach the unit where
it stands. Choosing the same tile with **Move** issues an ordinary order.

At the start of your turn, the route warning explains why the unit
stopped. A road may be blocked or threatened, the destination may have
lost supply, or a step may have become occupied, hidden, within enemy
range or impassable. The reason describes the moment of interruption.
It stays in unit details if you dismiss the warning, reload a save or
reconnect during that turn.

Select the unit in the warning to check the current map for a safe route.
Review the path, cost and travel time before confirming. If no safe route
exists, the unit stays selected. A new order or the next movement reset
clears the notice. Getting supply where the unit stands ends the return
quietly.

Before the turn ends, the game lists wounded units without supply,
including those that have spent their movement. If a unit also risks
missing a withdrawal deadline, both warnings appear together. Select
its row to return to the unit or choose **End turn anyway**.

## Planning a road

Select a ready worker in or next to your city, or on or beside a road
leading to it. Choose **Plan road to city** and select a destination.
The dashed gold line shows the route, diamonds mark new segments and a
ring marks the destination. Check the estimated turns and extra gold
and supply before selecting **Build route**.

The worker advances at most one hex per turn and stops at the last gap.
Each new segment takes the usual construction time for your game pace.
If entering a tile uses up the worker's movement, construction starts
one turn later. Existing roads beyond the last gap add no time.

A blocked step or loss of the destination can interrupt the order.
The worker also stops if a visible unit at war with you threatens the
remaining route. Completed segments stay in place. When safe, select
the worker and plan again.

The [planner](../../engine/crates/aonw_engine/src/worker/road_planning/search.rs)
considers the 32 nearest unconnected destinations on explored terrain.
It uses an 8,192-tile search budget and limits routes to 1,200 coordinates.

## Checking your roads

Open **Empire** > **Economy** and expand **Road network**. Compare each
city's contribution with the total before the supply cap. Select a city
name, a visible blockade or a damaged road to find it on the map.

- **Gold lines** show roads in a network linking at least two of your
  cities. Only operational roads you built count. A segment in visible
  territory controlled by a known foreign city cannot carry the link.
- **Red bars** mark a road occupied by a visible land combat unit belonging
  to a player at war with you. The blockade ends when the unit leaves,
  falls out of sight or peace returns. A second route can keep your cities
  connected throughout a blockade.
- **An amber break** near the bottom of a hex marks a pillaged road.
  The damage remains after the attacker leaves or the war ends.

You can see your own roads through fog. Other players' roads appear only
in sight and never show their network status. Hidden units cannot cause a
[blockade](../../engine/crates/aonw_engine/src/road_network.rs).

## Pillaging and repairing roads

Move a land combat unit onto an operational road built by a player you
are at war with. Choose **Pillage road** and review the hex and movement
cost before confirming. The damaged segment immediately loses its movement
discount for everyone. It can no longer connect cities or deliver supplies.
An alternative route can keep the enemy's network running.

Your unit may already be blocking traffic. The preview estimates what
the enemy could lose **after your unit moves away**. It compares the
visible routes with and without that segment. It counts cities that
would lose their last link to another city and land combat units that
would lose their last source of supply. Hidden routes, road ownership
and unseen forces can change the outcome. If the preview cannot identify
a loss, the road may still matter.

To restore a road you built, send a worker onto the damaged hex and
confirm **Repair road**. The segment works immediately. A blockade or
another damaged segment elsewhere can still interrupt the connection.
The preview counts your cities that would regain the connection bonus
and units that would regain supply at their current positions. A repair
with both counts at zero still restores the movement discount. You can
repair roads in peacetime.

Both orders require an idle unit with movement left and the tile in
sight. Each spends all remaining movement. Repair costs no improvement
charge. Neither action changes the builder, removes a farm or mine,
or awards loot. To disable production instead, use the separate
[improvement order](strategic-resource-economy.md#pillaging-and-repairing-improvements).

### Finding damaged roads

When it is your turn, the game groups damage to your roads in one
notification. Choose a location to center the map on that hex. Your
own damage is reported even in fog, without revealing who caused it.
After closing the notification, open **Empire** > **Economy** and expand
**Road network** to find any unrepaired segment. Repairing a road
removes it from the list. New damage at that location can trigger another alert.

### Planning repairs

Open **Plan repairs** from a damage alert or **Empire** > **Economy**.
Compare roads and [pillaged improvements](strategic-resource-economy.md#pillaging-and-repairing-improvements)
in the same window. If both are damaged on one hex, you can choose
which to repair first. Sending a worker reserves that hex for the crew.
The planner checks up to eight ready workers at a time,
starting with those nearest the damage. Choose **Check more workers** to
compare another group. You can also select a particular worker and open
its road plans.

| Priority | First choice | Tie breaker |
| --- | --- | --- |
| Army | Most land combat units back in supply | More city bonuses, then relief for shortages |
| Economy | Most cities regaining a connection bonus | Largest combined tile bonus, then more extraction |
| Shortages | Restores a resource in short supply | Largest combined tile bonus, then more extraction |
| Speed | Fewest turns to completion | More units resupplied, then more city bonuses |

Each estimate assumes current positions, blockades and resource needs.
The combined tile bonus sums food, production, gold and defense. Actual
income depends on staffing and city modifiers.
Pick a worker and location to preview the route on the map. Choose
**Send worker** to start the order. The first step happens immediately. The worker
travels one hex per turn and repairs the chosen layer on the turn after arrival.
For example, a worker two steps away starts moving now, arrives next
turn and finishes in two turns. A worker already there can repair
immediately. A repair uses no improvement charge.

The [planner](../../engine/crates/aonw_engine/src/worker/repair/planner.rs)
uses visible land and avoids occupied tiles, known foreign territory
and visible enemy attack ranges. A worker cannot claim a site another
crew has reserved. The search visits up to 8,192 tiles per worker,
comparing up to 32 damaged roads and the damaged improvements it finds.
It offers up to eight routes per layer, each
with at most 1,200 coordinates including the start.

The worker checks the route again as the map changes. If a step goes out
of sight, becomes blocked or comes under threat, the worker stops and
the owner sees the reason. Review the damage and choose a new route when
it is safe. Cancel a job to take control of the worker without refunding
movement already spent.

## Moving on a road

A legal land step between two known operational road tiles or between a
road and a city center costs **half a movement point** in either direction.
Even an isolated road can save movement. A blockade interrupts city
traffic while leaving the [movement cost](../../engine/crates/aonw_engine/src/movement/cost.rs)
unchanged. Terrain and units can still block entry. Ships and aircraft
receive no road discount.

On explored terrain, previews use the current movement discount even
when the road is outside your sight. A changing route cost can therefore
hint at damage or repairs before you see a foreign road again.
