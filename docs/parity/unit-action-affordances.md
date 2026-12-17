# Routine unit action affordances

Client API 44 adds the revision-bound `unitActionOptions` query for one selected,
recipient-owned unit. Its result contains fortify, skip and cancel availability,
explicit nullable rejection codes, reversible skip and cancelable order facts,
current/maximum movement, and the engine-defined movement units per display
point. Foreign and missing units reject the query; their private facts are never
returned. The query leaves map snapshots and patches unchanged.

Rust evaluates availability with the validator that executes the same commands.
Match and turn lifecycle checks block capabilities while preserving owned order
facts for display. Flutter renders this evidence and sends typed commands. It
refreshes selected-unit options with the current recipient and revision instead
of deriving command legality or movement scale locally.

`hasCancelableOrder` includes standing posture, activity, queued movement,
merchant route, targeting, founding draft and reversible turn skip. Cancellation
restores movement recorded by skip and clears its facts. A unit may accept the
canonical cancel command without owning an order. Since client API 49,
[Flutter selects the primary order](active-unit-orders.md) from the owned
projection and independent cancellation checks. Healing uses fortification.

Routine toolbar callbacks capture the action, unit, actor, complete native stamp,
session scope, query correlation and exact options at build time. Dispatch checks
these facts again before entering the shared command workflow. A callback retained
across A–B–A selection or a same-stamp reload cannot act on a newer query. A local
decision that takes ownership of the toolbar also blocks that captured entry.
The immediate action API remains available for intentional current-context input;
the workflow still rechecks context after publishing pending state and after the
command returns.

The selected-unit query avoids adding fields to every map unit or publishing
every owned unit again when turn permissions change. Existing snapshot/patch
payloads, allocation ceilings, canonical state and replay result hashes remain
unchanged by this query. API 44 retained behavior 4 and existing save/replay
compatibility; it changed wire envelope version signatures only.

Verification covers command/affordance agreement, lifecycle blockers, strict
Rust and Dart contracts, native skip/cancel restoration, stale query rejection,
recipient changes and shared local/server encoding. Portable performance uses
the same workloads and ceilings; only versioned response signature expectations
are migrated after the unchanged limits pass.
