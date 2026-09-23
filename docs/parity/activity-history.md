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

## Implementation status

The shared projection, bounded journal, pagination, timeline and restoration
invariants are implemented in Rust. Runtime persistence, server transaction
storage, the versioned client transport and Flutter history/timeline panels are
the next stages. No existing command path or save/replay schema uses this model
yet; Client API 41 and engine behavior 4 are unchanged. Existing performance
ceilings remain intact; integration must measure the cost of recording recipients.

Foundation validation: all 32 projection tests pass, including 15 new history
cases exercising real combat/worker/production/diplomacy transitions, removed
subjects, hidden later metadata, recipient isolation, page continuity, retention,
empty transitions, corrupted restoration, atomic rejection and sequence overflow.
Projection Clippy with warnings denied and the engine architecture gate pass.
