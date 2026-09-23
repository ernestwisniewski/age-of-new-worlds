# Victory guidance projection performance review

Client API 40 adds required goal/count/threat fields to recipient victory data.
Behavior 4 and canonical save/replay identity remain unchanged. Two complete
reports contain identical stable results for all 279 workloads. Comparison uses
the reviewed API 39 report, with the same compiler, allocator and sample counts.

The measured increase is bounded storage in recipient views and DTOs, plus
68 JSON bytes where the benchmark actually serializes the added guidance.
Guidance uses exact integer comparisons and does not mutate canonical state.
No measured workload adds allocations, reallocations or pathfinding work.
These workloads do not include every threat category; runtime privacy tests
separately exercise a non-null foreign threat and recipient hold guidance.
Timing remains diagnostic, never substituted for the structural limits.

## Measured changes relative to API 39

| Workloads | Extra allocations | Extra reallocations | Extra allocated bytes | Extra payload bytes |
| ---: | ---: | ---: | ---: | ---: |
| 152 | 0 | 0 | 0 | 0 |
| 27 | 0 | 0 | 40 | 0 |
| 77 | 0 | 0 | 48 | 0 |
| 3 | 0 | 0 | 48 | 68 |
| 3 | 0 | 0 | 88 | 0 |
| 3 | 0 | 0 | 120 | 0 |
| 6 | 0 | 0 | 136 | 0 |
| 2 | 0 | 0 | 136 | 68 |
| 3 | 0 | 0 | 640 | 0 |
| 3 | 0 | 0 | 680 | 0 |

The baseline refresh changes 91 JSON result signatures, raises exactly
95 allocated-byte ceilings and 5 payload-byte ceilings to the measured values,
and preserves all other ceilings and minimum sample counts. Workloads already
inside their previous byte allowance retain that allowance. Pure engine result
signatures and counters remain unchanged. The exact accepted budget cells follow.

