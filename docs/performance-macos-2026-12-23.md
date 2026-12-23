# macOS Profile verification, 23 December 2026

These [performance checks](performance-benchmarks.md) used macOS 26.7.3
arm64, Xcode 27.3, Flutter 3.44.2 and Dart 3.12.2. The release limits and
previous device records remain unchanged.

## Build and method

Xcode built the game, full HUD test and Flame test in Profile. Each arm64
bundle passed `codesign --verify --deep`. An isolated copy used CocoaPods
for all plugins because SwiftPM could not write its manifest cache.
The standard mixed SwiftPM and CocoaPods build still needs verification.

A local runner started each integration test after a five-second delay,
saved its result and exited. The benchmarks checked window focus before
and after each sample. The final runs used `676b50cc`. Each of the 12 warm-up
and 60 measured steps waited for a live frame and at least 16.667 ms.
The display can render multiple frames per step.

## Flame

All 11 timed scenarios passed with 1,418 frames and zero build or raster
misses. Unmounting the game widget released all sprite atlases. The first
use of the cinematic camera remains expensive. Rasterization took up to
379.631 ms during warm-up, enough to cause a visible pause. Combat also
reached 51.882 ms during warm-up.

| Workload | Frames | Build p99 (ms) | Raster p99 (ms) | Warm-up peak raster (ms) |
| --- | ---: | ---: | ---: | ---: |
| Map | 130 | 0.879 | 2.978 | 2.248 |
| Planned route | 129 | 0.986 | 3.462 | 10.122 |
| Combat | 130 | 0.815 | 4.626 | 51.882 |
| Era tint | 128 | 0.932 | 2.914 | 2.685 |
| Map event | 130 | 0.860 | 3.014 | 3.642 |
| Floating text | 129 | 0.808 | 3.611 | 3.812 |
| City production | 131 | 0.850 | 3.072 | 2.960 |
| Clouds | 129 | 0.834 | 3.341 | 3.583 |
| Focus | 130 | 1.162 | 4.749 | 4.530 |
| Movement camera | 130 | 0.830 | 4.066 | 6.533 |
| Cinematic camera | 122 | 0.989 | 10.410 | 379.631 |

## Full HUD

The 40 × 30 map kept 120 units, 40 cities, 120 improvements and 120 roads.
Fog covered 200 hidden and 200 previously seen tiles through all four combats.
One of 129 combat frames in the first run took 49.925 ms to rasterize.
That run failed the zero-miss rule despite a combat raster p99 of 4.910 ms.

| Run | Frames | Highest build p99 (ms) | Highest raster p99 (ms) | Worst raster (ms) | Misses | Result |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 388 | 1.147 | 4.910 | 49.925 | 1 | Fail |
| 2 | 389 | 1.807 | 4.422 | 5.475 | 0 | Pass |
| 3 | 388 | 1.001 | 4.641 | 4.704 | 0 | Pass |

Both repeats passed, including atlas disposal. The largest measured HUD
RSS increase was 87.00 MiB against a limit of 192 MiB. The initial miss
remains a reproducibility concern.

## Follow-up on cinematic rendering and combat

The renderer at `cbafb145` applies perspective once to the finished map on
native macOS. The extra layer uses bilinear filtering. Pixel tests compare
markers with picking at 1× and 2× after resizing and translating the viewport.
Combat effects share identical damage labels. The four-combat fixture now
rasterizes two labels for eight positions and retains the original golden
image after the first slots are released.

The same Profile workloads ran twice in separate processes, alternating
Flame and HUD. These are first launches and repeats of the new bundles.
System caches were not explicitly cleared. The miss count and frame total
cover all scenarios in each run. The other columns describe the named
scenario only.

| Run | Timed frames | Scenario | Warm-up peak raster (ms) | Timed raster p99 (ms) | Timed peak raster (ms) | Misses | Result |
| --- | ---: | --- | ---: | ---: | ---: | ---: | --- |
| Flame 1 | 1,418 | Cinematic camera | 33.652 | 3.521 | 40.954 | 1 | Fail |
| HUD 1 | 389 | Combat | 204.076 | 4.623 | 48.869 | 1 | Fail |
| Flame 2 | 1,423 | Cinematic camera | 6.971 | 3.281 | 3.655 | 0 | Pass |
| HUD 2 | 388 | Combat | 5.447 | 4.445 | 4.536 | 0 | Pass |

The first cinematic warm-up peak fell from 379.631 to 33.652 ms. The
first timed p99 fell from 10.410 to 3.521 ms, but one later frame still
missed the budget. The Flame combat warm-up peaked at 49.642 ms on the
first launch and 4.544 ms on the repeat. Sharing labels reduced duplicate
work without eliminating the initial combat stall. Both repeats confirmed
atlas disposal. The first runs stopped at the missed-frame assertion.

Flame map startup took 57.662 and 82.903 ms. An earlier offscreen preparation
experiment took 1,039 ms in Flame and 1,428 ms in HUD, with a cinematic
warm-up peak of 441.691 ms. That experiment overlapped other builds and
tests and was discarded. The new renderer adds no startup warm-up pass.

The first launches still fail the zero-miss requirement. Keep the existing
limits and capture the slow frames on the next fresh launch before release.
The per-frame diagnostics described in the [benchmark guide](performance-benchmarks.md)
were added after these measurements.

## Earlier measurements

The initial Flame run during compilation stopped at camera focus with a
44.233 ms raster frame. Two cold launches recorded cinematic raster p99
values of 88.563 and 91.590 ms. A timer alone had advanced the warm-up
while the first frames were still rendering. Two other runs met the frame
limits but checked the atlas cache before disposal. The final test waits
for the unmount frame and asserts both disposal and an empty cache.
Two foreground HUD runs passed before the timing changes. An intermediate
version of both tests required a frame exactly at the end of the interval.
The last included frame preceded the boundary by 8.333 ms in both runs.
The final tests check that the batch reaches the boundary and score only
frames inside it.

## Engine

The portable check passed all 300 workloads across the engine (135),
runtime (141) and AI (24).

The [runtime policy](../engine/quality/runtime_performance_policy.json)
requires macOS 15.7.7 and a specified M1 Max host. The strict check stopped
when hardware probes were unavailable. The diagnostic run collected 20
samples per workload after three warm-ups. All nine p95 times and payload
sizes were within limits. Six allocation counts and two byte counts exceeded
the limits. Values below show observed results against the runtime limits on
a 1,200-tile map.

| Operation | Units | p95 (µs) | Allocations | Allocated bytes |
| --- | ---: | ---: | ---: | ---: |
| Combat through JSON | 512 | 925.7 / 2,000 | 11,179 / 6,000 | 965,863 / 800,000 |
| Dispatch through JSON | 512 | 465.0 / 2,000 | 4,807 / 4,400 | 1,377,014 / 1,500,000 |
| Dispatch | 1 | 67.2 / 500 | 186 / 100 | 875,663 / 1,000,000 |
| Dispatch | 64 | 96.1 / 500 | 753 / 650 | 935,333 / 1,000,000 |
| Dispatch | 512 | 482.8 / 1,500 | 4,785 / 4,300 | 1,369,749 / 1,500,000 |
| Turn timeout | 512 | 1,883.8 / 5,000 | 18,392 / 14,000 | 1,247,388 / 1,200,000 |

All nine result signatures matched the [portable baseline](../engine/quality/performance_baseline.json)
and differed from the runtime policy reviewed on 31 August. Review the
changed results and allocation costs on the reference host before qualifying
a release.
