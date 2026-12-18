# Diplomacy presentation field map

Reference revision: `flame_4x` `c6473641e57eb4337218234669c361db01c45d6e`.
The reference contact modal contains overview, relation history, conversation,
proposals and resource offers. Current command semantics remain authoritative
in Rust even where the reference client used local rules.

| Interface field | Authoritative source | Client responsibility |
| --- | --- | --- |
| Contact identity | Disclosed participant roster joined by counterpart ID | Name, portrait, country color |
| Effective status, score, expiry and last change | Recipient diplomacy projection | Localized labels and dates |
| Relation chart and change entries | `GameEngine::diplomacy_history` | Draw supplied score points in engine order |
| Current score with no recorded changes | Effective canonical relation | Display current score without inventing a timeline |
| Previous history pages | Pair-local exclusive ordinal and expected revision | Request earlier pages and discard stale responses |
| Proposals, messages, answers and promises | Bilateral recipient projection | Filter the selected conversation and submit typed commands |
| Active resource agreements | Bilateral recipient projection | Format terms and preserve chosen contact |
| Trade legality, payments and durations | Rust command validation | Collect explicit player intent |

The history query first validates revision and match recipient, then requires a
known contact. Its binary searches select only that canonical player pair. Pages
contain at most 128 points in canonical turn/source order, and cursors count only
entries for that pair. Multiple changes in one turn retain their order. No source
identifier, unrelated player pair or global history count crosses this boundary.
The effective current score is independent of the last audit point, preserving
restored relations that have no history. Future-turn evidence, invalid cursors,
self-targets, unknown contacts and foreign recipients are rejected. The query is
read-only and has no active-turn requirement, so it can serve replay inspection.

Core validation: 19 diplomacy tests, including 260-point pagination, reverse
recipient symmetry, same-turn ordering, unrelated histories, empty history,
stale revisions, invalid recipients/cursors and future evidence; all-target
engine Clippy passes. Client API 38 exposes the same query through both runtimes and the typed Dart SDK.
The cache distinguishes contact, revision, latest page and explicit cursor (including
invalid maximum integers), and is cleared by a Hotseat recipient handoff.

Transport validation: 29 strict contract tests and 11 authenticated query tests pass,
including local/server parity for successes and rejections, same-revision recipient
handoff, invalidation after a command and unchanged save/replay exports. Workspace
all-target Clippy and engine architecture pass. The SDK suite has 126 tests.

Two structural performance reports agree across 279 workloads. All 273 existing
numeric budgets and minimum sample counts are preserved; 85 JSON signatures change
with the API envelope. Six new cold/cached cases cover 0, 128 and 4096 canonical
entries. Full pages at 128 and 4096 entries both return 7385 bytes and allocate
21680 bytes cold / 16704 cached (20 samples each): history growth does not enlarge
a page. Empty pages return 474 bytes. All eight negative gate controls pass.
Flutter contact presentation is being implemented separately.

The shared Flutter session now requires history support. Its mapper validates
recipient contact, current score/turn, every stamp component and page continuity.
The read workflow keeps command state separate, preserves selection/research,
joins pages without reordering same-turn entries, retains earlier pages on retry,
and discards late responses after close, supersession, handoff or revision change.
The transport adapter is composed as a dedicated diplomacy capability.

The contact selector scopes relation details, chart, proposals, messages and
agreements to the selected participant. Losing a contact disables the existing
draft instead of retargeting it. The chart renders only supplied score evidence;
empty histories do not invent points. Earlier pages load explicitly, with no
polling. Changes have textual accessible equivalents and localized reasons in
all six languages. Read-only replay inspection cannot issue commands.

Flutter validation: 1743 full-suite tests pass, including native recipient history,
page correlation, malformed stamps/cursors, contact switching and idle behavior.
Six languages at 200% and three inspected phone/tablet/desktop goldens pass.
Analyzer and architecture budgets pass without new debt. Incoming notification
popups and the remaining migration QA are separate follow-up stages.

Client API 39 adds required `awaitingResponse` to each recipient message. The
same domain predicate guards responses and supplies this projection: an
unanswered message is available strictly before its expiry turn. Flutter does
not recalculate that rule. The canonical document, behavior version and replay
fingerprint are unchanged. Missing flags and answered/awaiting contradictions
are rejected by the strict adapters.

Incoming proposals and messages use the same typed replies as the contact
panel. A separate footer groups these actions with the option to answer later.
The [notice dialog](../../clients/aonw_flutter/lib/features/diplomacy/presentation/diplomacy_notice_dialog.dart)
shows a player-colored emblem, heading and request details. First contact uses
the localized country and leader names for 24 countries. The six locales also
include the archived captions for ten message topics.

The first-contact checkbox hides later encounters for that recipient, map
and ruleset within the current session. A hotseat handoff keeps the choice
private to each player. A new session or rewind clears it. Requests and
other events remain visible. The [archive checks](m2-visuals.md#diplomacy-and-match-results)
cover first contact, a truce proposal and a request to avoid escalation.

Players can minimize, restore or acknowledge a notice locally without answering
a request. Only notices in the current projection stay in the queue. Failed commands keep the request
available; pending commands disable dismissal. Recipient/session changes and
rewinds reset acknowledgements. Handoff, terminal outcome, production, disabled
interaction and disconnected states cover the inbox; replay never opens it.
The popup excludes underlying focus, semantics and tooltips and captures gamepad
input before map navigation or automatic turn advancement.

Validation: 7 domain, 2 projection, 20 engine diplomacy and 29 contract tests pass;
the added strict missing-field regression also passes. Workspace all-target
Clippy, Rust/Dart architecture and dependency boundaries pass. Two reports agree
on all 279 structural workloads. Only 91 JSON result signatures change; all
numeric ceilings and minimum samples remain unchanged. Eight negative gate
controls pass. The 60 focused Flutter tests include Escape/B, command rejection,
recipient/handoff boundaries and six languages at 200%; three new popup goldens
were inspected. The next section covers passive notifications.

Full Flutter regression: 1758 tests pass; analyzer reports no issues.

Passive notices now retain typed proposal answers/expiry, message answers,
broken promises and relation transitions from Rust's existing recipient event
stream. The SDK keeps their payload instead of reducing them to event kinds.
A newly added contact in an accepted recipient projection produces a contact
announcement; this does not discover or change contacts. Resync/open begins an
empty presentation journal. Direct commands and observed AI/replay frames use
the same adapter, with continuity, bilateral-recipient and known-contact checks.

The journal retains at most 64 presentation facts. Stable revision/event keys
prevent duplicate acknowledgement, and independent lazy frame traversals do not
share mutable history. Displayed dates describe when the recipient received a
fact, since the event contract does not carry a historical event-turn field.
The existing inbox presents these facts and incoming requests with the same
focus, handoff, input and read-only guards. No reply, score, expiry or relation
is inferred by Flutter.

Validation: 129 SDK tests, 59 focused event/popup/native/frame tests, six languages
at 200% for all six fact variants, and three inspected passive-popup goldens.
Architecture budgets remain unchanged. The recipient/native test also checks the
actual Rust proposal-answer payload, while independent observed traversals
preserve event order and reset on a fresh projection.

Full Flutter regression: 1772 tests pass; analyzer and architecture gate pass
without new debt. This stage changes neither the wire schema/API version nor
engine mechanics, behavior fingerprint, canonical persistence or performance
budgets.
