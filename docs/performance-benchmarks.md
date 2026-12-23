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

The [runtime policy](../engine/quality/runtime_performance_policy.json) specifies
the device, OS, toolchain, warm-up, sample size and p95 latency limits. It
measures movement, selection queries, combat and timeout settlement, including
JSON transport where applicable. `make engine-runtime-performance-report`
writes `/tmp/aonw-engine-runtime-performance.json` by default. It runs on
other development hosts too. The report marks the results as diagnostic,
lists every policy difference and records unavailable hardware fields as
`null` with the probe errors in `environmentErrors`. Benchmark failures
still stop the command. Only `make engine-runtime-performance-check` on
the specified host can qualify a release.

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
  Keep the application active and record any scenarios skipped after a failure.
- The [full HUD test](../clients/aonw_flutter/integration_test/full_hud_performance_test.dart)
  mounts the production map screen with a fixed player view, fog, controls
  and effects. Hover should preserve cached geometry and unit identities.
  Closing the map must release its atlases.

Both checks run during release qualification. Record failures separately.
Also exercise a real map with repeated zoom, camera travel and reopening.
See [end-to-end tests](critical-e2e.md) for native gameplay coverage.
