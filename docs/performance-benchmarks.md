# Performance checks

Run commands from the repository root. Start with the check that measures
the part of the game you changed.

| Question | Command | Environment |
| --- | --- | --- |
| Did the engine do more work or send more bytes? | `make engine-performance-check` | Any supported development host |
| How long does one engine operation take? | `make engine-runtime-performance-check` | Pinned macOS arm64 host |
| Does the Flame renderer stay within budget? | `make flutter-client-performance-check` | Flutter profile build |
| Does the map with controls and overlays stay within budget? | `make flutter-client-full-hud-performance-check` | Flutter profile build |
| How does the browser handle pan and zoom? | [Map profiling](web.md#map-profiling) | Same browser, device and viewport across runs |

## Engine

The [portable baseline](../engine/quality/performance_baseline.json) covers the
workload list, output signatures, sample minimums, allocations, payload sizes
and work counters. `make engine-quality-check` includes this check. Use
`make engine-performance-report` to investigate a difference or
`make engine-benchmark` to explore a workload. Shared-host timings are diagnostic.

The [runtime policy](../engine/quality/runtime_performance_policy.json) sets
the device, OS, toolchain, sample count and numerical limits for nine workloads.
It looks up each expected signature by `runtime/<workload>/<tiles>/<units>`
in the portable baseline. `make engine-runtime-performance-policy-test`
checks that both files agree on the toolchain and that each selected workload
exists with a compatible sample minimum. It runs in portable CI without
requiring the reference Mac.

The runtime benchmark performs three warm-ups and 20 timed operations.
Setup and validation run outside the timed interval. The benchmark checks
that allocations, payload size and signature stay constant across all 20
samples. Direct command signatures include only one byte of the state
digest. Review the resulting states as well as the signatures when changing
a command. See the [December comparison](performance-macos-2026-12-23.md#review-of-the-nine-runtime-signatures).

Use `make engine-runtime-performance-report` for local diagnosis. The default
output is `/tmp/aonw-engine-runtime-performance.json`. Set
`ENGINE_RUNTIME_PERFORMANCE_REPORT_PATH` to retain separate runs.
The report includes the budget and baseline review dates, all differences
and any probe errors. Unavailable device fields are `null`. Only report mode
accepts saved CSV or environment inputs. Its status stays `diagnostic` even
when every measurement fits.

Run `make engine-runtime-performance-check` on the idle reference Mac.
It checks the host before running the live benchmark. A probe error,
incompatible host, missing workload, changed output or exceeded budget
fails the command. Only a successful exit with status `passed` satisfies
the runtime part of the release check.

When a signature changes, compare outputs first. A protocol version can change
JSON without affecting gameplay. A state change can affect replay or AI
fingerprints. Inspect allocation, payload and work changes independently.
Use `make engine-performance-snapshot` only to generate a candidate.
Review and explain each changed limit before accepting it.

## Flutter

Compare [device records](../clients/aonw_flutter/performance/) using the same
build mode and hardware. Measure build time, raster time and process memory
separately. A smaller decoded atlas can still leave total memory above budget.

- The [renderer test](../clients/aonw_flutter/integration_test/flame_gameplay_performance_test.dart)
  exercises sprites, routes, combat, production, clouds and camera movement.
- The [full HUD test](../clients/aonw_flutter/integration_test/full_hud_performance_test.dart)
  mounts the production map screen with a fixed player view, fog, controls
  and effects. Keep the exit menu available so the Profile build includes
  the same dialog path as the game. Hover should preserve cached geometry
  and unit identities. Combat must retain the original visibility boundaries.
  Closing the map must release its atlases.

Check `shaderFiltersSupported` in the Flame environment and the full HUD
report when comparing renderers. The HUD also records `fogMaskBuilds` after
the first sample. A value of zero calls for checking whether the map used
the fallback paths instead of the fog shader. The native zoom suite compares
projected pixels with picking at 1× and 2× after a viewport resize.

Keep the macOS window visible and focused. Each sample checks both
conditions before warm-up and after its last timed frame. Run the two
checks separately on an idle machine. Each of the 12 warm-up and 60 timed
steps waits for a live frame and at least 16.667 ms. The report retains
the warm-up frame count and peak build and raster times separately.
It includes every frame in the timed interval, through the final raster.
Flutter counts build and raster times over 16 ms as misses. Both counts
must be zero, and each p99 must stay at or below 16.667 ms.

Use `warmup_frame_misses` and `frame_misses` to locate slow frames in each
interval. The first frame is numbered 1. Each entry gives the vsync offset
from the interval start and the build and raster durations in microseconds.
A frame that exceeds both budgets appears once in the list and increments
both counters in the Flutter summary.

Successful runs write `flame_gameplay_performance.json` and
`full_hud_performance.json` under `clients/aonw_flutter/build/`. Set
`FLUTTER_TEST_OUTPUTS_DIR` to a new absolute directory for each run to
keep earlier measurements. If a check stops after collecting timings but
before confirming atlas disposal, the driver saves the data with a
`_partial.json` suffix. The failed command still exits with an error.
A failure before the first sample may leave no file. Both checks run during
release qualification. Record failures and any skipped scenarios separately.
Also exercise a real map with repeated zoom, camera travel and reopening.
See [end-to-end tests](critical-e2e.md) for native gameplay coverage.

The [23 December macOS Profile results](performance-macos-2026-12-23.md)
include warm-up stalls, repeated HUD runs and the runtime policy comparison.
