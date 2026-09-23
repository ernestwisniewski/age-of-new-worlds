# Authoritative victory guidance

The reference HUD derives its next goal, remaining control and rival pressure
from client-owned world state. AoNW instead extends `VictoryProgress` in Rust.
`guidance(actor)` uses the existing compact condition priority, domination leader,
exact threshold comparison and critical-warning policy. It does not change
victory resolution or persist presentation state.

The recipient receives a goal and remaining count: controlled passable hexes,
distinct stored artifact types, consecutive hold turns, or public score turns.
Conquest has no invented opponent estimate. Ready means that the selected
threshold and hold requirement are satisfied, not a predicted winner. Rival
territorial pressure is independent of the recipient's current goal and uses
approaching, holding and imminent categories. Foreign cultural collections and
private economic state are absent from the input policy.

Missing control uses a bounded integer lower-bound search with the same exact
`RuleNumber` comparison as settlement. A decimal threshold just above 60% cannot
be rounded down to 60%. Stale hold counters below threshold do not reduce the
required consecutive duration; overheld counters saturate at zero remaining.
No mutation, floating-point comparison or allocation is needed for guidance.

Core validation: ten guidance/status unit tests, including fractional boundaries,
three-cell and maximum-u32 maps, disabled conditions, missing active progress,
score deadline priority, independent own culture/rival territory, deterministic
ties, and exact agreement with compact warning categories. Engine all-target
Clippy and architecture checks pass.

Client API 40 requires `victory.guidance` in snapshots and non-null victory
patches. The shared projection and DTO mapper carry the engine goal, remaining
count and optional public domination threat through local, server, AI and replay
observations. Save/replay behavior 4 and the canonical fingerprint are unchanged.
The strict SDK rejects missing/unknown fields, unsupported goals and contradictory
counts. The Flutter adapter verifies participant disclosure and recipient scope;
it copies all counts without deriving them again from HUD totals.

One `VictoryGuidanceCard` formats the same read model in strategic objectives and
the victory resource popup. Both panels retain their existing input handling.
All eight goals and three threat categories are localized in six languages and
checked at 200% text. Unknown display names use a localized fallback, never a raw
private identifier. Three reviewed phone/tablet/desktop images cover both panels.
The review also replaced a missing conquest checkmark glyph with localized text.

Runtime coverage verifies the recipient's hold goal, a rival's public territorial
threat while its objective remains hidden, matching patches, and unchanged
save/replay. The local/server command parity suite compares the whole projection.
See [the performance review](victory-guidance-performance.md) for the separately
reviewed byte cost of the new projection fields.
