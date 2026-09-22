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
engine Clippy passes. Transport and Flutter presentation are the next stages.
