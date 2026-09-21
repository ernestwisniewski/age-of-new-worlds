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
| City comparison food, production, gold, defense, science | Existing `city_economy_details` settlement calculations | Plot supplied values, keep authoritative row order |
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
already supplies target-specific forecasts. City ordering is descending population
and production, then canonical name and ID. Foreign entities never enter the
response, regardless of fog. Own entities remain inspectable when outside current
visibility. An unknown recipient or stale revision is rejected before collection.

The core query is implemented first. Transport, stamped client validation,
on-demand workflow, complete overview presentation and its visual/performance
gates remain the next integration stage; this document does not mark M7 complete.
