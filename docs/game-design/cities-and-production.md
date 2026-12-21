# Cities and production

## Founding a city

[Planning marks](../../engine/crates/aonw_engine/src/city_planning.rs) show
potential centers and expansion tiles on discovered terrain. An unknown
foreign city cannot remove a suggestion. The engine checks the complete
world again when the player confirms.

The [founding preview](../multiplayer-protocol.md#read-only-previews-and-planning)
returns a connected selection and `canConfirm`. Removing a connecting tile
can also remove fields in the second ring. Keep the latest returned
selection. Cancel or close the panel without issuing a command. Only
confirmation schedules construction. See the [preview tests](../../clients/aonw_flutter/test/features/cities/application/city_founding_preview_test.dart).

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

### City comparisons

Sort by population and production descending, then name and ID. Show
base production here. Bonuses for a specific target belong in its forecast.
Clear private city details on a player change, even at the same revision.

## Choosing production

| Player question | Rust source |
| --- | --- |
| Can I build this? | [Availability](../../engine/crates/aonw_engine/src/production/availability.rs) checks unlocks, site requirements and costs. |
| When will it finish? | [Forecast](../../engine/crates/aonw_engine/src/production/forecast.rs) uses retained investment and the target's current rate. Continuous projects have no completion turn. A finished unit may be waiting for a spawn tile. |
| What changes if I build it? | [Details](../../engine/crates/aonw_engine/src/production/details.rs) compare passive city output with and without the building while holding other inputs fixed. |
| What will a rush cost? | [Rush quote](../../engine/crates/aonw_engine/src/production/rush_quote.rs) supplies the increment, price and blocker. Insufficient gold can leave a visible price. |
| Does the unit fit? | [Supply](../../engine/crates/aonw_engine/src/production/supply.rs) caps city capacity by map size. Usage includes existing units and other cities' queues. |

Locked items remain inspectable. [Building scores](../../engine/crates/aonw_engine/src/production/ranking.rs)
let Flutter [sort the catalog](../../clients/aonw_flutter/lib/features/production/presentation/production_building_sort.dart).
Sorting never authorizes a purchase. On rejection keep the panel open and
refresh the [resource quote](strategic-resource-economy.md).

## World wonders

A wonder can finish only once. The [completion resolver](../../engine/crates/aonw_engine/src/production/wonder.rs)
uses deterministic processing order and returns losing investments to city
overflow. Capturing the host city transfers active effects. Destroying it
leaves the wonder completed and inactive. Test races, refunds, capture and
destruction when changing the [definitions](../../engine/crates/aonw_content/src/ruleset/production/wonder.rs).
