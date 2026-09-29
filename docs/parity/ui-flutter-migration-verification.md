# Flutter UI migration verification — 2026-09-27

This report covers the UI work from `0acb6bd6` through `df094959` against the
legacy reference `flame_4x` at `c6473641`. The user requested selective behavioral
migration and a consistent historical UI rather than a visual copy. The detailed
Polish plan is kept at the user-selected `.codex/ui-flutter-plan.md`, outside Git.

## Delivered increments

| Commit | Behavior |
| --- | --- |
| `bef00819` | Primary turn action opens the next required decision; exact terrain and map-object inspection preserves the acting unit. |
| `8f148807` | Shared accessible buttons and production cost/forecast metrics. |
| `efdfdd15` | Research navigation survives projection refreshes; shared illustrated technology cards. |
| `56d060ad` | Typed, disclosed map feedback with current-target/stamp guards; absence from reachable tiles does not imply a blocked route. |
| `858e2aa5` | Adaptive bottom dock, unified native/custom control styles, dependency paths and centering in research, selective existing ornaments, high-contrast surfaces and clearer city names. |
| `88204013` | One production row per unit with explicit resource selection; open menus retain resource identity across reordered/removed query options. |
| `22d3745e` | All disclosed units in a stack can be inspected; actionable, bounded notifications use recipient-safe activity history. Input help matches the actual keyboard contract in all six locales. |
| `df094959` | All five research unlock kinds can be inspected without a city; returning preserves scroll, keyboard focus and gamepad selection. |

Global Enter selects a map target. To confirm a movement preview with the
keyboard, focus the Confirm control with Tab and activate it with Enter. Space
uses the primary turn action. Long press and the inspect input expose map
objects; repeated target selection does not silently issue a command.

Notification exposure pauses during hover, keyboard focus, hidden/blocked UI and
application inactivity. Important events require dismissal. Reconnect duplicates,
late responses and recipient changes are covered by regression tests. The initial
activity baseline suppresses a backlog when opening a session; the history retains
events omitted from the two-card presentation.

## Automated verification

`make flutter-client-check` passed on the final code: **2159 tests**, followed by
the separate **2 geometry + 3 map-bundle tests**, packaged asset checks, client
boundary negative controls and the Dart architecture gate. Formatting checked
1245 files without changes; the analyzer reported no issues.
The final `make architecture-check` also passed, including the policy for all
17 Rust crates and its negative controls. `git diff --check` was clean.

Targeted verification also passed for production (105 tests, plus the final 11 variant
tests including open-menu races), activity/HUD integration (77 tests), research
and its illustration catalog (64 tests), and the final notification lifecycle/map
guard regressions (16 tests). These overlapping counts are not an aggregate total.

The analyzer reports no issues. Architecture thresholds were not increased. The
Dart gate retains 0 oversized files, 1 oversized declaration, 15 long callables,
1 deeply nested callable, 31 cyclomatic debts and 9 cognitive debts. Inspection
adapters are grouped separately from gameplay command forwarding; event priority
is a declarative presentation policy rather than a large branch expression.

The first two packages of the migration passed their complete Flutter gates
with 2061 and 2099 tests respectively, followed by the separate 2 geometry and
3 map-bundle tests. The corresponding architecture gates, including Rust negative
controls, also passed. Rust/SDK gameplay rules were not changed by these UI steps.

Visual references were inspected before acceptance: 19 production/research
goldens in the first package and 131 in the second. The third adds seven goldens
(two unit variants, two notifications, one unit stack, two unlock inspections)
and updates three research layouts. Phone, tablet, desktop, low landscape,
200% text, six research locales, keyboard and simulated gamepad paths are covered.
Golden comparison alone is not proof of gameplay correctness.

## Native macOS profile

`make flutter-client-full-hud-performance-check` passed in **profile mode** on
macOS 15.7.7 (24G720), with a 40×30 production `MapScreen`, fog, complete HUD,
120 units, 40 cities, 120 improvements and 120 roads. The test also exercises
combat feedback and checks that hover does not rewrite the scene or tile cache.
The process exited successfully and supplied the
[recorded frame measurements](ui-flutter-full-hud-profile-2026-09-27.json).

| Measurement | Steady scene | Hover |
| --- | ---: | ---: |
| Build p99 | 0.695 ms | 0.828 ms |
| Raster p99 | 2.948 ms | 3.096 ms |
| Missed 16.667 ms build/raster budgets | 0 / 0 | 0 / 0 |

Resident-memory growth was 84,508,672 bytes (about 80.6 MiB), below the 192 MiB
scenario budget. Idle effect updates remained zero. This is a single desktop
profile for the supplied workload, not a hardware-independent performance claim.

## Remaining qualification and data work

- Physical touch/gamepad, prolonged play, all native platform integration
  scenarios and mobile performance remain to be qualified. Device enumeration
  found macOS, Chrome and a wireless iPhone, but reported a phone communication
  error; no iPhone test or installation is claimed.
- Research ETA is displayed only where the engine supplies it. Complete option
  and active-research forecasts require a Rust/SDK contract extension and an
  explicit stored-science/overflow policy. No Dart gameplay formula was added.
- Unlock inspection uses existing projected identity, artwork and authored
  descriptions. Global numerical effects and boost conditions need a catalog
  projection independent of city-specific production inspection.
- Worker feedback covers the current query coordinate; trade feedback marks
  disclosed offered cities, without inventing route legality or travel costs.
- Production-wide search, deeper links from requirements, and further layout
  consolidation remain in the plan. Confirm/Cancel are accessible in the
  scrolling context; the primary turn CTA stays outside that scroll.
- Notification exposure is a configurable host duration (8 seconds by default),
  without a new user-facing settings control in this increment.

The delivered commits are a verified migration increment, not completion of all
M0–M7 acceptance criteria in the plan.
