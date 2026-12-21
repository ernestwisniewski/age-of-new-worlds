# Turns and orders

## Finding the next action

Rust reports [pending work](../../engine/crates/aonw_engine/src/pending_turn_actions/)
for the current player. Flutter checks the revision and
[orders the list](../../clients/aonw_flutter/lib/features/turns/infrastructure/pending_turn_actions_view_mapper.dart).

1. Combat units, then workers and settlers, then other units. Within each
   group, prioritize visible contact and preserve ties.
2. Cities that need production.
3. Research that needs a selection.

**Action** moves focus. It never issues the suggested order. Closing the
research panel leaves the decision available. Rust reports whether the
player can end the turn. Flutter keeps unfinished selections open but
allows an undoable skip. [Automatic turns](../../clients/aonw_flutter/lib/features/turns/application/automatic_turn_policy.dart)
check the full work list before submitting.

## AI turns

The [planner](../../engine/crates/aonw_ai/src/policy.rs) uses the engine's
work classification to leave active routes and automation alone. During
one bounded turn request it chooses at most one movement destination
per unit. Even if fog hides an obstruction and no step occurs, the planner
can still order other units or attack. A player can redirect a merchant
manually.

The set of issued destinations lasts for one request. A caller that
receives an incomplete turn must handle that result. Repeating very
small requests starts a fresh plan each time. The
[full matches](../parity/full-matches.md) use the Flutter limit of 256
commands in a single request.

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
