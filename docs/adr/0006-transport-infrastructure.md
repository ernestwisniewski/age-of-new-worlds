# ADR 0006: Transport Infrastructure Ownership And Traversal

- Status: Accepted
- Date: 2026-08-11
- Implementation: Implemented

## Context

Roads affect movement, rendering, fog, saves, replay, AI, and multiplayer. Treating them as field improvements would prevent a farm or mine from sharing a hex and would mix economic yield with pathfinding.

Applying a road discount in every movement caller would also let previews, queued paths, automation, merchants, AI, and authoritative commands disagree.

## Decision

Transport is an independent aggregate in authoritative state.

```mermaid
flowchart LR
  Worker["Ready worker"] --> BuildCommand["Build road command"]
  BuildCommand --> Job["Authoritative worker road job"]
  Job --> WorkerPhase["Worker economy phase"]
  WorkerPhase --> Segment["TransportSegment in state"]
  Improvement["Field improvement"] -. coexists on the same hex .-> Segment
  Segment --> Resolver["UnitTraversalCostResolver"]
  Resolver --> Consumers["Manual move / preview / queued path / automation / merchants / AI"]
  Segment --> Projection["Recipient projection"]
  Segment --> Renderer["Independent road rendering"]
```

`TransportNetworkState` stores deterministic `TransportSegment` values keyed by hex. A segment may coexist with a field improvement and records its kind, condition, builder, and optional originating city.

The binding rules are:

- road construction is an authoritative command;
- only a ready worker may start a legal road job on passable, non-city-center, non-foreign land;
- starting the job consumes current movement;
- completion uses the worker economy phase and does not consume the worker's field-improvement charge;
- every land movement path uses `UnitTraversalCostResolver`;
- an operational road reduces a passable land entry cost but never makes blocked terrain passable;
- roads do not affect naval or air movement;
- manual movement, previews, queued paths, auto-explore, workers, merchants, and AI use the same resolver;
- the builder always sees its roads. Other players need current visibility.
- road rendering is separate from economic improvements.

Connectivity is derived from segments and city positions. It is not persisted as a second graph.

## Consequences

One road segment occupies a hex. [Pillaging and repair](../game-design/road-network.md#pillaging-and-repairing-roads)
change its condition while preserving its original builder, originating
city and any separate field improvement. The current condition determines
movement discounts, city bonuses and supply reach. A temporary blockade
only interrupts delivery and city links. A unit leaving the tile cannot
reverse lasting damage.

## Verification

Tests cover command legality, construction completion, deterministic serialization, schema upcast, land/air/blocked traversal, all movement call sites, recipient projection, HUD localization, and rendering.

The road state, worker job representation, durable codec, functional multiplayer revision, and cross-version fixtures must move together whenever this contract changes.

## Related Decisions And Documentation

- [ADR 0008: Engine ownership](0008-engine-ownership.md)
- [ADR 0003: Command boundaries](0003-command-boundaries.md)
- [ADR 0004: Versioned multiplayer protocol](0004-versioned-multiplayer-protocol.md)

## Rejected alternatives:

- Modeling roads as field improvements that cannot coexist with farms or mines.
- Applying road discounts independently in each movement caller.
- Persisting a second connectivity graph alongside transport segments.
