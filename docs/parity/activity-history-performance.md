# Recipient activity recording performance review

Baseline: `b256c45d`, 285 workloads, Client API 41 and behavior 4.
Recording adds nine page/timeline/archive workloads for 0, 64 and 2048 milestones.
The exact reviewed changes are listed in `activity-history-performance.json`.

## Cost ownership

Canonical engine operations and planner-only workloads retain their previous
ceilings. Existing query and command JSON payloads and all 285 result signatures
are unchanged. Local runtime commands now retain auxiliary recipient observations
and append disclosed milestones; live AI execution uses the same command path.
Planning simulations disable this recording.

The first implementation rebuilt complete recipient projections. The reviewed
implementation reuses the actor's shared projection and captures compact visible
entity identities/fog for other participants. It does not recalculate their
economy, threats, action availability or routes solely to record history.

| 512-unit operation | Before recording | Full projection attempt | Compact observations |
| --- | ---: | ---: | ---: |
| Combat allocations | 6468 | 13882 | 11183 |
| Combat reallocations | 66 | 1114 | 100 |
| Combat allocated bytes | 796207 | 1218800 | 955854 |
| Partial submit allocations | 5856 | 10120 | 7412 |
| Partial submit allocated bytes | 746203 | 1055869 | 768717 |

The remaining event-time cost captures visible identity/context and applies the
shared disclosure policy for every participant. Movement-only commands with one
participant add nine allocations independent of unit count. The 24-byte increase
on rejected-command recorder copies is the additional checkpoint journal vector;
rejected commands do not append activity entries.

The review permits exactly 92 increases in allocation/reallocation/allocated-byte
ceilings across 47 existing workloads. Every other numeric ceiling and every
minimum sample count remains unchanged, including limits above lower new results.
This is an explicit allowance for new durable observation, not a blanket snapshot
of all measured values. Client transport/server/UI integration requires its own
measurement when those paths are connected.

## Bounded reads and archives

Pages of 64 entries allocate 29184 bytes and 67 objects both at 64 and 2048 retained
entries. Timeline counts cover the full retained journal: 2048 entries grouped in
512 turns allocate 40224 bytes. Empty timelines allocate nothing. The benchmark
uses four synthetic disclosed milestones per turn and validates page/count bounds.

Auxiliary JSON starts with a 4 KiB buffer and grows within the 4 MiB byte boundary;
the canonical save/replay writer keeps its existing allocation policy. A complete
2048-entry synthetic archive is 334251 bytes. Names and event shapes affect actual
payload size; these measurements do not claim all full journals have that size.

Timings are diagnostic only. Structural allocation counts, payloads, signatures
and minimum sample counts remain the performance gate.

## Verification

Two final reports (`/tmp/aonw-activity-performance-e.json` and
`/tmp/aonw-activity-performance-f.json`) contain identical stable results for all
294 workloads. Both pass the reviewed baseline. The eight negative performance
checks still reject signature, allocation, bytes, payload, work, sample-count,
workload-census and schema regressions. The baseline's pre-existing resource-offer
rows were also sorted to satisfy its strict key-order validation; their budgets
and signatures did not change.

## Client API 42 query transport

Two independent reports have identical structural results for all 300
workloads. All 294 previous numerical ceilings and minimum iteration counts are
preserved. Exactly 97 client JSON signatures change for API 42; no engine
or non-JSON runtime signature changes. Six new workloads exercise complete page
and timeline response mapping/serialization with 0, 64 and 2048 entries.
The review manifest is `activity-query-performance.json`.
