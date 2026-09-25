# Flutter/engine migration verification

Review date: 2026-09-27. Client API 42, Server Host API 6, behavior 4. The work
stays on `main`; no Godot client implementation is changed. This report separates
completed implementation from reference/device qualification still requiring
evidence. It does not certify the entire M0/M9 release checklist as complete.

## Authority and implementation

[UI authority](ui-authority-map.md) maps all required field families to Rust,
server application policies or client presentation. [Renderer and input
accounting](final-renderer-input-audit.md) covers every source layer and the
shared map/HUD interaction families. All session kinds use the same surfaces;
local and server commands/queries call the same Rust policies, and replay is
read-only. Public/private invitations and quickplay, timeout preparation,
recipient history, portable online references and bounded verified replay
checkpoints complete the remaining application flows.

The final archive regression uncovered a presentation defect: a replay with no
save compared two absent export IDs as equal. It showed a permanent export
spinner and described the absent save as incompatible. The card now distinguishes
replay-only entries, and its action composition no longer uses forced null
assertions. A regression opens such a replay and checks the idle state.

## Automated and native evidence

| Check | Result / reproducible entry point |
| --- | --- |
| Flutter unit/widget/native-adapter suites | 2028 PASS; `flutter test --no-pub --timeout 5m` from `clients/aonw_flutter` |
| Shared engine SDK | 148 PASS; `dart test` from `packages/aonw_engine_client` |
| Generated server SDK | Protocol smoke PASS and analyzer clean; `packages/aonw_server_client` |
| Flutter analysis | No issues; `flutter analyze --no-pub` |
| Release application | macOS release build PASS, 157.2 MB; `flutter build macos --release --no-pub` |
| Formatting and map assets | Configured Dart format gates and packaged map bundle check PASS; generated Serverpod files retain generator-owned formatting |
| Dart architecture | No added debt: 0 oversized files, 1 declaration, 15 long callables, 1 nested callable, 31 cyclomatic and 9 cognitive debts |
| Dependency boundaries | Positive and negative controls PASS; `tool/check_client_dependencies.sh`, `tool/test_client_boundaries.sh` |
| Rust architecture | 17 crates, 10 pure, exactly 4 reviewed unsafe files; all eight negative controls PASS |
| Rust workspace gate | `make engine-check` PASS on Linux ARM64: 836 tests, 0 failed, 0 ignored; formatting, Clippy, documentation, release native libraries and architecture controls PASS |
| Engine structural performance | 300/300 workloads PASS and eight negative controls; unchanged signatures, allocation/work limits and minimum sample counts; [raw report](final-engine-performance.json) |
| PostgreSQL/server | 36 integration and 118 unit tests PASS, including admission concurrency, timeout, archive authorization, tamper rejection and long replay caching |
| Public HTTP journeys | Generated SDK and Flutter transport PASS; `tool/run_server_integration.sh public-client` creates an isolated database/server and removes its own resources |
| HTTP gameplay | Research, movement, combat, city founding/management, both submits, token rotation/reconnect, resync, archive reference and active replay |
| Native automation | Five macOS scenarios PASS: both Single turn modes, both AI profile transitions and two-way private Hotseat handoff |
| Native replay | Shared replay HUD journey PASS; `integration_test/replay_hud_native_test.dart` |
| Native full HUD profile | Two scenarios PASS with the existing 16.667 ms / 192 MiB budgets; [raw report](final-full-hud-performance.json) |

The complete Rust gate passed, including release-library compilation and the
architecture negative controls. Linux uses the exact Rust 1.97.1 Bookworm image
pinned in `server/Dockerfile`, a read-only repository mount, four compiler jobs
and no debug symbols/incremental build artifacts. Assertions and test selection
are unchanged. The macOS attempt stalled repeatedly in `_dyld_start` before test
entry and was stopped after the Linux gate completed; that duplicate is not
counted as a completed native Rust run. No security settings or test preconditions
were changed. Native Flutter, FFI, replay, gameplay and performance evidence is
recorded separately above.

The full HUD profile uses a 40×30 map with fog, 120 units, 40 cities, 120 roads
and 120 improvements. Frame p99 raster time is 2.954 ms (2.564 ms during hover),
RSS growth is 101,728,256 bytes, and idle effect updates remain zero. Four combat
effects stay within the unchanged memory budget. Hover checks retain scene/cache
identity. Timings describe this host, not mobile hardware.

Settings add 24 six-language/200%/high-contrast cases across four sizes and nine
reviewed full-screen images. Local archives add 24 six-language/200% cases and
three reviewed images. Existing suites cover the menu, setup, lobby, map, replay
and each populated panel. Golden timestamps use local fixture time to avoid
timezone-dependent images. [Reference captures](reference-catalog.md) now include
45 source renderer/HUD images and 12 setup/lobby images, from 39 and 12 passing
source scenarios. They include populated worker/combat/diplomacy/activity panels,
technology tree, handoff, terminal match and paired fog/camera states. The capture
boundary includes modal routes and waits for their transitions.

## Open qualification evidence

- Physical gamepad input, disconnect/reconnect and focus restoration still need
  a connected controller. Normalized input tests cover routing and held-button
  guards but cannot establish hardware compatibility.
- Two macOS minimize/resume scenarios reached an unavailable focus precondition
  (`focused=false`, lifecycle unavailable). Rerun `turn_automation_native_test.dart`
  with `--name 'resumes native'` on an unlocked interactive desktop. The five
  gameplay scenarios above passed separately; the focus precondition is retained.
- Native source desktop/phone/tablet comparisons and recordings remain open.
  Widget images and paired state snapshots establish viewport layout. They must
  not be relabeled as native, continuous-animation or production-save evidence.

These limitations leave M0 reference qualification and the physical-device part
of M9 open. They do not require moving game rules back into the client.
