# Expansion after the second city

On Starter the first position usually has a settler ready but rarely
sees a site for a third city. Waiting on safe friendly ground prevents
most repeated trips and reduces settler losses. The first position
still founds its third city just as rarely, the second position
expands more slowly and the first planner wins more often.

## Paired games

Compare the [settler defense policy](settler-defense.md) with tracing
at `14e3fee3` against the change at `585d38c7`. Run the first six
targets below at both revisions. Each Starter world uses Normal90,
simultaneous planning, ordinary fog and fixed countries. Run each seat
assignment in both planning orders. Match games by `seed`,
`swappedStarts` and `secondPlanner`. The first position starts at
(2, 1) and the second at (4, 4), independent of who plans first.

Run `make test-expansion-balance` for the 40 additional worlds
(seeds 1901 through 1940). They were reserved for checking the rule
after the initial trials. The arrows show the previous outcome followed
by the new one. A loss counts a game once if either player lost a
settler. A reversal means that switching the planning order changed
the winner within a pair. There are 720 pairs in all.

| Measure | Previous 1,280 games | Additional 160 games | All 1,440 games |
| --- | ---: | ---: | ---: |
| First planner wins | 663 → 694 | 81 → 90 | 744 → 784 |
| First position wins | 663 → 672 | 85 → 86 | 748 → 758 |
| Draws | 0 → 0 | 0 → 0 | 0 → 0 |
| Reversals | 303 → 324 | 41 → 36 | 344 → 360 |
| First position second city by turn 30 | 1,276 → 1,276 | 160 → 160 | 1,436 → 1,436 |
| Second position second city by turn 30 | 1,278 → 1,278 | 160 → 160 | 1,438 → 1,438 |
| Games with a loss by turn 30 | 106 → 90 | 22 → 16 | 128 → 106 |
| Games with a loss by turn 45 | 386 → 291 | 56 → 40 | 442 → 331 |
| Games with a loss by turn 60 | 814 → 620 | 111 → 87 | 925 → 707 |
| First position third city by turn 45 | 29 → 29 | 5 → 5 | 34 → 34 |
| Second position third city by turn 45 | 440 → 315 | 52 → 44 | 492 → 359 |
| First position third city by turn 60 | 32 → 32 | 6 → 6 | 38 → 38 |
| Second position third city by turn 60 | 934 → 876 | 114 → 112 | 1,048 → 988 |
| Players founding three cities by match end | 1,238 → 1,212 | 156 → 146 | 1,394 → 1,358 |
| Median final turn | 123 → 116 | 126.5 → 112 | 123 → 116 |
| Domination wins | 1,023 → 1,006 | 137 → 130 | 1,160 → 1,136 |

The capital production milestones and both second founding turns
matched in every game. By turn 45, 207 games avoided an earlier loss,
96 incurred a new one and 235 had a loss under both policies. The first
planner's win rate rose from 51.7% to 54.4%. The gap in third cities
narrowed entirely because the second position founded fewer of them.

## Where the settler can go

The safety, founder protection, settler defense and expansion balance
targets trace 960 of the 1,440 games. Each `thirdExpansion` entry
records the first occurrence of each event between the second and third
foundings. A spare settler can move before the next recruit finishes.
These events can involve different units. Only an actual founding
advances the count. Capturing a city or submitting an order does not.

`settlers[player].thirdStops` samples ready recruits before planning,
from the turn after the second founding through the third founding
turn or turn 45, whichever comes first. The list of `candidates` comes
from the player's city planning query. A reachable site in this table
must be visible, unoccupied, clear of the current attack overlay and
more than two hexes from visible military units. The engine can still
reject a draft there. The `rejection` field describes the current hex.

