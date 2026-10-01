# Active unit orders in the selection toolbar

Reference: `flame_4x` selection mode, worker and unit action specifications in
`lib/game/presentation/widgets/hud/selection`.

Client API 47 exposes three required fields in the revision-bound
`unitActionOptions` query: `canHeal`, nullable `activeOrder` and nullable
`queuedMove`. Server host API 11 shares this query shape. The canonical archive
schema and behavior fingerprint remain at 3 and behavior 5.

Rust selects an exclusive mode in source priority: owned interaction or founding
draft, founding job, Scout exploration, Worker automation/job/assignment,
excavation, then fortification or healing. Imported worker slots on another
unit kind retain their legal typed cancellation after those source modes.
Remaining busy postures use the generic cancellation description. Ordinary
queued movement, reversible skip and a saved Merchant route remain separate
facts; they do not imply an exclusive mode or exclude another activity slot.

The mode includes a closed kind, its cancellation command and the exact
command's current rejection code. Generic cancellation clears all native
activities and standing orders. Worker-job and assignment cancellation clear
only their own slot and queued movement, preserving unrelated activities and
posture. Their availability comes from the shared command preflight, including
its revision and lifecycle checks; it does not inherit generic cancellation's
maximum-movement-definition requirement. Flutter does not query Worker options
or classify a unit kind to choose the command.

`canHeal` is the shared native injury fact, independent of command availability.
Heal uses the existing fortification command. The active healing/fortification
buttons show their own icons and Stop labels. Queued Move and active Skip retain
their ordinary selected icons and invoke captured generic cancellation. The
saved Merchant controls retain ordinary Skip alongside them.

Queued movement carries nullable `futureTurns`: a positive count of future
turns from the native stored itinerary, or null for current-turn completion or
unknown timing. The source-style badge formats that value directly; it performs
no turn or movement arithmetic in Dart. Other jobs and cyclic Merchant routes
receive no invented ETA.

An active cancellation callback pins unit, actor, all four stamp fields,
session/load scope, exact query identity, exact options and exact mode. Dispatch
publishes pending synchronously and checks the context again before calling the
selected unit/worker port. Completion cannot replace a different selection,
query, local decision or session. Ordinary Merchant cancellation additionally
retains its logistics disclosure and query context.

The presentation retains 48-pixel input targets, separate visible captions and
complete tooltip/semantic reasons. Its responsive checks cover phone, short
landscape with bottom safe areas and desktop at 200% Polish text. Widget and
golden coverage does not qualify a physical phone or desktop. Native guidance
and pulse suggestions remain a subsequent query/presentation stage.

Verification includes 3189 Flutter tests, 189 SDK tests, ten inspected active-order
goldens, native mode/priority/cancellation/timing tests, local/server query parity,
45 packaged-server FFI tests and 64 isolated database integration tests. Queued
Move dispatches one captured generic cancellation without entering local movement;
Merchant travel formats the supplied native ETA even when a candidate has another
estimate. Existing army, attack and Merchant goldens remain unchanged; four idle
unit goldens now use the native injury fact to show Heal.
