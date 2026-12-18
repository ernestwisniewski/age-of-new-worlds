# ADR 0016 · Recipient queries and client decisions

| Status | Date | Implementation |
| --- | --- | --- |
| Accepted | 2026-12-18 | Implemented |

This decision extends [ADR 0015](0015-unit-order-priority.md). It supersedes
[ADR 0014](0014-shared-gameplay-read-models.md) for the policy that decides
when to offer the end of a turn. Command validation and local turn continuation
remain engine responsibilities.

## Decision

Rust computes legal territory, lifecycle eligibility, manual work and
strategic scores. Each recipient sees only the facts they can use. Flutter
chooses the interaction, display order, wording, layout and number of cards.
Serverpod authenticates the recipient and transports the query. The same
Rust implementation answers local and online requests.

| Query or field | Rust | Flutter |
| --- | --- | --- |
| City founding | Validate the proposed territory, apply one optional change, prune disconnected fields and report whether the actor can schedule construction. | Keep one immutable preview. Show the archive's count, flag and cancel controls. Only confirmation submits a command. |
| Pending turn actions | Return the full work set, a positive base attack flag and contact with a foreign unit within visible sight. | Group combat units first, then workers and settlers, then other units. Prefer visible contact within a group, preserve ties, then visit cities and research. |
| Turn lifecycle | Report whether the actor has an active turn and can act. Validate each submitted command independently. | Keep an unfinished selection open. An undoable skip allows the end-turn control. Automatic play checks the complete work set. |
| Research | Score every available technology and return its contributions, estimate and authored position. | Select and sort the three cards using [the archived tie rules](../parity/research-recommendations.md). |

## Compatibility

Client API 50 and server host API 14 require matching SDK and native builds.
A query cache key includes the state identity, founder, explicit selection and
proposed toggle. Two previews can refer to the same revision. Omitting a draft
restores the saved selection. An explicitly empty draft starts with no fields.

The complete command journal, canonical save schema and behavior fingerprint
remain unchanged. Earlier behavior-5 replays may contain an imported selection
that suppressed the end-turn control. For those receipts alone, verification
can reconstruct the former lifecycle patch and compare the entire recorded
result. A modified hash or acceptance flag still fails verification.
