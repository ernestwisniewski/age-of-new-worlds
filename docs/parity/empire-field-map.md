# Empire overview and statistics

Reference: the `empire/empire_overview_*` and `empire_statistics_*` widgets at
`flame_4x` revision `c6473641e57eb4337218234669c361db01c45d6e`. The overview combines
summary metrics, readiness/composition charts, a city comparison and navigation
to grouped owned units/cities. Its Dart calculations are not portable game rules.

| Interface field | Authoritative source | Client responsibility |
| --- | --- | --- |
| Unit count and ready/ordered/waiting counts | `EmpireOverview.statistics` | Format totals and chart proportions |
| Per-unit readiness | Shared Rust `unit_work_state`, also used by pending-turn navigation | Labels and selection of the projected unit |
| Unit composition/groups | Typed kinds and owned unit IDs in the query | Group rows for display, use disclosed map names/art |
| Cities, population, buildings, territory, producing cities, stored artifacts | Checked own-entity aggregation in Rust | Format counts and population-per-city ratio |
| City comparison food, production, gold, defense, science | Existing `city_economy_details` settlement calculations | Plot supplied values and sort rows in Flutter |
| City and unit names, locations and illustrations | Matching recipient snapshot | Navigate through existing selection/camera ports |
| Empty empire and replay | The same read-only query | Empty states, no mutation capability |

Readiness follows the current Rust manual-work semantics. Active activities,
automation, queued travel and merchant routes count as ordered. A fortified unit
without movement is ordered; a restored fortified unit with movement remains
manually selectable, matching the existing turn-navigation regression. A unit
without movement or standing work is waiting. Command lifecycle availability
remains separate from these statistics.

City food is the actual storage deposit, gold includes an active wealth project,
and science includes artifacts, wonders and a research project. Base production
does not silently include bonuses for a specific target; the production panel
already supplies target-specific forecasts. The Flutter client orders cities by descending population
and production, then canonical name and ID. Foreign entities never enter the
response, regardless of fog. Own entities remain inspectable when outside current
visibility. An unknown recipient or stale revision is rejected before collection.

Client API 36 exposes this read-only query through the common contract mapper,
local revision cache, server player query, and strict Dart SDK. Behavior version 4
and replay fingerprints remain unchanged. Local handoff clears cached census
entries even when the world revision is unchanged; accepted commands invalidate
older results and stale queries cannot hit a cached success.

Transport validation: 64 Rust contract/runtime tests, 122 Dart SDK tests, all-target
Clippy and the engine dependency check pass. Shared Rust/Dart fixtures reject
missing and unknown fields and actor overrides. The SDK also rejects duplicate
identities and inconsistent census lengths. Flutter uses the same required capability in local, online and replay sessions.
Its mapper binds the result to the current stamp and exact owned entity set;
late responses after revision, recipient, map, close or handoff changes are
ignored. The on-demand workflow performs no idle polling. It preserves required
research selection and pauses automatic turn navigation while inspected.

The panel presents totals, readiness and composition charts, locally ordered city
comparisons, expandable unit groups and illustrated city navigation. Charts only
normalize supplied values for drawing; no game yield or readiness is inferred.
It supports six languages, 200% text and keyboard/gamepad dismissal. The shared
side-action enum fixes button positions for this and subsequent HUD additions.
Validation: 35 focused empire tests cover strict mapping, native transport, late
responses, retry/resync, six languages at 200% text, three viewport goldens and
MapScreen/replay navigation. The gamepad regression preserves the selected unit.
Full Flutter regression, analysis and architecture gates are recorded in the
execution plan. The larger M7 objective, diplomacy and activity requirements
remain open.

## Query budget

Two complete reports agree on all 270 structural workload results (20 samples
per case). The six new empire cases cover 1, 64 and 512 units, with a single city
including normal settlement sources, both cold and cached. The payload ranges
from 783 to 28,273 bytes. Cold allocated bytes are 7,324 / 20,756 / 91,816; cached
values are 3,562 / 15,122 / 71,882. Existing numeric ceilings and minimum iteration
counts are retained exactly. Only 76 pre-existing JSON signatures change with
the API 36 envelope. Eight negative controls verify that unreviewed signatures,
allocations, payloads, work and sample counts still fail the gate. These figures
bound this workload corpus, not every possible empire size or city composition.

## Reference scope clarification

A second inspection of the source at the revision above finds no independent
historical empire-statistics series. `EmpireStatisticsPanel` consumes the current
`EmpireOverviewViewModel`: demographics, readiness, composition and city
comparisons. `empire_statistics_view_data.dart` contains no historical storage.
The source's historical chart is `activity_log/turn_timeline_chart.dart`, derived
from event categories. The target supplies those counts through the durable
Rust activity timeline. Earlier execution notes describing a separate missing
statistics history conflated these two views; they are not a new gameplay
requirement. The field inventory above and the activity-history document cover
the observed statistical presentations.
