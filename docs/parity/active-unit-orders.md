# Active unit orders in the selection toolbar

Flutter chooses the primary control for the selected unit. Rust validates each
command and returns the facts needed for that choice. [ADR 0015](../adr/0015-unit-order-priority.md)
records the boundary. The reference is the archived `aonw` revision
`c6473641`, particularly `hud_selection_unit_mode_action_specs.dart` and
`hud_selection_worker_action_specs.dart` under
`lib/game/presentation/widgets/hud/selection`.

## Inputs at one revision

[Client API 49 and server host API 13](../multiplayer-protocol.md#unit-action-options)
remove the exclusive `activeOrder` field. The [query](../../engine/crates/aonw_engine/src/unit_action_options.rs)
returns three independent validation results. A null rejection code means
the command passed its own preflight.

| Command | Required field | Cancellation scope |
| --- | --- | --- |
| General cancellation | `cancelRejectionCode` | All activities and standing orders, including restoring movement for a reversible skip |
| Cancel construction | `workerJobCancelRejectionCode` | The job and queued movement |
| End an assignment | `workerAssignmentCancelRejectionCode` | The assignment and queued movement |

Both worker commands preserve unrelated activities and posture. A missing
movement definition can block general cancellation while leaving a worker
command available. Lifecycle checks run before slot checks. A lifecycle
blocker alone therefore says nothing about whether a particular job exists.

The [Flutter mapper](../../clients/aonw_flutter/lib/features/unit_actions/infrastructure/unit_action_options_view_mapper.dart)
checks the selected unit, recipient, revision, state digest, map hash and
ruleset hash before joining the result to the owning player's view. That
view already includes posture, job, assignment, excavation, founding,
pending selections and routes. The mapper rejects mismatched worker slots.
The toolbar needs no extra worker query. This read-only change leaves
archive schema 3 and engine behavior 5 unchanged.

## Presentation order

The [pure Flutter function](../../clients/aonw_flutter/lib/features/unit_actions/read_model/active_unit_orders.dart)
builds an immutable list. The toolbar uses the first entry even when its
command is blocked. A blocked job cannot fall through to an assignment or
general cancellation.

1. A pending attack, worker selection, merchant destination or commander
   merge for this unit takes priority. Each has a distinct caption.
2. A founding draft belonging to this unit or a saved founding job follows.
3. A scout exploring automatically or a worker working automatically shows
   the corresponding stop control.
4. A worker's job precedes its assignment.
5. Excavation precedes fortified posture. A fortified unit shows Stop healing
   with the heart icon when `canHeal` is true and Stop fortifying with the
   defense icon otherwise. Both use general cancellation.
6. Imported worker activities on another unit kind keep their typed
   commands after the standard modes. An unusual automatic posture retains
   a generic cancel control.

Local targeting and confirmation panels retain their own controls. A saved
merchant route, queued movement and a reversible skip keep their ordinary
buttons when no primary entry replaces them. A queued move can coexist with
a skip. Its badge displays the positive `queuedMove.futureTurns` from the
stored itinerary. Null means completion this turn or unknown timing.

## Input and verification

An active control captures the unit, actor, session scope, full stamp,
query identifier, options object and selected entry. The workflow rechecks
that context after publishing the pending state and before dispatch. A
different selection, including a return to the same unit, invalidates the
old callback. A stale completion cannot replace newer options.

- [Engine tests](../../engine/crates/aonw_engine/src/unit_action_options/tests/cancellation.rs)
  compare preflights with actual commands. [Runtime tests](../../engine/crates/aonw_server_runtime/tests/player_query/active_unit_orders.rs)
  compare local and online responses.
- [Priority tests](../../clients/aonw_flutter/test/features/unit_actions/read_model/active_unit_orders_test.dart)
  cover simultaneous activities and imported units. [Toolbar tests](../../clients/aonw_flutter/test/features/unit_actions/presentation/active_unit_order_toolbar_test.dart)
  check that switching layouts preserves legal commands and dispatches none.
- [Selection tests](../../clients/aonw_flutter/test/features/map/application/map_unit_action_options_test.dart)
  cover overlapping requests. [Cancellation tests](../../clients/aonw_flutter/test/features/map/application/map_active_order_cancellation_test.dart)
  cover duplicate clicks, stale callbacks and blocked worker actions.
- [HUD comparisons](m2-interface.md) describe the visual reference and its limits.
  [Golden tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_active_order_toolbar_golden_test.dart)
  exercise phone, landscape and desktop layouts at 200% Polish text scaling.
