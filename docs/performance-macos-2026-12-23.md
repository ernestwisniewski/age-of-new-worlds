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
and after each sample. The baseline runs used `676b50cc`. Each of the 12 warm-up
and 60 measured steps waited for a live frame and at least 16.667 ms.
The display can render multiple frames per step.

## Flame baseline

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

## Full HUD baseline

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

Both first launches on Skia failed the zero-miss requirement. The
[per-frame diagnostics](performance-benchmarks.md) added afterwards
separate warm-up misses from timed misses in the runs below.

## Impeller on Metal

The macOS runner now sets `FLTEnableImpeller` in
[Info.plist](../clients/aonw_flutter/macos/Runner/Info.plist). The previous
Skia results above remain the comparison point. Both renderers used
12 warm-up steps, 60 timed steps and the same zero-miss policy.
The isolated CocoaPods project built the arm64 game in Profile and
Release with Impeller enabled. Both local signatures passed verification.
Only Profile was benchmarked.

The first two pairs used the renderer from `2f50f357` with Impeller enabled,
before the sprite clip optimization. Each of the four locally signed Profile
apps had a distinct bundle identifier. These were first launches on one
Mac with system caches intact. Xcode was still compiling another target
during part of the first Flame run. The second pair ran without that build.

| Run | Timed frames | Camera warm-up peak (ms) | Combat warm-up peak (ms) | Highest raster p99 (ms) | Worst timed raster (ms) | Misses |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Flame 1 | 1,434 | 2.689 | 3.726 | 4.726 | 6.428 | 0 |
| HUD 1 | 392 | — | 4.440 | 4.307 | 4.693 | 0 |
| Flame 2 | 1,431 | 2.675 | 3.059 | 3.768 | 3.861 | 0 |
| HUD 2 | 390 | — | 3.239 | 2.697 | 3.270 | 0 |

All 3,647 timed frames and 738 warm-up frames stayed within the build and
raster budgets. The cinematic raster p99 was 2.378 and 2.488 ms. Flame map
startup took 84.083 and 81.622 ms. Both HUD runs built the fog mask once.
All four runs reported shader filter support, released their sprite atlases
and passed the native cinematic pixel checks at both display scales.

### Final pair with sprite clipping changes

Two more bundles used the code from `69266d38` with the same Impeller
setting. Both ran after compilation finished. The sprite test compares
six unit types at five zoom levels in both directions. An inset pose can
skip the save, clip and restore operations while retaining identical pixels.
These runs check the combined result. They do not isolate the effect of
the clipping change.

| Run | Timed frames | Warm-up frames | Camera warm-up peak (ms) | Combat warm-up peak (ms) | Worst timed build (ms) | Worst timed raster (ms) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Flame | 1,433 | 288 | 2.384 | 2.740 | 6.466 | 4.843 |
| HUD | 389 | 79 | — | 3.408 | 1.299 | 2.860 |

Both runs passed, including the native pixel checks and atlas disposal.
The HUD built one fog mask. The cinematic raster p99 was 4.352 ms and
the HUD combat raster p99 was 2.696 ms. The slowest timed HUD combat
frame took 2.731 ms to rasterize. Map startup took 87.814 ms.
The reported combat RSS increases were 58.81 MiB in Flame and 45.36 MiB
with the HUD, below the 192 MiB limit.

Across the six Impeller runs, 5,469 measured frames and 1,105 warm-up
frames had zero build or raster misses. The results cover these scenarios
on one Mac. Repeat on the release hardware and check graphics mode and
the packaged application before shipping.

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

### Initial measurements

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
and differed from the runtime policy reviewed on 31 August.

### Runtime allocation follow-up

The same Rust benchmark ran at `b9179a5e` and `b2a7f146`. Of the 141
runtime workloads, 69 used fewer allocations and fewer bytes. The other
72 were unchanged. All 141 retained their result signatures and payload
sizes. The full portable check passed all 300 workloads without changing
the baseline or runtime policy.

The HUD now requests only current research. It still uses the engine's
science and active cost rules. This saved 54 allocations per move across
all three army sizes. Session forks share replay checkpoints and completed
segments. A single pass counts each new entry's JSON bytes without storing
the encoded document. State, evidence and views share immutable player
and unit identifiers. The benchmark clones a session before a command,
so part of the saving comes from avoiding a checkpoint copy on the first
write to that fork.

The six workloads that exceeded allocation limits now fit both memory
budgets. Counts and bytes are per operation on the same 1,200-tile map.

| Operation | Units | Allocations before | Allocations after | Allocation limit | Bytes after | Byte limit |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Combat through JSON | 512 | 11,179 | 1,779 | 6,000 | 627,272 | 800,000 |
| Dispatch through JSON | 512 | 4,807 | 620 | 4,400 | 1,144,171 | 1,500,000 |
| Dispatch | 1 | 186 | 86 | 100 | 867,715 | 1,000,000 |
| Dispatch | 64 | 753 | 149 | 650 | 899,890 | 1,000,000 |
| Dispatch | 512 | 4,785 | 597 | 4,300 | 1,136,882 | 1,500,000 |
| Turn timeout | 512 | 18,392 | 4,962 | 14,000 | 1,062,377 | 1,200,000 |

### Timing after compilation

