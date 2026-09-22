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
Clippy and architecture checks pass. Transport and Flutter presentation follow
as a separate implementation stage.
