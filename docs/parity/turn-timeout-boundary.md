# Canonical timeout preparation

The Serverpod scheduler previously reproduced Rust's
`turn_kernel::support::ordered_submission_scope` by reading canonical identity,
required submissions, submitted players, kicked players and resigned players in
Dart. That gave host implementations separate copies of the turn policy.

`GameEngine::timed_out_turn_scope` now calls the same ordered-scope helper as
normal submission. It rejects stale revisions and returns no work for terminal,
sequential or fully submitted turns. The ordering is the immutable participant
order, not a client sort or set iteration. The host owns wall-clock deadlines;
Rust owns which participants settle and which participants receive timeout facts.

Host API 6 adds a bounded, strict `prepare_turn_timeout` native operation. It
validates world identity, canonical state, expected revision and the trusted UTC
timestamp, then returns the existing `FinalizeTimedOutTurn` replay DTO. It does
not project HUD data, record activity, advance the canonical revision or change
the engine behavior fingerprint. Serverpod calls it under the existing match
row lock, applies the prepared command, and persists exactly that command with
state, events, recipient activity and replay in the same transaction.

The new C entry point follows the existing reviewed ownership contract: the
caller keeps immutable world/request buffers alive during the synchronous call;
null world pointers are rejected before dereference; JSON input/output use the
existing bounds; panic containment and response disposal use the existing
helpers. The prepared world is cloned by its shared immutable ownership, not
retained from an ephemeral request. This adds four explicit unsafe occurrences
in the existing ABI source and three in its null-pointer regression, with no
unsafe code in engine/domain/runtime. The exact census records these reviewed
lines; crate edges, purity restrictions and complexity/line limits are unchanged.

Validation: 30 engine turn-kernel tests, six runtime contract tests, eight native
Rust tests, two real Dart/native adapter tests and 28 isolated PostgreSQL
integration tests pass. Clippy for all targets of engine/contracts/server runtime/
native, server analysis and the Rust architecture gate pass.