| By turn 45 | First position | Second position |
| --- | ---: | ---: |
| Ordered a settler | 960 → 960 | 944 → 936 |
| Completed a settler | 957 → 957 | 920 → 908 |
| Had a ready settler | 955 → 955 | 905 → 896 |
| Moved a settler | 910 → 446 | 905 → 864 |
| Saw a planning candidate | 40 → 41 | 704 → 649 |
| Could reach a visible site clear of threats | 34 → 34 | 495 → 429 |
| Backtracked at least once | 787 → 64 | 283 → 3 |
| All backtracking sequences | 4,048 → 115 | 1,080 → 5 |
| Lost a settler before the third founding | 205 → 143 | 136 → 94 |
| Submitted an accepted founding order | 29 → 29 | 338 → 256 |
| Founded a third city | 28 → 28 | 337 → 255 |

All rows count games per position except the sequence count. A sequence
is the same settler moving from A to B and back to A on three consecutive
observations one turn apart, with no candidate and no increase in known
terrain. Sequences can overlap. The `thirdCityByStart` summary added in
`a134bb16` counts games with at least one such sequence. Its loss count
includes the entire opening through turn 45, even outside this window.

On seed 1501, with the original seats and the first position planning
last, the settler alternated between (2, 1) and (3, 0) from turn 34.
The player knew 35 hexes and no sites. The settler now stays at (2, 1).
The [movement rule](../game-design/turn-flow-and-action-focus.md)
only skips ordinary movement for this decision. If another unit reveals
a site or a patrol, the planner can act on the new information.

## Why the first position still struggles

Both policies produced the same second city locations in the traced
games. The first position always founded at (5, 1). In 926 games the
second position founded at (1, 3). With those centers, the first
position had a safe reachable site by turn 45 in **one** game. On
seed 1520, with the original seats and the first position planning
first, the settler moved from (1, 4) and founded at (2, 6) on turn 41.
Among the 34 games with other layouts, the first position had a safe
reachable site in 33 and founded in 27 under both policies.
This association alone cannot separate terrain, visibility and combat.

On seeds 1501 through 1540, accepting as few as two known free
neighbors for the second city brought third cities by turn 45 to
48 versus 44.
It also increased games with a loss by turn 30 from 10 to 22 and
pushed the median final turn from 118.5 to 180. The first position
won 63 of 160 games, down from 77. The opening requirements remain
unchanged.

Allowing a later settler to leave friendly ground when it could reach
safe undiscovered terrain produced 13 first-position third cities
by turn 45 across 480 games on seeds 1501–1540, 1601–1640 and 1701–1740.
Waiting produced the same 13 without an extra movement query.

## Replay checks

The totals below count one run of the new policy. They exclude the
previous policy, exploratory variants and repeated checks.

| Target | Games | Replay-verified commands |
| --- | ---: | ---: |
| `make test-expansion-safety` | 320 | 305,724 |
| `make test-founder-protection` | 160 | 144,853 |
| `make test-settler-defense` | 320 | 303,297 |
| `make test-capital-openings` | 160 | 153,502 |
| `make test-starter-openings` | 320 | 288,552 |
| `make test-expansion-balance` | 160 | 149,307 |
| `make test-settler-visibility` | 140 | 133,709 |
| `make test-full-matches` | 25 | 80,190 |
| `make test-start-rotation` | 80 | 128,066 |
| `make test-start-validation` | 80 | 127,807 |
| `make test-starter-order` | 80 | 77,307 |
| Total | 1,845 | 1,892,314 |

The five-map suite exercised 12,705 AI turns. Its busiest turn used
20 of 256 commands. In the 80 Dravonia rotation and validation games
both positions founded a third city by turn 45 in every game under
both policies.

## Next comparison

On Starter, compare the ordinary view with a test that reveals terrain
only after both second cities exist. Keep the same starting positions
and planning orders. Group the results by second city locations and
record when each player first sees a site, reaches it and can complete
a draft. If more information helps, test scouting by another unit.
If even a revealed site is unreachable, examine the route and the
second city choice. Check first planner wins and settler losses through
turn 60 before adopting the rule.
