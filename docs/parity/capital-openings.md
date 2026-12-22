# Capital production and settler safety

On Starter, the median gap between the two capitals' first settler
completions fell from 14 turns to one. The first position founded a
second city by turn 30 in 118 of 160 games, up from zero. Reversing the
planning order changed more winners, even though the second planner's
overall win count moved closer to half.

## A paired comparison on 40 worlds

Run `make test-capital-openings` from the repository root.
The [duels](../../engine/crates/aonw_ai/tests/packaged_ai_start/starter_order.rs)
use seeds 1401–1440, simultaneous turns, ordinary fog and Normal90.
For each world both sides play each starting position. Each assignment
runs in both planning orders with the same initial state. Countries stay
with their players. Resources, artifacts and unit coordinates stay in place.
The first position starts at (2, 1) and the second at (4, 4).

The baseline at `7e856c8e` measures the policy on `main` at `1e71905e`.
At `7cbcb700` the [planner](../game-design/turn-flow-and-action-focus.md#choosing-capital-territory)
prefers a discovered tile with production, then checks the newly connected
options. Both players use the same policy. The engine filters hidden
resources out of founding scores. Unit costs, movement and automatic
city expansion stay unchanged.

| Median turn | First position before | First after | Second position before | Second after |
| --- | ---: | ---: | ---: | ---: |
| Start worker | 2 | 2 | 2 | 2 |
| Finish worker | 14 | 6 | 8 | 7 |
| Start settler | 15 | 7 | 9 | 8 |
| Finish settler | 30 | 12 | 16 | 13 |
| Additional settler ready | 31 | 13 | 17 | 14 |

[Replay records](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events.rs)
track each founding player's original capital across saves and stop
crediting production after capture or destruction. The [survey](../../engine/crates/aonw_ai/tests/packaged_ai_start/settler_visibility.rs)
samples the first additional settler able to act at the start of planning.
All 160 games in each run had both completions and both readiness samples.
The summary groups absolute completion gaps by turns in `workerFinishGaps`
and `settlerFinishGaps`. Missing completions are excluded for each unit
separately. The median worker gap fell from six turns to one.

## Expansion and combat

| Games out of 160 | Before | After |
| --- | ---: | ---: |
| First position has a reachable site at readiness | 2 | 0 |
| Second position has a reachable site at readiness | 160 | 160 |
| First position founds a second city by turn 30 | 0 | 118 |
| Second position founds a second city by turn 30 | 0 | 154 |
| First position ever founds a second city | 99 | 128 |
| Second position ever founds a second city | 159 | 160 |
| First attack kills a settler | 160 | 14 |
| Either side loses a settler by turn 30 | 160 | 53 |
| First position wins | 27 | 63 |
| Second planner wins | 95 | 87 |

Neither side had a reachable, unthreatened site with six disclosed
growth tiles at readiness. Settlers still rely on fallback movement.
The casualty count includes any settler killed in combat. Losses often
came later in the new games. By the end, 156 games had at least one.

| Pairs differing after reversing planning order, out of 80 | Before | After |
| --- | ---: | ---: |
| First worker or settler production milestones | 0 | 0 |
| First executed settler moves after founding | 14 | 0 |
| Turn either player founded a second city, including missing cities | 71 | 80 |
| Winner | 23 | 39 |

In the new games, the second planner won both games of 23 pairs and
the first planner won both games of 16 pairs. The other 41 pairs kept
the same winning player. The first position expanded by the end of
52 games when planning first and 76 when planning second. Quicker
production has left a substantial difference in access to a second city.

## Checks on other worlds

The [earlier Starter sample](settler-visibility.md) covers seeds
1031–1070 and 1201–1240. Across those 320 games, first-position wins
rose from 73 to 133 and games with a settler loss by turn 30 fell from
320 to 103. Results differed between planning orders in 72 of 160 pairs,
up from 47. One of the 72 pairs included a draw. The first position
founded a second city by turn 30 in 82 of 160 games planning first and
140 of 160 planning second.

On Dravonia the first position won 24 of 40 rotation games and 25 of
40 validation games. The second planner won 28 and 21 respectively.
Neither sample had a settler casualty by turn 30. The results depend
on the map and on the chosen worlds.

Seven suites ran 885 games on 22 December 2026. Several reuse worlds.
Replay verification covered 1,203,852 commands. The totals exclude
the baseline, experimental variants and a repeat of the 160 capital
duels that reproduced every per-game record.

| Command | Games | Verified commands |
| --- | ---: | ---: |
| `make test-capital-openings` | 160 | 216,028 |
| `make test-settler-visibility` | 140 | 145,011 |
| `make test-starter-openings` | 320 | 388,005 |
| `make test-start-rotation` | 80 | 132,434 |
| `make test-start-validation` | 80 | 147,244 |
| `make test-starter-order` | 80 | 93,159 |
| `make test-full-matches` | 25 | 81,971 |

The five-map suite covered 12,672 AI turns. Its busiest turn used 20
of 256 commands. Of the 20 AI-only games, 17 ended on score and three
on domination. The five observer games ended four times on score and
once on conquest.

## Next comparison

Trace the interval between the first settler move and the second
founding. Compare the first turn when a player can legally found, the
threats visible at each stop and the first time a patrol blocks the
route. Track which player lost the settler. The current counts alone
cannot identify whose expansion was interrupted or why the results
diverged.
