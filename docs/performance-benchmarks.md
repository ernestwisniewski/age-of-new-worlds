# Performance benchmarks

Engine benchmarks separate portable structural evidence from host-local timing.
Every measured operation publishes a deterministic result signature, allocation
counts, allocated bytes, payload bytes, and—where applicable—domain work counters.
Wall-clock samples are diagnostic unless a policy pins the complete environment.

## Portable structural gate

Every regular engine quality run ratchets the exact workload census and result
signatures together with iteration, allocation, allocated-byte, payload, and
domain work-counter ceilings:

```sh
make engine-performance-check
```

The reviewed baseline is `engine/quality/performance_baseline.json`. Generate a
candidate with `make engine-performance-snapshot`; never install it without
reviewing why each changed signature or ceiling differs.

### Movement and attack queries, 2026-12-19

The comparison used the same Rust 1.97.1 toolchain and 300 workloads at
three revisions. The API 51 revision `68b8ef24` passed the previous baseline.
The pre-migration revision for this change, `171aeed1` (API 53), already
differed in 133 signatures. The new [query contract](multiplayer-protocol.md#movement-and-attack-queries)
at `31065470` (API 54) changes only the 97 versioned JSON signatures and six
activity responses relative to API 53. Each reachability response shrinks
by 29 bytes. Allocations, allocated bytes, sample counts and work counters
are identical to API 53.

The earlier [city founding history](engine-persistence.md#city-founding-history)
added a sequence to the state digest of new worlds. This accounts for the
other 30 signatures shared by API 53 and 54. Twelve runtime scenarios
include the state stamp and 18 AI scenarios include it in plan fingerprints.
The three stale-revision dispatch cases already required 24 extra bytes each
at `171aeed1`, consistent with the new optional vector in the game state.
They made the same number of allocations at 1, 64 and 512 units as before.
The revised baseline raises only these three byte limits, lowers the three
reachability payload limits and keeps every other limit and sample floor.

### Recipient facts and replay receipts, 2026-12-18

Client API 51 moves artwork selection and HUD policy to Flutter. Against API
50, only the 97 versioned client responses and six activity responses changed
signatures. All 300 workloads retained their sample counts and domain work
counters.

- Three snapshots each lost 123 payload bytes. The two combat responses that
  include the affected fields each lost 40 bytes.
- Each replay verification sample carries two [tagged receipts](adr/0017-recipient-facts-and-replay-receipts.md).
  Two `projection-2:` prefixes add 26 payload bytes. The encoder reserves
  space for the prefix and digest together.
- No workload required more allocations. Allocated bytes decreased in 131
  workloads and increased in 18. Three workloads required more reallocations.
  The largest increases occurred in `runtime_turn_kick_participant` with
  one unit, at 2,053 bytes and two reallocations.

### Recipient queries, 2026-12-18

Client API 50 changes the version in 97 client responses and six activity
responses. Across 300 workloads those were the only signature changes. Sample
counts, payload sizes and domain work counters held steady. Checking 124
allocation changes against an API 49 run showed three sources of movement.

- A cache key now distinguishes the selected coordinates and proposed toggle
  for a founding preview. Cache storage changes even for other query kinds.
- Research scores cover every available technology. Repeated player projections
  in AI simulations accumulate the cost of the new list. The largest measured
  increase was 10,304 bytes in a 64-unit search and execution workload.
- Founding validation reuses the connected component for duplicate detection.
  The seven direct founding workloads each saved two allocations and 120 bytes.

The review updates measured counters where they changed. Unrelated limits
remain in place.

### Unit order priority review, 2026-12-18

Client API 49 replaces the exclusive toolbar mode with independent worker
cancellation checks. The 300 portable workloads exclude `unitActionOptions`.
They measure no change to the size or latency of that particular response.

Compared with the API 48 report, all 300 workloads retained their iteration,
allocation, payload and domain counts. The version header changed 103 runtime
signatures across 97 client JSON responses and six activity responses.
The baseline updates those signatures and the review date. All previous
ceilings and minimum iterations remain in force.

### Merchant query metadata review, 2026-10-01

Client API 46 adds required movement scale and Merchant availability metadata to
logistics responses, plus native calendar-turn estimates to Merchant candidates.
The existing non-Merchant logistics benchmark has no candidates; its three new
fields add exactly 111 JSON bytes. This crosses the serializer's 512-byte buffer
capacity and adds one reallocation with 512 allocated bytes.

The reviewed changes affect only these three response workloads:
`runtime/client_json_unit_logistics_options/1200/{1,64,512}`.

| Ceiling | Previous | Reviewed |
| --- | ---: | ---: |
| Allocations | 18 | 18 |
| Reallocations | 11 | 12 |
| Allocated bytes | 4568 | 5080 |
| Payload bytes | 496 | 607 |

All 300 workloads, minimum iterations, provenance, and other structural ceilings
remain unchanged. The 103 changed response signatures come from the API version
and required metadata. A temporary benchmark-only normalization of those wire
bytes reproduced every previous signature across all 141 runtime workloads.
The benchmark source was then restored byte for byte, and two real reports
produced identical stable measurements for all 300 workloads. Native state
signatures and work counters retain their previous values; timing remains
diagnostic.

### Active-order query metadata review, 2026-10-01

Client API 47 adds native active-order descriptions, the injury fact and saved
movement timing to `unitActionOptions`. The portable census does not invoke this
query, so its latency and payload are not qualified by these 300 workloads.

The new version header changes exactly 103 response signatures: 97
`runtime/client_json_*` workloads and six activity page/timeline workloads. A
temporary, nonallocating benchmark normalization of only the leading API 47
header to API 46 passed all 300 against the previous baseline. After restoring
the benchmark byte for byte, two normal reports had identical stable metrics
and provenance. All metrics also matched the normalized report except those
103 signatures. Only those signature values were updated; every existing
structural ceiling, iteration minimum, workload and policy remains unchanged.

### Packaged starts and recipient deposits, 2026-12-17

The same 300 workloads were run with the new game rules and client API 47.
All result signatures matched the preceding baseline. Client API 48 changed
103 runtime JSON response signatures. Two API 48 runs agreed on every stable
metric. Timings are diagnostic.

The recipient fog view now carries a boxed deposit slice and the wire DTO
carries a vector. The empty slice requires no separate allocation. The larger
structures increased allocated bytes in 121 workloads. The reviewed increases
per measured operation are 16 bytes (17 workloads), 24 (92), 40 (1), 48 (3),
64 (6), 256 (1) and 272 (1). The two largest differences come from repeated
AI search projections. Only those byte ceilings and the versioned signatures
changed. Allocation counts, reallocation counts, payload ceilings, minimum
iterations and domain work limits remain unchanged. The portable workloads
measure the cost of the new fields with empty distributions. They do not
establish a latency bound for a fully explored map with generated resources.

## Complete runtime gate

The hard latency gate measures accepted operations through the local
runtime on the pinned macOS arm64 reference device. The workloads cover:

- engine execution, aggregate validation, digest, recipient projection, and diff;
- the same movement operation through JSON decode and response encoding;
- the three independent large-map selection queries used by a controlled worker;
- a representative combat operation through JSON;
- late-turn timeout finalization with 512 units.

The reviewed policy is
`engine/quality/runtime_performance_policy.json`. It pins the hardware, OS,
Rust toolchain, benchmark profile, warm-up, sample count, output signatures,
allocation ceilings, allocated-byte ceilings, payload ceilings, and absolute p95
latency. A different environment fails closed instead of pretending its timings
are comparable.

```sh
make engine-runtime-performance-check
```

To collect a report without accepting it as a gate result:

```sh
make engine-runtime-performance-report
```

Reports default to `/tmp/aonw-engine-runtime-performance.json` and are not
committed. Rebaseline only after reviewing the benchmark workload and the cause
of every signature, work, allocation, payload, or timing change.

The selection measurements deliberately keep `reachable`, logistics, and worker
options separate. The client publishes reachable feedback first and loads the
independent panels afterward. A combined `SelectionContext` request would add
cross-feature coupling without removing the measured engine work, so it is not
introduced. Reconsider batching only if a pinned client/device trace shows that
the serialized native crossings—not one of the queries—exceed the interaction
budget.

## Exploratory engine benchmarks

The complete deterministic workload suite remains available for profiling:

```sh
make engine-benchmark
```

It covers map lookup, movement, logistics, combat, cities, workers, turn
finalization, persistence/replay, and AI planners. Shared-runner timings from this
command remain diagnostic; the stable structural baseline is
`engine/quality/performance_baseline.json`.

## Flutter frame budget

Flutter frame timing is a separate device gate because it includes build/raster,
Flame patch application, assets, and platform scheduling:

```sh
make flutter-client-performance-check
```

The committed records under `clients/aonw_flutter/performance/` state their
device, workload, build mode, warm-up, percentiles, and resource budgets. Engine
runtime latency must not be inferred from a frame golden, and renderer timing
must not be inferred from a headless Rust benchmark.

All Flame frame windows use engine timestamps after 12 warm-up pumps and
60 measured pumps (at least 60 engine frames; high-refresh devices can emit more). This avoids VM timeline allocation in the RSS
measurement. The device test verifies loaded sprite frames before sampling.

The Flame device test also saturates the four combat slots with eight damage
labels and 136 city-hit particles on the 40×30 scene. It collects engine frame timestamps over 60 measured pumps after 12 warm-up
pumps. Effects run at 0.1 playback
speed to keep all slots occupied during live device pumps; the measured window
asserts the same occupancy at both ends. The combat record uses the same frame
and 192 MiB total RSS limits as the static scene. It uses synthetic accepted
combat evidence and excludes fog and HUD; the full-scene gate below measures these effects with fog and HUD.

A third window renders three clouds with 33 puffs over the discovered clip.
Each cloud caches its soft shape in one image; movement only changes position,
rotation and opacity. The record includes the camera focus and cloud age so the
measured group stays in the starting viewport region. It includes all 1200
hexes in the cloud clip but excludes fog shading and HUD. Coverage of newly
visible atlas groups during wider camera travel remains a separate parity QA
requirement. Both transient workloads verify that Flame stops updating after
effects are disabled.

## Full map and HUD device gate

```sh
make flutter-client-full-hud-performance-check
```

This profile-mode macOS integration test mounts the production `MapScreen`,
including its HUD, input routing and overlays. The fixed presentation fixture
contains 40×30 tiles, 120 units, 40 cities, 120 improvements, 120 roads and
visible/discovered/hidden fog regions. All unit frames and city/improvement frames inside the camera prefetch margin must finish loading
before sampling. Separate windows cover the complete static map, 72 cursor
changes and four simultaneous combats with eight damage labels and 136 particles.
Hover must preserve scene writes, tile cache writes and unit component identity;
unmount must release every shared atlas.

The [reviewed record](../clients/aonw_flutter/performance/full_hud_baseline.json)
reports p99 build/raster times of 0.760/3.161 ms for the map, 0.789/3.319 ms for
hover and 0.746/4.047 ms for combat, with no missed budgets. The scene RSS delta
was 140,902,400 bytes, within the unchanged 192 MiB limit. The memory baseline
is a localized app shell before constructing the scene, matching entry from
the running menu. Idle unit animations are disabled for the idle assertion; the combat
window explicitly runs its effects.

Profile mode avoids charging JIT compilation to the scene's memory delta.
Exploratory debug runs crossed the RSS limit, including a cold-shell run at
215,973,888 bytes and a warmed hover run at 207,552,512 bytes; those are not
reported as passing profile evidence. Build modes and memory baselines are
recorded separately from the existing renderer-only debug records.

This is a rendering workload using fixed recipient views, not a replacement
for native-engine gameplay or multiplayer correctness tests. The release gate
includes this target. Broader camera travel and all-screen/device visual parity
remain separate QA work.

The renderer-only profile run after camera-based sprite ownership passed the
static, idle, worker, combat-animation, route and combat windows. The era
transition window failed its unchanged raster limit twice (p99 57.888 ms and
46.745 ms, including one run with the Rust gate paused). This remains an open
release-gate failure; the passing full-HUD record does not supersede it.


A subsequent complete renderer attempt uses `benchmarkLive` so native frames
continue when the test window loses focus; it retains engine-timestamp timing
windows and every existing limit. City-production reporting now reads the actual
world child count instead of a stale literal. With the owned Rust gate paused,
static rendering, route, combat, era tint, map events, floating text, production
and clouds passed. Production p99 build/raster was 0.743/2.990 ms, with zero
missed frames and a resident-memory delta of 159,416,320 bytes.

Camera focus remains failing: p99 build/raster was 1.098/14.195 ms, but one raster
frame took 63.531 ms and resident-memory delta reached 264,568,832 bytes, above
the unchanged 201,326,592-byte ceiling. The test stops at that failure; the later
movement-camera scenarios were not measured in this attempt. An earlier live
attempt failed during production, so the latest passing production window does
not establish that failure's cause. No passing baseline is substituted for these
incomplete runs, and the full renderer release gate remains open.


After preserving warm atlas ownership across an incoming request, another profile
run reached camera focus with p99 build/raster of 1.248/13.682 ms and zero missed
frames. Resident-memory delta still failed at 279,150,592 bytes. The camera probe
now records atlas bytes on both sides of the timing window: the initial city and
commander atlases total 25,486,848 bytes; four improvement atlases add 26,068,224
bytes by the end. These are decoded sprite bytes, not total process or GPU
memory. The ownership regression is fixed, but the release-memory gate remains
open and later movement-camera scenarios still were not reached.

Lossless static sprite partitioning reduced the camera-focus RSS delta to
212,156,416 bytes (previously 279,150,592). Live atlas memory fell from 51,555,072
to 17,267,596 bytes. Camera build/raster p99 were 1.443/14.058 ms, with zero missed
frames. The unchanged 201,326,592-byte memory limit still fails by 10,829,824 bytes;
later movement-camera scenarios were not reached. Source pixels and geometry for
all 100 moved frames pass the independent native-decoder regression. This is a
measured improvement, not a passing renderer release gate.

Loading native asset buffers and eagerly disposing the image descriptor and codec
further reduced camera-focus RSS delta to 205,176,832 bytes. Build/raster p99 were
0.967/12.163 ms with zero missed frames. The memory gate remains open, exceeding
its unchanged limit by 3,850,240 bytes. Invalid image metadata and an atlas closed
while its buffer is loading both release the buffer; decoded images remain owned
by their atlas scopes.

Partitioning city profiles further reduces a visible city's decoded page to
668,736 bytes. The full MapScreen/HUD profile passes: map p99 build/raster
0.698/2.816 ms, hover 0.728/2.840 ms, RSS delta 102,514,688 bytes; combat RSS delta
119,226,368 bytes. The committed full-HUD baseline records this complete run.
The separate renderer camera-focus attempt still fails memory at 210,698,240
bytes despite passing frame times (1.170/14.238 ms, zero missed frames). Whole
process memory did not fall proportionally to atlas bytes, so further allocation
work and movement-camera evidence remain required.

Transparent unit-frame margins are now packed on a 32-pixel mipmap grid. Across
all 17 unit atlases, decoded storage falls from 160,432,128 to 115,904,512 bytes;
all 408 reconstructed logical frames match the original native pixel hashes.
The complete full-HUD run still passes: map p99 build/raster 0.751/3.100 ms, hover
0.747/3.189 ms, RSS delta 101,269,504 bytes; combat 0.864/4.319 ms and 117,391,360
bytes. The full-HUD baseline has been refreshed from this successful run.

The renderer-only run passes camera focus at 201,048,064 bytes with p99
1.193/13.779 ms and zero missed frames. It now reaches movement following, where
memory fails at 210,173,952 bytes, while p99 0.703/7.808 ms passes. Cinematic
movement following remains unmeasured in this attempt. Every runtime budget is
unchanged. The unit-work probe accounts for actual decoded page dimensions rather
than requiring the previous fixed 1536-by-1536 layout.
