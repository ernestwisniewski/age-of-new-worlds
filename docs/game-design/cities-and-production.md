# Cities and production

## Founding a city

[Planning marks](../../engine/crates/aonw_engine/src/city_planning.rs) show
potential centers and expansion tiles on discovered terrain. An unknown
foreign city cannot remove a suggestion. The engine checks the complete
world again when the player confirms.

Choose **Found city** on the settler to start a preview. Select highlighted
tiles on the map or expand the tile list. It names each choice by known
terrain and direction from the center. A stable number distinguishes
otherwise identical choices. Keep the selection count and both actions
available while scrolling the list.

The [founding preview](../multiplayer-protocol.md#read-only-previews-and-planning)
returns a connected selection and `canConfirm`. Removing a connecting tile
can also remove fields in the second ring. Keep the latest returned
selection. Cancel or close the panel without issuing a command. Only
confirmation schedules construction. See the [preview tests](../../clients/aonw_flutter/test/features/cities/application/city_founding_preview_test.dart).

When a settler completes a city, a carried artifact stays on the center
hex and can be excavated again. A commander spends a settler troop and
[keeps the artifact](../../engine/crates/aonw_engine/tests/city/environment.rs).
Founding a city never puts the artifact directly into storage.

## Reading city output

[City details](../../engine/crates/aonw_engine/src/economy/city_details.rs)
use the same calculations as turn settlement. Always combine the source
breakdown and totals from one city, player and revision.

- Gross food, surplus after upkeep and food deposited into storage can all
  differ. Growth uses the deposit. A growth estimate requires at least one
  settlement and can be absent if the city cannot grow at this rate.
- Wealth projects contribute to gold. Research projects, artifacts and
  wonders can contribute to science. Use [tile output](../../engine/crates/aonw_engine/src/economy/tile_output.rs)
  for worked fields and worker recommendations.
- The [empire overview](../../engine/crates/aonw_engine/src/empire/) includes
  owned entities only. Flutter draws chart proportions from the supplied values.

Residents first work the fields the player selected. To fill the remaining
slots, the [automatic selector](../../engine/crates/aonw_engine/src/city/rules/scoring.rs)
ranks land by the full yield of the improved tile. A farm can therefore move
plains ahead of grassland. An idle improvement contributes its passive yield
after the selection. [Field tests](../../engine/crates/aonw_engine/tests/economy/worked_hexes.rs)
cover the choice with and without a farm and a manual override.
The city panel counts both manual and automatic assignments. The map
distinguishes the two so the player can change the manual assignments.

At six and ten residents the base territory limit rises to eight and ten
hexes respectively. Completed buildings keep their bonuses across both
thresholds. For example, Housing raises those limits to ten and twelve.
The [territory query](../../engine/crates/aonw_engine/src/city/capacity.rs)
adds the current owner's technology bonus separately.

### City comparisons

The [empire panel](../../clients/aonw_flutter/lib/features/empire/presentation/empire_browser.dart)
starts with the engine's order by population and production descending,
then name and ID. Sorting by another metric preserves that order for ties.
The chart compares up to six cities after sorting. The searchable list
includes every owned city.

Growth compares food deposited per turn. A zero deposit can also mean
that storage is full. Use the city details for the time to the next resident.
Production uses base output because bonuses depend on the target.
Clear private city details on a player change, even at the same revision.

The [economy view](../../clients/aonw_flutter/lib/features/empire/presentation/empire_economy.dart)
lists each city once, with all applicable reasons for review. Empty queues
come first, followed by active orders with zero base production, then cities
with no food deposits. The list preserves the engine's order within each
group. **Choose production** opens the catalog for an idle city after
checking that the player can still act.

### Stability and city yields

The [stability forecast](../../engine/crates/aonw_engine/src/economy/turn/stability/calculation.rs)
uses the player's current cities, territory and sources of order. Expansion
can increase the cost of city count, population and frontier cohesion.
Conquered cities and war weariness have separate costs.

The **Stability** report lists idle cities first. Selecting any owned city
opens its production catalog with a filter for buildings that improve order.
The filter uses the city's current options and excludes blocked and active
orders. Players can return to the full catalog even if the filtered list is
empty. Inspecting another building preserves the current order. Replacing
it still requires confirmation.

[City yields](../../engine/crates/aonw_engine/src/economy/turn/city_output.rs)
use the stored stability score. The engine updates that score during the
[final turn phases](../../engine/crates/aonw_engine/src/turn_kernel/final_phases.rs).
When the scores differ, the empire panel shows both. The forecast describes
the effect of its band without changing the displayed city yields.

## Choosing production

| Player question | Rust source |
| --- | --- |
| Can I build this? | [Availability](../../engine/crates/aonw_engine/src/production/availability.rs) checks unlocks, site requirements and costs. |
| When will it finish? | [Forecast](../../engine/crates/aonw_engine/src/production/forecast.rs) uses retained investment and the target's current rate. Continuous projects have no completion turn. A finished unit may be waiting for a spawn tile. |
| What changes if I build it? | [Details](../../engine/crates/aonw_engine/src/production/details.rs) compare passive city output with and without the building while holding other inputs fixed. |
| What will a rush cost? | [Rush quote](../../engine/crates/aonw_engine/src/production/rush_quote.rs) supplies the increment, price and blocker. Insufficient gold can leave a visible price. |
| What will the unit consume? | The [unit quote](../../engine/crates/aonw_engine/src/production/options.rs) separates the initial resource reservation from [fuel per turn](strategic-resource-economy.md#tank-fuel) after deployment. |
| Does the unit fit? | [Supply](../../engine/crates/aonw_engine/src/production/supply.rs) caps city capacity by map size. Usage includes existing units and other cities' queues. |

Locked items remain inspectable. [Building scores](../../engine/crates/aonw_engine/src/production/ranking.rs)
let Flutter [sort the catalog](../../clients/aonw_flutter/lib/features/production/presentation/production_building_sort.dart).
Sorting never authorizes a purchase. On rejection keep the panel open and
refresh the [resource quote](strategic-resource-economy.md).

When a unit appears, a Hero Sword stored in its city grants two experience
points. [Normal and rushed orders](../../engine/crates/aonw_engine/tests/production/artifact_experience.rs)
use the same rule.

An AI city keeps its current building, unit or wonder order. The
[empire assessment](../../engine/crates/aonw_ai/src/strategy.rs) counts queued
recruits toward demand without adding them to deployed strength. Commanders
carrying settlers count as founders. The empire budgets one merchant for
each city after the first and one scout when fog of war is enabled.

A city needs at least one defender. Leaders with higher aggression can
target larger armies. An empire with one or two cities also asks for a
reserve defender when it sees foreign troops. A visible army larger than
the planned defense by more than the city count (at least two) raises
the target by the excess.

When no building, wonder or needed recruit is available, the
[production planner](../../engine/crates/aonw_ai/src/policy_actions/economy.rs)
runs Wealth or Research according to the leader's priorities. It checks for
new orders without restarting the project.

### Unit supply

Each city contributes its population plus the food left after feeding its
residents. A deficit contributes zero extra supply. Flat food from buildings
and specialization counts. As in the original game, wonder food, storage
multipliers and stability adjustments do not change this limit.

For example, three residents working three plains produce five food including
the city center. Upkeep consumes three, so the city supports five points of
supply. The catalog offers a fifth one-point warrior and blocks a sixth.
The engine sums the cities before applying the map cap. Replacing a queue
releases only that city's reservation for the calculation.

The [production tests](../../engine/crates/aonw_engine/tests/production/supply_parity.rs)
check the same boundary in catalog entries, details and commands. The
[runtime tests](../../engine/crates/aonw_local_runtime/tests/production_runtime/details.rs)
verify that a rejected order leaves the saved queue and revision intact.

## World wonders

A [world wonder](../../engine/crates/aonw_content/src/ruleset/production/wonder.rs) can finish only once.
The [completion resolver](../../engine/crates/aonw_engine/src/production/wonder.rs)
uses deterministic processing order and returns losing investments to city
overflow. The registry records the original builder. The current owner of the
host city receives its local and empire effects, including science and
stability. Destroying the city ends these effects permanently. The wonder
remains unavailable for construction. The [conquest tests](../../engine/crates/aonw_engine/tests/combat/wonder_conquest.rs)
check both outcomes after restoring the city and wonder registry. If a
scenario omits the founder, the first capture records the original owner
so conquest costs still apply and reclaiming the city removes them.