| Workload | Column | Before | After |
| --- | --- | ---: | ---: |
| `ai/baseline_plan_execute/1200/1` | `maxAllocatedBytes` | 879141 | 879181 |
| `ai/mcts_plan/1200/1` | `maxAllocatedBytes` | 13868997 | 13869637 |
| `ai/mcts_plan_execute/1200/1` | `maxAllocatedBytes` | 14742481 | 14743161 |
| `ai/random_plan_execute/1200/1` | `maxAllocatedBytes` | 892394 | 892434 |
| `ai/strategic_plan_execute/1200/1` | `maxAllocatedBytes` | 889006 | 889046 |
| `runtime/client_json_city_economy_idle/1200/1` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_idle/1200/512` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_idle/1200/64` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_idle_cached/1200/1` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_idle_cached/1200/512` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_idle_cached/1200/64` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_research/1200/1` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_research/1200/512` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_research/1200/64` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_research_cached/1200/1` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_research_cached/1200/512` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_research_cached/1200/64` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_wealth/1200/1` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_wealth/1200/512` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_wealth/1200/64` | `maxAllocatedBytes` | 11900 | 11948 |
| `runtime/client_json_city_economy_wealth_cached/1200/1` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_wealth_cached/1200/512` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_city_economy_wealth_cached/1200/64` | `maxAllocatedBytes` | 8409 | 8457 |
| `runtime/client_json_combat_attack/1200/512` | `maxPayloadBytes` | 3498 | 3566 |
| `runtime/client_json_combat_attack/1200/64` | `maxPayloadBytes` | 3497 | 3565 |
| `runtime/client_json_combat_preview/1200/512` | `maxAllocatedBytes` | 5834 | 5882 |
| `runtime/client_json_combat_preview/1200/64` | `maxAllocatedBytes` | 5834 | 5882 |
| `runtime/client_json_diplomacy_history_0/1200/1` | `maxAllocatedBytes` | 4784 | 4832 |
| `runtime/client_json_diplomacy_history_0_cached/1200/1` | `maxAllocatedBytes` | 2880 | 2928 |
| `runtime/client_json_diplomacy_history_128/1200/1` | `maxAllocatedBytes` | 21680 | 21728 |
| `runtime/client_json_diplomacy_history_128_cached/1200/1` | `maxAllocatedBytes` | 16704 | 16752 |
| `runtime/client_json_diplomacy_history_4096/1200/1` | `maxAllocatedBytes` | 21680 | 21728 |
| `runtime/client_json_diplomacy_history_4096_cached/1200/1` | `maxAllocatedBytes` | 16704 | 16752 |
| `runtime/client_json_dispatch_accepted/1200/1` | `maxAllocatedBytes` | 876967 | 877103 |
| `runtime/client_json_empire_overview/1200/1` | `maxAllocatedBytes` | 7324 | 7372 |
| `runtime/client_json_empire_overview/1200/512` | `maxAllocatedBytes` | 91816 | 91864 |
| `runtime/client_json_empire_overview/1200/64` | `maxAllocatedBytes` | 20756 | 20804 |
| `runtime/client_json_empire_overview_cached/1200/1` | `maxAllocatedBytes` | 3562 | 3610 |
| `runtime/client_json_empire_overview_cached/1200/512` | `maxAllocatedBytes` | 71882 | 71930 |
| `runtime/client_json_empire_overview_cached/1200/64` | `maxAllocatedBytes` | 15122 | 15170 |
| `runtime/client_json_open/1200/1` | `maxAllocatedBytes` | 1216359 | 1216447 |
| `runtime/client_json_production_building/1200/1` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_building/1200/512` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_building/1200/64` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_completed_unit/1200/1` | `maxAllocatedBytes` | 62245 | 62293 |
| `runtime/client_json_production_completed_unit/1200/512` | `maxAllocatedBytes` | 62245 | 62293 |
| `runtime/client_json_production_completed_unit/1200/64` | `maxAllocatedBytes` | 62245 | 62293 |
| `runtime/client_json_production_details_building/1200/1` | `maxAllocatedBytes` | 7932 | 7980 |
| `runtime/client_json_production_details_building/1200/512` | `maxAllocatedBytes` | 7932 | 7980 |
| `runtime/client_json_production_details_building/1200/64` | `maxAllocatedBytes` | 7932 | 7980 |
| `runtime/client_json_production_details_building_cached/1200/1` | `maxAllocatedBytes` | 5084 | 5132 |
| `runtime/client_json_production_details_building_cached/1200/512` | `maxAllocatedBytes` | 5084 | 5132 |
| `runtime/client_json_production_details_building_cached/1200/64` | `maxAllocatedBytes` | 5084 | 5132 |
| `runtime/client_json_production_details_completed_building/1200/1` | `maxAllocatedBytes` | 7655 | 7703 |
| `runtime/client_json_production_details_completed_building/1200/512` | `maxAllocatedBytes` | 7655 | 7703 |
| `runtime/client_json_production_details_completed_building/1200/64` | `maxAllocatedBytes` | 7655 | 7703 |
| `runtime/client_json_production_details_project/1200/1` | `maxAllocatedBytes` | 6400 | 6448 |
| `runtime/client_json_production_details_project/1200/512` | `maxAllocatedBytes` | 6400 | 6448 |
| `runtime/client_json_production_details_project/1200/64` | `maxAllocatedBytes` | 6400 | 6448 |
| `runtime/client_json_production_details_ranks/1200/1` | `maxAllocatedBytes` | 33696 | 33744 |
| `runtime/client_json_production_details_ranks/1200/512` | `maxAllocatedBytes` | 33696 | 33744 |
| `runtime/client_json_production_details_ranks/1200/64` | `maxAllocatedBytes` | 33696 | 33744 |
| `runtime/client_json_production_details_ranks_cached/1200/1` | `maxAllocatedBytes` | 27108 | 27156 |
| `runtime/client_json_production_details_ranks_cached/1200/512` | `maxAllocatedBytes` | 27108 | 27156 |
| `runtime/client_json_production_details_ranks_cached/1200/64` | `maxAllocatedBytes` | 27108 | 27156 |
| `runtime/client_json_production_details_unit/1200/1` | `maxAllocatedBytes` | 7992 | 8040 |
| `runtime/client_json_production_details_unit/1200/512` | `maxAllocatedBytes` | 7992 | 8040 |
| `runtime/client_json_production_details_unit/1200/64` | `maxAllocatedBytes` | 7992 | 8040 |
| `runtime/client_json_production_details_wonder/1200/1` | `maxAllocatedBytes` | 7424 | 7472 |
| `runtime/client_json_production_details_wonder/1200/512` | `maxAllocatedBytes` | 7424 | 7472 |
| `runtime/client_json_production_details_wonder/1200/64` | `maxAllocatedBytes` | 7424 | 7472 |
| `runtime/client_json_production_idle/1200/1` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_idle/1200/512` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_idle/1200/64` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_project/1200/1` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_project/1200/512` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_production_project/1200/64` | `maxAllocatedBytes` | 62181 | 62229 |
| `runtime/client_json_reachable/1200/1` | `maxAllocatedBytes` | 16208 | 16256 |
| `runtime/client_json_reachable/1200/512` | `maxAllocatedBytes` | 11648 | 11696 |
| `runtime/client_json_reachable/1200/64` | `maxAllocatedBytes` | 11648 | 11696 |
| `runtime/client_json_snapshot/1200/1` | `maxAllocatedBytes` | 11401 | 11449 |
| `runtime/client_json_snapshot/1200/1` | `maxPayloadBytes` | 4781 | 4849 |
| `runtime/client_json_snapshot/1200/512` | `maxAllocatedBytes` | 801796 | 801844 |
| `runtime/client_json_snapshot/1200/512` | `maxPayloadBytes` | 275016 | 275084 |
| `runtime/client_json_snapshot/1200/64` | `maxAllocatedBytes` | 102504 | 102552 |
| `runtime/client_json_snapshot/1200/64` | `maxPayloadBytes` | 38018 | 38086 |
| `runtime/client_json_turn_submit_partial/1200/1` | `maxAllocatedBytes` | 28310 | 28446 |
| `runtime/client_json_unit_logistics_options/1200/1` | `maxAllocatedBytes` | 4520 | 4568 |
| `runtime/client_json_unit_logistics_options/1200/512` | `maxAllocatedBytes` | 4520 | 4568 |
| `runtime/client_json_unit_logistics_options/1200/64` | `maxAllocatedBytes` | 4520 | 4568 |
| `runtime/client_json_worker_options/1200/1` | `maxAllocatedBytes` | 4528 | 4576 |
| `runtime/client_json_worker_options/1200/512` | `maxAllocatedBytes` | 4528 | 4576 |
| `runtime/client_json_worker_options/1200/64` | `maxAllocatedBytes` | 4528 | 4576 |
| `runtime/runtime_dispatch_accepted/1200/1` | `maxAllocatedBytes` | 869718 | 869758 |
| `runtime/runtime_dispatch_hidden_noop/1200/2` | `maxAllocatedBytes` | 867487 | 867527 |
| `runtime/runtime_open/1200/1` | `maxAllocatedBytes` | 106290 | 106330 |
| `runtime/runtime_turn_kick_participant/1200/1` | `maxAllocatedBytes` | 24150 | 24190 |
| `runtime/runtime_turn_submit_partial/1200/1` | `maxAllocatedBytes` | 22427 | 22467 |
| `runtime/runtime_turn_timeout_finalization/1200/1` | `maxAllocatedBytes` | 75927 | 75967 |
| `runtime/turn_replay_verify/1200/1` | `maxAllocatedBytes` | 322762 | 322882 |

Validation: both reports pass the reviewed gate. Eight negative controls still
reject signature drift, unknown/missing workloads, smaller sample counts and
structural budget regressions. Reports used during review:
`/tmp/aonw-victory-guidance-performance-a.json` and
`/tmp/aonw-victory-guidance-performance-b.json`.
