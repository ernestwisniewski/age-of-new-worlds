# Turns and orders

## Reading the map

At the start of a turn, the [turn number](../../clients/aonw_flutter/lib/features/turns/presentation/turn_banner.dart)
appears over the map for 2.2 seconds. Orders and map gestures remain available.
Reduced motion keeps the number still. If play advances again, only the latest
turn needs an announcement. Replays use the counter without the announcement.

Select the turn counter to see the turn mode, any remaining turn limit,
the [previous turn's summary and activity timeline](event-notifications-and-popups.md#previous-turn-summary).
Simultaneous games also show how many submissions the engine has received.
Open the activity log from this panel without losing the map selection.

## Finding the next action

Rust reports [pending work](../../engine/crates/aonw_engine/src/pending_turn_actions/)
for the current player. Flutter checks the revision and
[orders the list](../../clients/aonw_flutter/lib/features/turns/infrastructure/pending_turn_actions_view_mapper.dart).

1. Units at risk of missing a withdrawal due by the next turn go first,
   earliest deadline first. The same [withdrawal check](../../clients/aonw_flutter/lib/features/turns/read_model/end_turn_withdrawals.dart)
   drives the end-turn warning. It checks the current position and the next
   planned stop against cities visible to the player. Only units awaiting
   orders can enter this queue.
2. Other units follow. Within each deadline and among the remaining units,
   combat units precede workers and settlers, then other units. Within a
   group, units that see a foreign unit come first. Ties keep engine order.
3. Cities that need production follow the units.
4. Research comes last.

Open the **Action** menu to pick any item. Each unit shows its withdrawal
deadline, visible contact or need for orders. Using **Action** to cycle
through the list changes focus without issuing an order.

With [automatic navigation](../../clients/aonw_flutter/lib/features/turns/application/automatic_turn_flow.dart)
enabled, the map waits until the current unit no longer needs orders, then
focuses the first remaining decision. A garrison can finish before the city
under it. Inspecting a spent unit, choosing another target or starting a
manual order pauses the advance. Closing research leaves the decision
available. At the start of a new turn, an unchanged unit or city selection
yields once to the new priorities. Reconnecting refreshes the queue.
Switching back to the game resumes interrupted checks. An idle map with
no changes keeps its selection without another request.

Automatic turn submission is a separate setting. It checks the entire work
list and respects unfinished decisions. An undoable skip can remain pending.
Rust decides whether the player can submit.

## AI turns

The [planner](../../engine/crates/aonw_ai/src/policy.rs) uses the engine's
work classification to preserve active routes. During one bounded turn
request it chooses at most one movement destination per unit, including
the start of auto-exploration. Even if fog hides an obstruction and no step
occurs, the planner can still order other units or attack. A player can
redirect a merchant manually.

The set of issued destinations lasts for one request. A caller that
receives an incomplete turn must handle that result. Repeating very
small requests starts a fresh plan each time. The
[full matches](../parity/full-matches.md) use the Flutter limit of 256
commands in a single request.

### Choosing capital territory

When the AI has no city, it gives the first pick to the highest-ranked
discovered tile with positive production. If no such tile is available,
it takes the highest-ranked discovered tile. After each pick the engine
updates the connected options. The next pick can therefore reach a
better tile in the second ring. The [founding ranking](../../engine/crates/aonw_engine/src/city/rules/scoring.rs)
counts resource bonuses only after the player can see the resource.

If no available tile has been discovered, the planner uses the engine's
legal coordinate order. Later cities follow coordinate order with
one exception. For the second city, the AI uses the engine's initial
ranking when it has discovered every available tile and knows a rival
city, but none within three hexes of the site. It takes both picks
from that first list if possible. Any additional preview uses the
usual coordinate order.

### Founding another city

With two or more cities, the AI defers a new settler order in a city
under pressure if it owns another city outside that pressure. A visible
foreign military unit within two hexes or with the center in its attack
range triggers the check. The other city can finish its current queue
first. If every city is threatened, normal production priorities apply.
The [settler defense trials](../parity/settler-defense.md) compare
recruitment, early losses and the time to the third city.

When the current tile does not work, [settlers and commanders carrying settlers](../../engine/crates/aonw_ai/src/policy_actions/settlement.rs)
look for an unoccupied site with six discovered, unclaimed neighbors.
The engine supplies the candidates and reachable tiles. The planner
prefers the nearest site it can approach via a visible destination. It
minimizes the remaining distance, then movement cost, then coordinates.
Existing movement orders take precedence.

If no such approach works, the planner considers sites it can reach
this turn. A founder with fewer than two cities needs five known,
unclaimed neighbors. With two or more cities it can accept three,
leaving room for two initial claims and one more tile to grow. Larger
rings still come first. Unexplored neighbors add no growth space.

The first expansion has one exception. If the chosen site is reachable
now and at least three neighbors are themselves known city sites, the
AI checks the outer edge of that cluster. A farther site needs at least
five free neighbors, fewer adjacent city sites and a safe move that
ends on it or one hex away. An equally distant site with fewer
adjacent candidates must offer the same growth space and be reachable
this turn. The planner favors the least crowded alternative, then
growth space, distance and coordinates. It checks founding again
after moving, so the actual city can be on the way to that site.
The [access trials](../parity/expansion-access.md) measure
where that leaves the next settler.

The AI screens both the site and this turn's destination for reported
attack range and for visible military units within two hexes. A patrol
that has spent its movement can recover before the founder acts again.
An intermediate tile on a multi-hex move can still be exposed.

In fog, a settler looking for a second city can know of sites without
finding any safe, unoccupied one with five free neighbors. While the
capital trains a worker, a settler outside danger can regroup if the
nearest visible rival founder is two hexes away. Both must be within
two hexes of a candidate and the rival at least as close. Only safe,
unoccupied sites with at least three known free neighbors count here.

The settler looks for a vacant, visible friendly tile away from foreign
units and their immediate neighbors. Moving there must put more
candidate sites within two hexes than staying put. Only alternatives
more than two hexes from every visible rival founder count. The planner
maximizes this count, then minimizes movement cost and coordinates.
These distances estimate options. The engine still checks movement
and founding. The [scouting trials](../parity/expansion-scouting.md)
show how this step can change what a worker discovers next.

When the planning query returns no city sites, the AI first checks
for rivals and immediate danger.

- Outside the danger area, a visible adjacent rival settler with
  movement left prompts the founder to regroup on a visible friendly
  city or controlled tile. The destination must be clear of all visible
  foreign units and their immediate neighbors.
- Under pressure in fog, an empire with a city looks for open ground.
  If a safe visible exit costs one movement point or less, ordinary
  movement handles the decision. Otherwise the founder prefers an
  unclaimed visible tile with the most known unclaimed neighbors.
  Cost and coordinates break ties. The tile need not be a city site.

Both choices respect the same patrol and attack checks. The
[founder protection trials](../parity/founder-protection.md) compare
the effects on early expansion and planning order. Ordinary fallback
movement also avoids those threats but can lead into unexplored
terrain. When the only known opponents are cities, a founder without
a planned site avoids moving closer to a remembered city if the step
would leave it within two hexes of the unseen center. A visible city
or an unknown city does not trigger this check.

With at least two cities and no known site, a settler on a friendly
city center or controlled tile skips ordinary movement while clear of
patrols and attacks. It can still regroup near a rival settler. The AI
reconsiders the decision after other units move. The [third city
trials](../parity/expansion-balance.md) measure the effect on repeated
trips, settler losses and the timing of expansion.

With exactly two cities under fog, the settler also stays on safe
friendly ground when every known site is occupied or threatened.
It checks again after other units act. If there are no known sites,
the sheltered settler can survey a visible, unoccupied, unclaimed tile.
It needs at least three known unclaimed neighbors. The destination
must pass the same safety checks as regrouping. It must also have
more undiscovered neighbors inside the bounds of current discoveries
than the settler's position. The AI prefers more such neighbors,
then lower cost and coordinates.
The [timing trials](../parity/expansion-timing.md) measure how often
a settler waits when a site exists beyond its knowledge.

With two cities under fog, if there are no known sites and no
survey move, the sheltered settler can move farther from a visible
patrol three hexes away. This applies only when there is no closer
patrol. The destination must be on friendly ground, visible,
reachable, free, outside attack range, clear of adjacent rivals and
outside city centers. Prefer the greatest distance to the nearest
patrol, then lower cost and coordinates. Recheck after each command
so a reserve can open an [exit](../parity/expansion-exits.md) in
the same turn. This fallback leaves centers free for defenders and
production.

A settler with two cities under fog may also scout toward a single
known site with just two known free neighbors. The site must be
unoccupied and safe. The settler picks an adjacent, visible, reachable
tile closer to the site, stopping short of it. The tile must be
unoccupied, clear of attacks and patrol pressure, and away from
adjacent rivals. The move cannot reduce the distance to any visible
enemy military unit. Cost and coordinates break ties. If no such
destination exists, ordinary movement remains available. The
[routing trials](../parity/expansion-routing.md) compare return trips,
losses and game length in both planning orders.

The [Starter discovery trials](../parity/settler-visibility.md)
compare how much ground the first additional settler can see.

The engine checks founding again at the new location. An incomplete
ring never blocks a legal founding at the current position. If the
initial options fall short, the AI extends the draft through the
engine's founding preview. That can disclose a connected second ring
even through a single free neighbor. The planner submits only a complete
selection. In simultaneous turns the city only appears at settlement.
A [founder can be killed](../parity/expansion-safety.md) between an
accepted order and the end of the round.

### Training workers after expansion

Under fog, an AI with at least three cities can [defer a worker order](../parity/expansion-workers.md)
when a unit occupies a threatened center. A new recruit could appear
on a neighboring tile within reach of an enemy. The planner uses the
same pressure check as for settlers. It picks another production target
only if a safer city is already training a worker that the engine
expects to finish no later than a new local order. A completed worker
blocked from appearing does not qualify. Existing orders stay in place.

### Defense and recovery

The [garrison planner](../../engine/crates/aonw_ai/src/actions/garrison.rs)
assigns a ground defender to the first city while the settler is still
founding it. A lone city keeps its guard. Larger empires recall a guard
when a visible military unit comes within two hexes or threatens the city
directly. When an empire reaches the domination threshold it covers its
cities throughout the hold. A complete cultural collection calls guards
to the cities storing artifacts. Threatened cities get priority. The closest
eligible unit covers each post. A stationary guard can hold its own center.
Away from it, a fortified or spent unit cannot take the job from a ready
reserve. An active unit already moved by the planner remains eligible
for the rest of that request, so one approach need not recall every reserve.
A military unit entering visible attack range needs movement left to act.

With two cities under fog, the [departure policy](../parity/expansion-departure.md)
keeps nearby reserves in place during ordinary movement while a city
trains a settler. It applies to eligible ground defenders adjacent to
the city when an enemy military unit is visible within three hexes
of the center. City guard assignments take priority. If the production
forecast says the completed settler has no space to deploy, the
reserves are free to move again.

On the last forecast turn of that queue, a defender can also
[cover the first deployment tile](../parity/expansion-initiative.md).
When a unit occupies the center or a guard has a post there, check
the first two visible, empty neighbors suitable for settlement in
deployment order. Cover the first only if a visible patrol threatens
it or is within two hexes, and the next tile is clear of both risks.

Use an unassigned ground reserve two hexes from the city, adjacent
to the exposed tile. Skip units already moved or standing on the
only two-step path from a visible patrol to that tile. This leaves
city assignments and ordinary attack and movement checks intact.

With fog enabled and three cities known to have been founded by
the player, [keep local cover](../parity/expansion-consolidation.md)
while the newest city has no buildings. If at least two visible
enemy military units are three hexes from an older center and none
is closer, hold one available defender at the center or on a neighboring
tile. Prefer the center. Keep existing guard assignments and let normal
garrison decisions handle closer threats.

A single patrol can alert two garrisons. During this same stage of
expansion, an approaching [reserve](../parity/expansion-reinforcements.md)
can switch posts if it can reach the damaged new city this turn.
The center must be empty and no friendly military unit may be
adjacent. Keep the older post if its city is damaged, holds part
of a winning collection or faces a separate or immediate threat.
Leave stationed defenders in place.

Before recovery, an AI with fog enabled and at least three cities
can [recall a wounded defender](../parity/expansion-relief.md).
The city must be damaged, its center empty and a visible enemy
military unit adjacent. If no ready guard is available next to it,
a fortified ground unit on the ring can return in one legal move.
Leave other city centers, units with orders and carriers alone.

[Combat decisions](../../engine/crates/aonw_ai/src/policy_actions/tactical.rs)
use legal attack previews. The planner considers direct threats to cities,
the combined minimum damage allies can deal and the risk of losing an
attacker to retaliation. It issues one attack and checks the new position
before choosing the next one.

Under fog, the attacker can [return to an empty city](../parity/expansion-priorities.md)
instead of attacking a civilian. The adjacent city must have at most
three hit points and a visible enemy military unit next to it. The guard
leaves room for an incoming recruit unless the enemy can strike before
the recruit appears.

At half health or less, a [wounded unit](../../engine/crates/aonw_ai/src/policy_actions/recovery.rs)
can withdraw to a visible safe hex, favoring a route toward home. A defender
inside its city stays. The planner uses [fortification](combat-preview.md#healing)
to recover and releases the unit at full health.

### Artifacts and trade routes

Between exploration legs a scout can approach a visible artifact. The
[artifact planner](../../engine/crates/aonw_ai/src/policy_actions/artifacts.rs)
checks the path again each turn and returns the carrier to a city with free
storage. A guard may step aside for an adjacent carrier when the city is
safe. The carrier waits if all stores are full.

With cultural victory enabled, the planner prioritizes missing types over
duplicates already stored, carried or under excavation. A free ground unit
outside combat can secure an adjacent site when a scout cannot reach it.
The planner can request one extra founder when all stores are spoken for
and a missing type is visible or a delivery lacks space. The
[cultural victory test](../../engine/crates/aonw_ai/tests/strategic_policy_families/victory.rs)
follows an army from the sixth site through delivery, five turns of control
and replay verification.

Merchants favor links with fewer active routes. The two directions of a
cyclic route count as one link. Estimated travel time and cost break ties.
If another player blocks arrival during settlement, the merchant keeps its
order and retries on a later turn. [Resource agreements](strategic-resource-economy.md)
are independent of merchant movement.

## Orders on the selected unit

A unit can have several orders. The [toolbar](../../clients/aonw_flutter/lib/features/unit_actions/read_model/active_unit_orders.dart)
shows the first applicable action, even when disabled. Pending selections
come first, followed by founding, automation, worker jobs, worker assignments,
excavation and fortification. A queued move and a reversible skip can coexist.

Use the [cancellation check](../multiplayer-protocol.md#unit-action-options)
for the exact command. A blocked job cancellation must never clear unrelated
orders. Recheck the session, player, unit, selection and revision on activation.
Switching away and back invalidates a previous callback.

[Scout exploration](../../engine/crates/aonw_engine/src/movement/auto_explore.rs)
and [worker automation](../../engine/crates/aonw_engine/src/worker/automation.rs)
use the normal movement and work rules. The scout looks for new terrain.
A worker prefers a reachable build site, then an open assignment on an
existing improvement. Reproduce automation bugs across a turn boundary
and a save/load cycle.

## Turn processing and Hotseat

Rust defines the [phase order](../../engine/crates/aonw_engine/src/turn_kernel/processor_order.rs).
Sequential turns advance to the next participant. In simultaneous play,
submitting one player's orders need not settle the turn.

For local play, `nextLocalParticipant` reads the roster without switching the
view. After an AI turn, the runtime restores the observing player. During a
human handoff, cover the map before changing player and clear private panels.
Only a fresh confirmation reveals the next view. Block held buttons, camera
movement, tooltips and accessibility focus behind the cover. On failure,
keep the cover in place and offer retry.

Exercise both directions with fog enabled in the [native tests](../critical-e2e.md).
