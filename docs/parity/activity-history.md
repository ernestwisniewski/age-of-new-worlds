# Activity history and turn timeline

Reference: `flame_4x` at `c6473641e57eb4337218234669c361db01c45d6e`,
`game/application/ports/activity_history_entry.dart`,
`game/application/services/game_event_descriptor*.dart`, and
`game/presentation/widgets/activity_log/`.

The reference preserves entity names with events and offers All, Combat, City,
Diplomacy and Technology filters plus per-turn counts. Its transient notification
queue is a different concern from durable history. Reconstructing old event
context from the current Flutter map loses removed subjects and can attach
information that became visible only later.

| Required UI data | Shared Rust owner | Flutter responsibility |
| --- | --- | --- |
| History-worthy milestone and category | `aonw_projection::activity::activity_category` | Localized category labels and icons |
| Disclosed event | `project_recipient_activity`, using `RecipientDisclosure::observed_transition` | Format the typed event |
| Name, owner, type and position at occurrence | Compact `ActivitySubjectsView` from visible before/after projections | Display recorded context, request map focus |
| Turn | Explicit turn on lifecycle events; otherwise the transition's originating turn | Localized turn label |
| Stable entry identity | Recipient-local sequence assigned by `ActivityHistory` | Widget identity and selection |
| Descending filtered pages | Rust history query, 64 entries per page | Request next exclusive cursor |
| Category counts across turns | Rust timeline over the entire retained journal | Chart geometry and accessibility labels |
| Retention and missing earlier history | 2048 milestones per recipient, explicit truncation and starting checkpoint revision | Explain the recorded range |

The milestone policy follows the reference's substantive events. Movement,
exploration/merchant planning, army detachment, attack initiation, combat
experience, science increments, individual end-turn and artifact lifecycle
substeps do not become log entries. Existing transient effects remain available.
Resolved combat, casualties/retreats, city development/capture, worker completion,
diplomacy, completed research and objective/lifecycle milestones remain.
City destruction retains the reference's Other category.

Context captures only referenced entities: at most three distinct units and one
city, sorted by identity. Names and positions use the visible post-transition
subject, falling back to the visible pre-transition subject when it disappears
or is no longer visible. Unrelated units, private army/queue/economy details and
newly hidden subject metadata never enter this read model.

History is auxiliary to canonical gameplay. A batch requires the same recipient,
map, ruleset and exact previous stamp, with one consecutive revision. Empty
accepted transitions advance its identity without allocating a milestone
sequence. Duplicate or malformed appends fail atomically. Queries bind both the
recipient and the exact current stamp, and hidden events cannot create holes in
recipient-local sequences or contribute to counts.

A restored journal validates capacity, contiguous sequences, revision/turn order
and the initial checkpoint boundary. The adapter must first validate its saved
session identity and typed event payload. Starting a journal from an existing
checkpoint explicitly records where observation began; it does not manufacture
earlier history. Timeline counts cover retained milestones, not unbounded totals.

## Durable runtime integration

The shared contract mapper validates the verified stamp, complete recipient set,
subject identifiers, owners, map bounds, future turns and journal ordering.
Removed units/cities need not exist in the current state. Typed events and stored
categories are engine-authored auxiliary facts, not a second canonical state;
online hosts must never restore a journal supplied by a player.

Local sessions retain a journal for every participant, including across actor
handoffs. Existing actor projections are shared; other participants use compact
observations containing visible identities and fog. History does not recalculate
HUD economy, action availability, threats or route forecasts. Both observation
forms use the same `RecipientDisclosure` policy. Planner simulations disable
journal recording and keep the live session's history unchanged.

Durable schema 3 includes journals in saves and replay rollover checkpoints.
Schema 2 remains readable with the current supported behavior, explicitly
starting a new history at its canonical checkpoint. Restore is transactional.
Replay verification checks journal continuity between retained segments; random seeks restore the selected
checkpoint before applying its commands. Canonical state, digest and behavior
fingerprint were unchanged by the history extension. Fortified recovery later
raised the supported behavior to 5; see `docs/engine-persistence.md`.

Client API 42 exposes recipient-owned history and timeline queries. Flutter
uses the same required activity capability for local, online and replay sessions.

## Stateless server storage

