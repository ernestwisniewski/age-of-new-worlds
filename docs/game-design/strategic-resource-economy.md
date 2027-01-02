# Resources and diplomacy

## Inventory

The [resource definitions](../../engine/crates/aonw_domain/src/economy/resource.rs)
distinguish stockpiles from resources that require access to a deposit.
[Inventory](../../engine/crates/aonw_engine/src/economy/inventory.rs) includes
only the current player's deposits, production, reservations and agreements.

| Display | Interpretation |
| --- | --- |
| Available oil and aluminium | Free stock after subtracting city reservations |
| Other strategic resources | Revealed controlled deposits plus active import agreements |
| Stored | Free stock plus amounts allocated to production |
| Net flow | Domestic output plus agreed imports less exports and unit demand per turn |
| Shortage | Missing resources for an unlocked unit with no affordable cost option |

Presence counts agreements while flow counts quantities. Neither guarantees
a production order will succeed. Ask Rust for the city's actual quote.

## Pillaging and repairing improvements

Move an idle land combat unit onto a visible enemy farm, river farm,
mine, coal shaft, uranium mine, bauxite mine or land-based oil well.
While at war with the owner, select **Pillage improvement**. The preview
shows the tile bonus at stake. The actual change to a city's income
depends on who works the tile, passive income and city modifiers.
The preview keeps enemy deposits, staffing and stockpiles private.

A damaged improvement stays on the map and still counts toward
improvement scores and research requirements. The terrain
keeps its normal yield. The improvement loses its bonus and cannot take
a new worker assignment. A [road on the same tile](road-network.md#pillaging-and-repairing-roads)
keeps its own condition. Choose which target matters more before spending
the unit's remaining movement.

| Damaged site | Effect until repair |
| --- | --- |
| Farm, river farm, mine, coal shaft or uranium mine | Suspends the improvement bonus. Access to revealed deposits follows the normal territorial rules. |
| Producing oil well | Also stops one oil per turn. |
| Producing bauxite mine | Also stops one aluminium per turn. |

Existing stocks and reservations stay in place. For example, with one
working oil well and one deployed tank, local extraction covers upkeep.
After a raid, the tank draws one oil per turn from reserves unless a
delivery replaces the missing production.

Find damaged tiles in the notification or under **Empire** > **Economy**.
Choose [**Plan repairs**](road-network.md#planning-repairs) to compare
ready workers and preview safe routes. Use **Shortages** to prioritize
a known oil well or bauxite mine when its output would help with a
shortage. This includes a projected fuel gap for tanks. Restoring one
unit per turn may cover only part of the deficit. The worker checks the
route again each turn and stops if a new threat blocks the way.

If an idle worker is already on an owned damaged site, select
**Repair improvement**. Review the bonus and any known extraction that will resume.
The repair takes effect immediately, uses all remaining movement and costs
no build charge. Peace does not prevent repairs. Missed production is lost.

## Tank fuel

Check the oil card in the strategic inventory to see tank demand, how
many turns the reserve covers and any fuel missing next turn. Each working
oil well on a revealed, controlled deposit produces one oil per turn.
The production list and unit details show both costs before you commit.
A city reserves two oil to build a tank. The tank needs one oil per turn
once deployed, starting at the first settlement that includes it. A tank
waiting for a free spawn tile consumes no fuel.

With two tanks, one oil well and three free oil, the reserve falls by one
per turn. It covers three full turns. An import of one oil per turn would
keep the reserve steady for as long as deliveries continue. The forecast
assumes current production, units and agreements stay in place.

The engine [settles fuel](../adr/0018-unit-resource-upkeep.md) after trade
using actual deliveries. In sequential play the incoming player pays. In
simultaneous play everyone pays once when the turn resolves. Tanks can use
only free oil. When deliveries fall short, all your tanks lose one movement
point for that turn, down to a minimum of one. They keep their combat
strength. There is no debt. A full delivery at the next reset restores
normal movement.

A current movement penalty and a projected deficit can appear together.
The oil warning offers shortcuts when you have an eligible deposit or
a trading contact. The deposit shortcut first looks for a visible
damaged well you own, then an undeveloped oil deposit in sight. The
sources list marks pillaged improvements. Selecting a deposit opens
its map inspection without moving a unit. The import shortcut opens
negotiations with oil selected. Check the partner and terms before
sending a proposal.

## Production and trade

An active import of horses permits cavalry production. Imported iron
likewise meets the iron requirement for heavy infantry and field cannons.
Buildings that require a local deposit still need one. An oil or aluminium
shipment becomes available to spend only after delivery.

Changing a queue refunds its reservation, validates the replacement and
reserves the selected bundle atomically. Rejection leaves the queue intact.
A completed unit waiting for a spawn tile keeps its reservation. Completion
and rush never charge it twice. See [the stockpile decision](../adr/0007-strategic-resource-stockpiles.md).

The [trade query](../../engine/crates/aonw_engine/src/diplomacy/trade_offers/query.rs)
requires a known contact. It returns purchase and exchange options without
exposing foreign stock, sources or research. Export capacity accounts for
committed output. War blocks offers. The current treasury limits the bid,
but does not guarantee future payments.

Extraction precedes settlement. The engine checks route, quantity, stock
and payment. A blocked trade cannot charge for an undelivered shipment.
Both legs of a reciprocal exchange settle together.

## AI purchases

When a city plans to train a warrior, the [AI planner](../../engine/crates/aonw_ai/src/policy_actions/trade.rs)
checks whether it can train heavy infantry or cavalry instead. It uses
available resources first. If iron or horses are missing, the planner
checks a known contact's offer and tries both the agreement and the
recruitment order in an isolated simulation. A failed order leaves the
original choice intact.

The planner prefers an eight-turn exchange that leaves at least one
uncommitted domestic deposit. It keeps stockpiled resources. A purchase
costs two gold per turn for eight turns. It must fit the current treasury
after allowing for outstanding payments, current operating losses without
Wealth and a reserve of six gold plus two per city.

## Contact history

The [history query](../../engine/crates/aonw_engine/src/diplomacy/history/)
returns up to 128 points per page for one pair. Preserve order within a
turn. An empty history can still have a current score. Discard responses
after a contact, player or revision change. Recheck a proposal's availability
when restoring a minimized dialog.

The [contact list](../../clients/aonw_flutter/lib/features/diplomacy/presentation/diplomacy_contacts.dart)
counts both deliveries of a reciprocal exchange as one deal using their
shared exchange group. It shows the earliest expiry among active deals.
Open the partner's agreements to inspect each delivery separately.

## HUD warnings

[Flutter](../../clients/aonw_flutter/lib/features/map/read_model/player_economy_view.dart)
warns immediately for a negative treasury. Otherwise it warns if three more
turns at the current rate would leave less than zero. At −10 per turn,
a balance of 30 is safe and 29 triggers a warning. Use the same result for
the strip and detail panel.

For [strategic shortages](../../engine/crates/aonw_engine/src/economy/shortage.rs),
any affordable bundle is enough. If none is affordable, Rust reports missing
kinds from the first option. Existing reservations remain committed.