Some timings exceeded the limits during concurrent builds. After the builds
finished, each benchmark binary ran three times. The baseline ran first
in the first and third pairs, and second in the middle pair. Each run used
three warm-ups and 20 samples per workload. The table shows the median of
the three p95 values in microseconds. The optimized version stayed within
all nine time limits in each of these runs.

| Operation | Units | Before (µs) | After (µs) | Limit (µs) |
| --- | ---: | ---: | ---: | ---: |
| Combat through JSON | 512 | 868.2 | 612.1 | 2,000 |
| Dispatch through JSON | 512 | 497.5 | 370.7 | 2,000 |
| Reachable tiles through JSON | 512 | 23.0 | 15.2 | 500 |
| Logistics options through JSON | 512 | 19.5 | 12.6 | 500 |
| Worker options through JSON | 512 | 23.8 | 13.8 | 500 |
| Dispatch | 1 | 53.2 | 46.1 | 500 |
| Dispatch | 64 | 96.3 | 74.1 | 500 |
| Dispatch | 512 | 460.3 | 361.3 | 1,500 |
| Turn timeout | 512 | 2,038.5 | 1,544.5 | 5,000 |

These are local diagnostics on macOS 26.7.3. The strict check could not
read the hardware probes. All nine signature differences from the August
policy predate these changes. The review below covers the differences.
The strict check on the reference host is still required.

### Review of the nine runtime signatures

We ran each selected operation once in isolated builds at `5268854b`,
`0ec4acdd` and `0f907d62`. Each build reproduced its own portable
signatures and payload sizes for all nine workloads. The August build
also reproduced every signature in the original runtime policy. These
runs captured responses and saves for comparison. They supplied no timing data.

**Client responses.** We compared the five decoded JSON responses at
client API versions 7, 24 and 55. Apart from `apiVersion` and the state
digest, every field shared across versions kept its value. This includes
the accepted move, combat events and combat evidence. The following sizes
are UTF-8 bytes for 512 units on 1,200 tiles.

| Operation | API 7 | API 24 | API 55 | Changes to the response |
| --- | ---: | ---: | ---: | --- |
| Combat | 2,622 | 3,340 | 3,526 | More unit and patch fields, victory progress and action flags |
| Dispatch | 1,439 | 1,566 | 1,648 | Turn mode, unit and patch fields, action flags |
| Reachable tiles | 784 | 836 | 807 | Two targeting flags added, later replaced by `hasQueuedPath` |
| Logistics | 495 | 496 | 607 | Movement scale and merchant availability |
| Worker options | 496 | 497 | 831 | Reasons for blocked improvements and road construction forecast |

**Direct commands.** A command signature combines acceptance, revision
and one byte of the state digest. We also compared all 12 decoded saves.
Every move at 1, 64 and 512 units advanced to revision 1. Unit 0 moved
from `(0,0)` to `(1,0)` with eight movement units left. Timeout settlement
reached revision 2, recorded one timeout for player 2 and awarded player
1 a conquest victory in all three builds.

The September state included turn mode and an empty resignation list.
Commit `077bbcec` fixed a negative cost for players without cities. This
changed both players' net stability after timeout from 11 to 9, the only
change in an existing gameplay value. From September to December the
entire timeout state and digest stayed identical. The three scenario-based
moves gained an empty city founding history (`669a3d90`). The hand-built
timeout state still had no recorded founding history. The save format,
behavior identifier and activity history also evolved independently of
the benchmark inputs.

The [runtime check](performance-benchmarks.md#engine) now reads signatures
from the reviewed portable baseline. All nine sets of numerical limits,
the sample count and the reference host remain unchanged.

### Verification after the policy change

At `de3f9d56`, all 300 portable workloads produced the same signatures,
sample counts, allocation counts, byte totals and work counters as the
merged allocation changes. The runtime benchmark also checked each of
the 20 measured samples for signature and payload drift.

After compilation, three fresh diagnostic runs on macOS 26.7.3 met every
numerical limit for all nine workloads. The highest p95 across those
runs was 660.7 µs for JSON combat, 471.1 µs for direct dispatch with
512 units and 1,583.2 µs for timeout settlement. The only reported
differences were the OS version and three unavailable hardware fields
(model, processor and memory). The strict check failed before measuring
because it could not read `hw.memsize`. Release verification remains
pending on the reference Mac.

## Release bundle follow-up, 24 December 2026

The same host built an arm64 Release app from the tree merged in
`1d08989e`. SwiftPM could not load its manifest in the restricted build
environment, so this run used an isolated CocoaPods project. The first
ad hoc signature included `com.apple.security.get-task-allow`. With
base entitlement injection disabled for Release, the rebuilt app kept
only the network client and user-selected file entitlements.

The [bundle check](../clients/aonw_flutter/docs/release.md#build-and-test)
verified version 0.1.0 build 1 and loaded the bundled Rust adapter at API
55. The Starter commander moved from (2, 1) to (2, 2) at revision 1. A
second move sent at revision 0 returned `stale_revision` and left the
snapshot unchanged. Separate checks rejected a mismatched build number,
a debug entitlement and a modified bundle.

This run covered the packaged engine. The standard mixed build, installed
app launch, distribution signing, notarization and reference Mac timing
checks remain separate release steps.
