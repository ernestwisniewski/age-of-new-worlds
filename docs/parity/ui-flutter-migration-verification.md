# Flutter UI migration verification — 2026-09-27

This report covers five UI increments from `0acb6bd6` through `3dcffc0e` against the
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
| `1d69ff16` | One authoritative research forecast for every available/active option and its recommendation, with versioned native contracts. |
| `e0d4e617` | Search all production categories, retain browser preferences and inspect technology/resource requirements in context. |
| `b8bd0911` | Consistent popup section spacing, growing diplomacy dropdowns and stacked resource metrics for large text. |
| `47714ab3` | Native research selection waits for the current recipient's rendered catalog before scrolling. Native rerun remains outstanding. |
| `3fc58e09` | Readable popup section margins, separate artifact trade forms and opaque activity, empire and objective surfaces. |
| `3dcffc0e` | Fixed map confirmation/cancellation, wrapping worker choices and working keyboard traversal between the map, HUD and recovery controls. |

Global Enter selects a map target. To confirm a movement preview with the
keyboard, focus the Confirm control with Tab and activate it with Enter. Space
uses the primary turn action. Long press and the inspect input expose map
objects; repeated target selection does not silently issue a command.

Notification exposure pauses during hover, keyboard focus, hidden/blocked UI and
application inactivity. Important events require dismissal. Reconnect duplicates,
late responses and recipient changes are covered by regression tests. The initial
activity baseline suppresses a backlog when opening a session; the history retains
events omitted from the two-card presentation.

## Automated verification of the first three increments

`make flutter-client-check` passed through `df094959`: **2159 tests**, followed by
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

## Native macOS profile of the first three increments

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

## Fourth increment: research, production and popup spacing

Research options now carry the engine's nullable `turnsRemaining` forecast, used
by the catalog, graph, active summary and recommendations. The forecast includes
the capped stored-science transfer when selecting an available technology; active
progress already contains that transfer. Completion still requires a positive
science tick, so even progress covering a discounted cost needs at least one
turn. Zero science and locked/completed options have no estimate. The shared
calculation lives in Rust; no gameplay formula was added to Dart.

This is a versioned contract extension: **Client API 43 / Server Host API 7**.
Current contract fixtures and native identities were updated together. Missing,
non-positive and out-of-range estimates are rejected at the protocol boundary;
an explicit null is valid. Historical reports and performance baselines retain
the versions they measured. The existing Godot script client was already on an
older API and is not qualified by the Rust adapter compilation.

Production search covers localized names in all five catalog categories,
including future and completed entries. Search, sorting, expansion, scroll and
resource selection survive loading and detail inspection within the same city's
browser. Only presentation preferences are retained: prices, availability and
commands always use the latest projection. Resource choices preserve their value
identity when options reorder. Changing recipient, session, map or city resets
the private context.

Production requirements open the current recipient's technology or resource
inspection above the mounted browser. Returning restores keyboard/gamepad focus
and the previous product/search. These inspections issue no commands. Stale
research projections and context changes close the technology inspection.

Popup sections use the shared 4/8/12/16 px spacing tokens for headings, fields,
cards and scroll endings. This covers city, production, research, diplomacy,
workers and resources. At large text sizes, resource metrics stack their label
and value and diplomacy dropdown entries grow with their content. The visual
review accepted **42 images**: 41 changed references and one new Polish production
search reference at 390×844 with 200% text. Visual comparison remains separate
from command, stale-state and input tests.

### Fourth-increment automated verification

`make flutter-client-check` passed for the application changes through
`b8bd0911`: **2197 tests**, the separate
**2 geometry + 3 map-bundle tests**, asset checks, client-boundary negative
controls and the Dart architecture gate. The analyzer reported no issues.
`make engine-client-test server-native-test` also passed: **151 SDK tests**,
**10 native map tests** and **2 native server tests**, including identity checks.
These counts describe distinct runners; targeted reruns are not added to them.

An earlier full Flutter run found two outdated victory-popup image references
and one 30-second native research timeout. The two references were visually
reviewed and updated. The native research case passed a focused rerun and the
complete final run without increasing its timeout. A Clippy failure in the
research runtime test was fixed by extracting named scenario helpers; no lint
allowance or architecture threshold was raised.

The full Rust workspace gate is **incomplete**. Formatting, workspace Clippy with
`-D warnings` and compilation of all test artifacts passed. The first six test
suites passed (58 tests), but the `strength_gate` process remained at
`_dyld_start` for more than 16 minutes, before entering its test harness. A process
sample confirmed the loader wait; the stalled gate and unsuccessful helper
launches were stopped. This is not a passing workspace test result. The focused
research checks had passed earlier: forecast unit tests (8), research integration
(15), client contracts (36), local runtime/save/replay (2), server query parity
(16) and SDK forecast parsing (10). These are overlapping targeted checks.

The independent `make rust-doc` passed with warnings denied, and
`make engine-architecture-check` passed for all 17 crates, including negative
controls. The release adapter compilation also stalled before entry into its
build helpers; a sample of the `serde_json` helper showed `_dyld_start`.
It was stopped and is **not qualified** by this report.

### Fourth-increment native macOS qualification

- `inspect_map_native_test.dart`: **3 passed**, covering the native map adapter,
  production menu startup and isolated secure-storage persistence/removal.
