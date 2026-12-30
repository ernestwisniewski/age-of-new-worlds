# Architecture decisions

![A brass model of the solar system beside a drawing of its gears.](../images/orrery.jpg)

An architecture decision record (ADR) explains a constraint and why it
exists. All decisions below are accepted and implemented. Version numbers
in a decision describe the contract at the time. See the [protocol guide](../multiplayer-protocol.md)
for active interfaces.

## Rules and state

- [0008 · What the Rust engine owns](0008-engine-ownership.md)
- [0003 · Player commands, system commands and events](0003-command-boundaries.md)
- [0006 · Roads and movement costs](0006-transport-infrastructure.md)
- [0007 · Strategic stockpiles and production costs](0007-strategic-resource-stockpiles.md)
- [0018 · Fuel for deployed tanks](0018-unit-resource-upkeep.md)
- [0019 · Army supply and fortified recovery](0019-army-supply.md)

## Clients and maps

- [0012 · Flutter and Flame rendering](0012-flame-renderer-for-flutter.md)
- [0010 · Terrain3D in Godot](0010-terrain-backend-for-godot-authoring.md)
- [0011 · Map editing and generation](0011-logical-map-workbench-and-generation.md)
- [0014 · Shared game data and local turn flow](0014-shared-gameplay-read-models.md)
- [0015 · Unit order priority](0015-unit-order-priority.md) replaces the toolbar policy in 0014.
- [0016 · Player queries and UI decisions](0016-recipient-queries-and-ui-policy.md) replaces the end-turn display policy in 0014.

## Multiplayer and replay

- [0004 · Protocol versions and compatibility](0004-versioned-multiplayer-protocol.md)
- [0013 · Running Rust inside Serverpod](0013-in-process-engine-host-for-multiplayer.md)
- [0017 · Player views and replay receipts](0017-recipient-facts-and-replay-receipts.md)

## When to add a decision

Write an ADR when changing who controls game state, determinism, command
semantics, saved data, network compatibility or trust across a native boundary.
Local implementation details belong in code and tests.

Record status (proposed, accepted, rejected or superseded) separately from
implementation progress. To replace an accepted decision, add a new record,
link both ways, mark the superseded scope and update the checks and guides.
