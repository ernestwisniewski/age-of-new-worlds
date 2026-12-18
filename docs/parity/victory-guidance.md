# Victory progress and Flutter guidance

## Recipient data

The [Rust victory calculation](../../engine/crates/aonw_engine/src/outcome/victory_progress.rs)
provides the rules, score countdown, public scores and territorial progress
for active participants. [Recipient isolation tests](../../engine/crates/aonw_engine/tests/outcome/victory_progress.rs)
check that cultural progress includes only the recipient's own collection and hold. An unseen map objective can remain unknown while
its controller's aggregate territorial progress is public. Flutter never
infers control of an individual site from those totals.

In client API 51 each entry in `victory.domination` includes the controlled
and total passable hex counts, consecutive hold turns and two exact facts.

| Field | Meaning |
| --- | --- |
| `missingControlHexes` | Additional passable hexes needed to meet the configured percentage, with a minimum of zero. |
| `targetProgressPercent` | Whole percentage points of the configured target already reached, rounded down and capped at 100. |

Rust uses the same decimal comparison as settlement. With 54 of 100 hexes and
a target of 60%, progress is 90% and six hexes are missing. At a target of
60.00000000000000001%, progress is 89% and seven are missing. On a map with
no passable hexes both fields are zero and Flutter skips territorial guidance.

## Choosing the objective

The [Flutter mapper](../../clients/aonw_flutter/lib/features/map/infrastructure/player_victory_view_mapper.dart)
passes enabled conditions and the current recipient to [victorySummary](../../clients/aonw_flutter/lib/features/map/application/victory_summary.dart).
The resource strip, objectives panel and victory popup share this selection.

1. With five or fewer score turns left, show the countdown. A tied high score has no single leader.
2. Prefer the recipient's cultural progress once they have stored an artifact. If a territorial leader has reached the threshold, culture takes priority only for a complete collection with a strictly shorter remaining hold.
3. Otherwise show domination when eligible. Order leaders by controlled passable hexes, then hold turns, both descending, then player ID ascending. The goal uses the recipient's own shortfall or remaining hold. A recipient without an active entry has no territorial goal.
4. Fall back to the score deadline, then conquest when enabled, then no goal. Conquest has no estimated opponent count.

An active cultural hold triggers a warning. Remaining holds stop at zero.
The ready label means the displayed requirement has been met. Rust still
determines the winner.

## Rival territorial warnings

Flutter considers the highest-ranked eligible rival independently of the
selected goal. Below the threshold the full hold duration still applies.

| Situation | Warning |
| --- | --- |
| Below target, hold requirement of one or two turns, progress at least 90% | Approaching |
| Below target, hold requirement of three turns, progress at least 95% | Approaching |
| At target with at most one turn left | Imminent |
| At target with more than one turn left and a hold requirement of at most three turns | Holding |
| All other cases | None |

These categories follow the [archived Flutter reference](reference-catalog.md).
The [shared guidance card](../../clients/aonw_flutter/lib/features/objectives/presentation/victory_guidance_card.dart)
localizes counts and uses a fallback for unknown player names.

## Verification and compatibility

- [Exact threshold tests](../../engine/crates/aonw_engine/src/outcome/victory_progress/tests.rs) check fractional targets, empty maps and maximum-size counters. [Runtime tests](../../engine/crates/aonw_local_runtime/tests/turn_kernel_runtime/objective.rs) cover disclosure, patches, save and replay.
- [SDK tests](../../packages/aonw_engine_client/test/protocol_victory_guidance_test.dart) reject malformed progress. [Flutter policy tests](../../clients/aonw_flutter/test/features/map/infrastructure/victory_guidance_mapper_cases.dart) exercise priority, ties, warning boundaries and disabled conditions.
- [Widget tests](../../clients/aonw_flutter/test/features/objectives/presentation/victory_guidance_test.dart) cover both panels, six languages and 200% text. [Golden tests](../../clients/aonw_flutter/test/features/objectives/presentation/victory_guidance_golden_tests.dart) cover phone, tablet and desktop layouts.

Client API 40 supplied `victory.guidance` alongside `victory.status`. The
[API 40 performance review](victory-guidance-performance.md) documents that
earlier representation. Current snapshots and patches omit both fields.
[Historical receipt verification](../../engine/crates/aonw_local_runtime/src/persistence/legacy/mod.rs)
reconstructs the earlier fields and ordering for untagged behavior-5 hashes.
[Legacy victory tests](../../engine/crates/aonw_local_runtime/src/persistence/legacy/victory/tests.rs)
protect that encoding. The [stored-response adapter](../../server/lib/src/game/service/stored_recipient_victory.dart)
validates and removes obsolete fields when upgrading supported server records.