- `turn_automation_native_test.dart`: **4 passed, 3 failed**. Sequential and
  simultaneous turns and their AI-setting changes passed. Both minimize/resume
  cases failed the focused-window prerequisite (`focused=false`,
  `lifecycle=null`); they do not establish a gameplay regression or a passing
  lifecycle result.
- The hotseat case failed because the catalog viewport was absent when the
  helper tried to scroll it. `47714ab3` adds a wait for matching recipient/stamp data and the
  actual viewport, using the existing 45-second bound and retaining command
  assertions. Formatting, focused analysis and the Dart architecture gate pass.
  **Its native rerun is outstanding.**
- The initial multi-file run could not establish a debug connection for turns
  and replay. A separate replay attempt stalled in Xcode's preparation shell,
  again sampled at `_dyld_start`; it was stopped before the replay test ran.

No timeout or safety setting was increased or disabled to obtain a pass. The
historical HUD profile above was not repeated for this increment. Full Rust
tests, release adapter compilation, native hotseat/replay and focused-window
lifecycle checks must be repeated in a working desktop environment.

## Fifth increment: fixed decisions and readable popup sections

The remaining popup families now share spacing between headings, facts, fields,
expanded details and scroll endings. Artifact trades have individually named
cards with 12 px field spacing and growing dropdown entries. Activity, empire
and objectives use opaque backgrounds to keep map controls from showing through
text. These changes are recorded in `3fc58e09`; `3dcffc0e` also stacks city
conquest choices vertically in narrow or large-text layouts.

Movement, combat, founding and worker-improvement confirmation controls now live
outside the selection detail scroll. Cancel sits beside the disclosure control
in the fixed header; both actions remain reachable after collapsing details.
Confirmation uses the feature's existing guard and payload. The dock's identity
resets an in-progress pointer gesture when the acting unit or map target changes.
Pending commands disable both confirm and cancel; read-only inspection exposes
no writable footer and retains its inline control for closing worker inspection.
An available worker choice still requires explicit preview
and confirmation, and its complete name remains visible after collapse.

At more than 150% text scaling, the dock can use the available height minus the
existing map reserve (160 logical px, or 128 in short landscape). Controls retain their
48 px touch targets and full wrapping labels. The detail viewport yields space
first. Worker improvement choices use wrapping, selectable native buttons;
the original single-line chips faded long names at 200% text.

The keyboard regression also exposed Flame's extra focus stop: after entering
its internal GameWidget focus, Tab was swallowed, and the empty renderer scope
could also trap traversal. The renderer subtree is excluded from focus. Its
Flutter recovery panel explicitly attaches to the AoNW viewport focus, retaining
Tab and Enter for Retry. Map shortcuts run only while the viewport has primary
focus. Ordinary HUD regions let Tab leave for the parent scope; panel, popup
and modal regions keep their closed traversal loop.

The founding scenario keeps a running Flame loop for its dashed border animation.
Its regression tests therefore wait for the actual ready projection, completed
scroll and command result, rather than waiting for the whole game to become idle.
No timeout was increased to obtain those results.

The final `make flutter-client-check` passed through `3dcffc0e`: **2242 tests**,
followed by the separate **2 geometry + 3 map-bundle tests**, packaged asset
checks, client boundary negative controls and the Dart architecture gate.
Formatting checked **1269 files without changes**; the analyzer reported no
issues and `git diff --check` was clean. The first gate exposed additional
complexity in keyboard handling and a long worker test. Extracting the pan-key
handler and the worker-choice finder restored the existing budgets; no threshold
was increased. The final run includes the read-only worker-close regression.

Regression coverage includes real Tab/Enter and simulated gamepad activation,
Retry after renderer failure, stale pointer gestures, pending command deduplication,
cancel preserving the acting unit, collapsed details and scrolling. Construction
scenarios cover 320×568, 390×844 and 667×375 at 200% text. Combat layouts cover all
six locales at 200%; small-dock geometry tests load the actual application fonts.
**Fourteen visual references were inspected**: twelve updated popup references
and two new decision-dock references. The latter isolate the actual dock against
a static background; they are not native full-map screenshots.

The native host limitations recorded above still apply. A bounded 15-second
Rust test-harness launch probe remained blocked before the harness started and
was stopped. No new native performance or physical-device qualification is
claimed here; the profile above belongs to the first three increments.

## Remaining qualification and data work

- Physical touch/gamepad, prolonged play, the outstanding native integration
  scenarios and mobile performance remain to be qualified. Earlier device enumeration
  found macOS, Chrome and a wireless iPhone, but reported a phone communication
  error; no iPhone test or installation is claimed.
- Unlock inspection uses existing projected identity, artwork and authored
  descriptions. Global numerical effects and boost conditions need a catalog
  projection independent of city-specific production inspection.
- Worker feedback covers the current query coordinate; trade feedback marks
  disclosed offered cities, without inventing route legality or travel costs.
- Further layout consolidation remains in the plan. Movement, combat, founding
  and worker-improvement Confirm/Cancel are now outside the scrolling details.
  City-management actions retain their existing inline workflow.
- Notification exposure is a configurable host duration (8 seconds by default),
  without a new user-facing settings control in this increment.

The delivered commits are a verified migration increment, not completion of all
M0–M7 acceptance criteria in the plan.
