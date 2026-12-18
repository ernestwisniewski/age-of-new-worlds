# HUD warnings and victory priority

Client API 52 and server host API 16 carry economic and victory facts in
snapshots and replacement patches. Flutter chooses warnings, labels, icons,
tooltips and the compact victory objective. These choices send no game command.

| Concern | Rust responsibility | Flutter responsibility |
| --- | --- | --- |
| Treasury | Report the recipient's current treasury and net income per turn. | Choose a warning from the three-turn forecast and share it between the resource strip and its popup. |
| Strategic resources | Check the recipient's stockpile against the costs of unlocked units and return the missing resource kinds in canonical order. | Validate that kinds are ordered and unique, then display the shortages and inventory details. |
| Victory | Report rules, public scores, territorial progress, remaining turns, disclosed objectives and the recipient's own cultural progress. Resolve the match. | Select the goal, leader and warnings for the compact HUD and detailed panels using [one victory summary](victory-guidance.md). |

## Treasury

The [Flutter economy view](../../clients/aonw_flutter/lib/features/map/read_model/player_economy_view.dart)
shows a negative balance immediately, even when income is positive. For a
nonnegative balance it warns only if three more turns at the current rate would
leave the treasury below zero. The test `netPerTurn < -(treasury ~/ 3)` avoids
overflow at the signed 64-bit limits. A treasury of 30 losing 10 per turn
reaches zero without a warning. A treasury of 29 at the same rate triggers one.

The [resource strip](../../clients/aonw_flutter/lib/features/resources/presentation/resource_strip.dart)
and [economy details](../../clients/aonw_flutter/lib/features/resources/presentation/resource_economy_details.dart)
read the same result. [Resource status tests](../../clients/aonw_flutter/test/features/resources/presentation/resource_status_test.dart)
cover numeric boundaries, scrolling and localized warnings.
[Resource goldens](../../clients/aonw_flutter/test/features/resources/presentation/resource_golden_test.dart)
cover the layout.

## Strategic resources

The [shortage calculation](../../engine/crates/aonw_engine/src/economy/shortage.rs)
uses the recipient's research and stockpile. If any authored cost option is
affordable, that unit adds no shortages. Otherwise the first option supplies
the missing kinds. Existing city reservations stay committed. A production
change requires a separate city quote. Locked units and rival research cannot
contribute to this list.

[Engine tests](../../engine/crates/aonw_engine/tests/economy/warnings.rs)
exercise the rule. [Flutter validation tests](../../clients/aonw_flutter/test/features/map/infrastructure/hud_status_validation_test.dart)
check ordering and duplicates. [Panel tests](../../clients/aonw_flutter/test/features/resources/presentation/strategic_resource_panel_test.dart)
cover the detailed inventory.

## Compatibility and prior evidence

Client API 28 introduced `economy.forecast.treasuryWarning` and `victory.status`.
The [API 28 performance review](hud-status-performance.md) records that earlier
payload. Its byte counts and allocation limits apply to that version.
The [reference catalog](reference-catalog.md) pins the archived Flutter sources
and screen captures used for visual comparisons.

Current responses omit both fields. The [historical receipt encoder](../../engine/crates/aonw_local_runtime/src/persistence/legacy/economy.rs)
reconstructs the old treasury label only when checking earlier replay hashes.
The [server adapter](../../server/lib/src/game/service/stored_recipient_projection.dart)
converts supported stored responses before delivery. [Compatibility tests](../../server/test/game/stored_recipient_projection_test.dart)
cover both current and historical documents.