Host API 5 retains the API 4 requirement of a complete trusted journal collection with player, submit and
system commands. The host validates it against the locked canonical checkpoint,
captures disclosed historical subjects from its existing before/after views, and
uses the same append/retention policy as local sessions. Rejected commands leave
the journals unchanged. A wholly absent collection starts observation at the
current checkpoint; partial, repeated, stale or foreign collections fail.

Serverpod reads these journals only from recipient snapshot rows and persists
the updated auxiliary JSON in the same transaction as canonical state, event
offsets, replay records and command idempotency. The new nullable column is
`serverOnly`; command responses explicitly select their public fields and omit
the durable archive. No player request may supply an archive.

Replay batch continuations carry every journal alongside their server-only
canonical checkpoint. This preserves the original recording boundary and event
sequences across the 256-command batch limit. Only the selected recipient's
snapshot and observed command enter the public replay response. Host API 5 adds
an explicitly nullable own journal to trusted query requests. Serverpod supplies
only the authenticated recipient archive from the locked snapshot or verified
replay checkpoint; it never takes auxiliary history from client input.

Server validation: all 28 PostgreSQL integration tests and 115 server unit and
architecture tests pass, including command
idempotency, atomic replay-write rollback, timeout/resignation, batch replay and
server-only serialization checks. Both new Rust journal cases pass: stateless
continuation/rejected commands and corrupted/partial checkpoints. Server and SDK
analysis, all-target host/native Clippy, both architecture gates and diff checks
pass without increasing complexity budgets. Remaining Rust integration suites
continue in the overall migration gate.

Foundation validation: 32 projection tests, including 15 history cases covering
real combat/worker/production/diplomacy transitions, removed subjects, hidden
later metadata, recipient isolation, pagination, retention, empty transitions,
corrupted restoration, atomic rejection and sequence overflow.

Durability validation adds save/handoff, simulation isolation, third-participant
privacy, transactional corrupt-archive rejection and replay rollover/random-seek
coverage. Compact observations match full projections for all fixture recipients.
The current contract/mapping suites pass 105 tests; the updated local runtime
library passes 27 tests, including AI observation and sequential replay. Three
bounded-codec tests pass after the smaller auxiliary writer buffer change.
The outdated replay fixture's victory guidance was corrected without changing
its canonical digest. Runtime integration suites continue in the migration gate.
All-target Clippy and Rust architecture checks pass. The explicit allocation
review and two identical 294-workload reports are documented in
[`activity-history-performance.md`](activity-history-performance.md).

## Shared activity queries

Client API 42 adds `activityHistory` (required nullable category and exclusive
`beforeSequence`) and `activityTimeline`, both bound to `expectedRevision`.
Neither accepts an actor or archive. Local and online adapters call the same
contract-mapping query over `ActivityHistory`, preserving its 64-entry pages,
retention, starting revision and category counts. Stable errors distinguish
stale revisions and invalid cursors. Auxiliary reads do not enter the canonical
query/cache layer or mutate save/replay documents.

The SDK preserves immutable, typed historical subjects, entries and timeline
points. It rejects future revisions/turns, out-of-order sequences, mismatched
filters, invalid cursors, excessive page/retention bounds and unknown fields.
Four JSON fixtures are shared between the Rust contract and Dart parser suites.

Validation: 35 Rust client contract tests, 16 local/server query tests, 145 SDK
tests and 28 PostgreSQL integrations pass. The integration suite queries both
recipients and seeks replay history forward/backward without leaking later facts.
The schema-3 replay document checksum is updated after the prior durability
change; the canonical digest and behavior-4 identity are unchanged.

## Shared Flutter presentation

The application workflow reads pages on demand, binds them to the complete
recipient/stamp identity, merges exclusive older cursors and discards late
responses after close, handoff, AI, replay seek or session changes. Filters
reuse the same authoritative timeline. No timers poll while idle. Inspection
preserves pending research and suspends automatic turn navigation.

The virtualized log displays historical names, unit artwork, localized typed
facts and optional camera focus. Focusing a recorded coordinate preserves the
current selection and never dispatches a game command. The chart filters only
the supplied category counts; its geometry uses actual turns and the current
turn boundary. An expandable numerical list communicates values without color.
Removed entities are never looked up in the current map to reconstruct history.

Validation includes two native activity-port cases, mapper/identity and late
response tests, six languages at 200% text in four viewports, three reviewed
panel goldens, three reviewed replay goldens and Escape/B selection regressions.
The SDK now preserves seven previously generic milestone payloads without
changing the wire version or game behavior. Its complete suite passes 148 tests.
