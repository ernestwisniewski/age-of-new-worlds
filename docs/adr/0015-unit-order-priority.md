# ADR 0015 · Unit order priority in the HUD

| Status | Date | Implementation |
| --- | --- | --- |
| Accepted | 2026-12-17 | Implemented |

This decision supersedes [ADR 0014](0014-shared-gameplay-read-models.md)
only for the priority of orders in the selected unit's toolbar. The engine
retains its existing responsibilities for command availability, end-turn
policy and local turn continuation.

## Context

A unit can have several orders at once. For example, a saved move can
coexist with a reversible turn skip. An imported unit can have both a worker
job and a worker assignment. The former `activeOrder` field selected a single
mode and coupled a particular toolbar layout to the shared query contract.

## Decision

Rust validates each command against the current actor, unit, revision and
turn lifecycle. The [unit action query](../multiplayer-protocol.md#unit-action-options)
reports separate results for general cancellation, worker job cancellation
and worker assignment cancellation. Rust also provides injury, reversible
skip and movement timing facts.

Flutter combines these results with the selected unit's posture, activities
and orders in the same recipient view. The snapshot and its patches already
carry the recipient's pending action and city founding draft. Flutter checks
which unit they concern before using them. A local presentation rule chooses
the primary control, caption, icon and badge. Changing the priority requires
no game command and leaves the available commands unchanged.

A cancellation callback retains the selection, actor, session, query and
revision that produced the control. Flutter discards stale callbacks and
dispatches only the corresponding command. A blocked worker cancellation
must never fall back to general cancellation, which could clear unrelated
orders. Rust validates the command again when it executes.

## Compatibility and verification

Client API 49 and server host API 13 replace `activeOrder` with two required
nullable rejection codes. The [persistence contract](../engine-persistence.md)
is unchanged. Local and online queries for the same recipient must yield
the same facts. Tests should exercise simultaneous activities, different
display priorities, and a change of selection while a query is in flight.
Changing only the layout must issue zero commands.
