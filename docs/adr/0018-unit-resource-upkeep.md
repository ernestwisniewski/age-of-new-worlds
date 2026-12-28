# ADR 0018 · Fuel for deployed tanks

| Status | Date | Implementation |
| --- | --- | --- |
| Accepted | 2026-12-28 | Implemented |

[ADR 0007](0007-strategic-resource-stockpiles.md) protects the resources
allocated to city orders. Fielding tanks also competes with new production
and exports for the oil that remains. The production catalog defines a rate
of one oil per deployed tank per turn. All other units have zero upkeep.

## Settlement

The [turn kernel](../../engine/crates/aonw_engine/src/turn_kernel/final_phases.rs)
settles the players whose turns reset. Count their surviving units after
production and movement, including newly deployed tanks. Apply trade first
so failed shipments cannot fund upkeep. Deduct the smaller of demand and
free oil. A shortfall creates no arrears or combat penalty. This keeps the
result independent of unit ordering when only part of the army has fuel.

The same transition runs in local games, on the server and during replay.
Submitting an intermediate simultaneous turn, querying a forecast or
simulating an AI decision leaves the live balance unchanged.

## Forecast and compatibility

Rust projects each recipient's demand at current production and agreed
trade rates. For a negative net flow, divide free stock by the net loss
and round down to count fully covered turns. Cap the next shortfall at
unit demand. Flutter presents this forecast alongside production warnings.
It sends no command to collect fuel.

[Behavior 10](../engine-persistence.md#behavior-10) changes the result of
replaying the same orders. Schema 3 already persists the resulting stock.
[Player views](../multiplayer-protocol.md#player-snapshots-and-patches)
include the forecast and production queries return the fuel rate before
the player commits. The forecast is derived and never stored in a save.
