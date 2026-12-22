# Routing settlers after the first survey

In 2,880 paired Starter games the new move cut the gap in third
cities by turn 45 from 476 to 180 games. Settler losses by that turn
fell from 540 games to 471. The north won 50.1% of games. The first
planner won 51.4%, up from 50.0%, and the median finish moved from
turn 119.5 to 122.

## One adjacent destination

The [timing trials](expansion-timing.md) showed that a survey could
reveal a single site with space for only two claims. The usual
third-city movement policy requires three known free neighbors.
Ordinary movement could then take the settler back toward an opponent.

With exactly two cities under fog, a settler can use that lone site
as a direction when the site is unoccupied and clear of known attacks
and patrol pressure. The destination must be an adjacent, visible,
reachable tile closer to the site by hex distance. The settler stops
short of the site. It avoids occupied and threatened tiles, tiles
next to rivals and destinations that would bring it closer to even
one visible enemy military unit. Cost and coordinates break ties.

These checks apply to the destination. The engine chooses the path
and the planner uses the next view to reconsider the site. If no
step qualifies, ordinary movement is still available. The AI keeps
the existing size threshold for selecting city destinations. The
engine still decides whether a unit can found at its current position.

Two games with authored starts illustrate the difference.

- On seed 1511 the north planned first. On turn 36 the southern
  settler at (5, 5) saw only (3, 6). It moved to (4, 6), discovered
  one more tile and founded at (2, 6) on turn 37. Previously the
  settler died on turn 43 and a replacement founded on turn 65.
- On seed 1917 the south planned first. Its settler founded on turn
  34. Previously it returned to (6, 4) without discovering terrain,
  died on turn 39 and a replacement founded on turn 59.

## Return trips through turn 45

The observer groups ready turns by settler after the second city,
through the turn of the third city or turn 45, whichever comes first.
A return means the same unit went from A to B and back to A on three
consecutive turn starts with no increase in discovered tiles. A
small-site return requires the same sole candidate with two known
free neighbors at all three stops. A clear candidate was unoccupied
and unexposed at every stop. It may still lack a safe path.

| Games with a return in 1,280 traced games | North before → after | South before → after |
| --- | ---: | ---: |
| Any return | 207 → 207 | 287 → 123 |
| Single small site | 2 → 2 | 217 → 49 |
| Clear single small site | 0 → 0 | 172 → 3 |
| Single small site, north plans first | 0 → 0 | 125 → 40 |
| Single small site, south plans first | 2 → 2 | 92 → 9 |

Each row counts a game once per position. Counting overlapping
three-turn windows instead gives 646 → 128 southern small-site
returns. In 46 of the remaining 49 games the site was exposed during
at least one such return. All 46 involved (0, 3). The other three
involved (3, 6).

## Results on the 80 new worlds

The routing target covers seeds 2701–2740 and 2801–2840, each with
both seat assignments and both planning orders. These 320 games
are included in the larger totals below.

| Measure | Timing policy | Routing policy |
| --- | ---: | ---: |
| Northern wins | 140 | 141 |
| First planner wins | 146 | 153 |
| Southern small-site returns, games | 60 | 19 |
| Northern / southern third city by turn 45 | 156 / 87 | 150 / 125 |
| Games with a settler loss by turn 45 | 53 | 46 |
| By turn 60 | 113 | 104 |
| Score finishes | 51 | 54 |
| Median finishing turn | 112.5 | 112.5 |

## Combined comparison

The full set contains 720 Starter worlds and 1,440 pairs with
opposite planning orders. A reversal means that switching the
planning order changed the winner on the same world with the same
seats. A loss counts a game once if either player lost a settler by
the specified turn.

| Measure in 2,880 games | Timing policy | Routing policy |
| --- | ---: | ---: |
| Northern wins | 1,438 | 1,442 |
| First planner wins | 1,440 | 1,480 |
| Draws | 0 | 0 |
| Reversals | 652 | 636 |
| Both second cities by turn 25 | 2,874 | 2,874 |
| Northern / southern third city by turn 45 | 1,379 / 903 | 1,353 / 1,173 |
| By turn 60 | 1,436 / 1,202 | 1,407 / 1,340 |
| By turn 90 | 1,468 / 1,317 | 1,438 / 1,371 |
| Neither player founded a third city | 72 | 45 |
| Games with a loss by turn 30 | 110 | 110 |
| By turn 45 | 540 | 471 |
| By turn 60 | 1,072 | 976 |
| Games reaching turn 180 | 579 | 593 |
| Median finishing turn | 119.5 | 122 |
| Replay-verified commands | 2,738,894 | 2,742,927 |

By turn 45, 74 games avoided a previous loss and five recorded a
new one. By turn 60 the corresponding counts were 162 and 66.
Northern expansion slowed slightly. By turn 45 the south gained
270 third cities and the north lost 26.

| Measure in 1,440 games per order | North plans first | South plans first |
| --- | ---: | ---: |
| Northern wins | 719 → 741 | 719 → 701 |
| Northern third city by turn 45 | 520 → 521 | 859 → 832 |
| Southern third city by turn 45 | 482 → 628 | 421 → 545 |
| Games with a loss by turn 45 | 422 → 373 | 118 → 98 |
| By turn 60 | 681 → 624 | 391 → 352 |
| Games reaching turn 180 | 253 → 271 | 326 → 322 |
| Median finishing turn | 117 → 121.5 | 124 → 123 |

The 1,760 opening games that report the victory condition had
341 → 351 score finishes. With the north planning first the count
rose from 152 to 165. With the south planning first it fell from
189 to 186. Across both orders 83 games went from domination to
score and 73 went the other way. Second city turns were unchanged
in all 1,760 comparisons.

## Controls

In the 160 geography pairs, we also revealed the map after both
players founded their second city. This raised the count of northern
third cities by turn 45 from 67 to 69 and reduced the southern
count from 72 to 32. Games with a loss by turn 60 went from 54 to 75.
Only ordinary runs enter the totals.

All 40 Dravonia records matched the previous policy. Both sides
founded third cities by turn 45 in every game. A separate set of
25 full matches on five maps verified 78,345 commands, with 20
score finishes, four domination wins and one conquest.

## Reproduction

Use `3b6fafb1` for the timing policy with the new observer. The
routing policy is `0ff951e1`. Commit `4b1668e6` adds per-order
summaries and the second regression case. Repeating the 320 routing
games after that change reproduced every individual game record.

```sh
make test-expansion-routing
make test-expansion-safety test-founder-protection test-settler-defense
make test-expansion-balance test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

Match rows by seed, swapped starts and second planner. The first
start is north. The second is south. The six opening targets from
expansion safety through Starter openings add 1,440 games.
Geography contributes 160 ordinary games. Access, scouting and
timing add 320 each. Keep Dravonia, extra discovery and full
matches separate.

The routing target prints a summary per 40 worlds. Read
`thirdCityByStart` → `first` or `second` → `returnsByTurn45`
for games, small-site games, clear small-site games and overlapping
small-site windows. The older `backtrackedByTurn45` field requires
zero candidates throughout. In `firstStartByPlanningOrder`,
`first` means the north planned first and `second` means the south
planned first. Each `outcomes` block reports both positions, score
finishes and games with losses by turn 45 or 60.

## Follow-up

The [departure trials](expansion-departure.md) track the first two
turns after a settler leaves production.
In the 1,760 opening games the north lost a settler by turn 45 in
186 games when planning first and 47 when planning second. The
first group includes 54 losses on turn 30 and 72 on turn 32.
In all 126 cases the second city trained the first settler after
expansion. The same unit died on the same turn under both policies.
In 86 cases the loss preceded any recorded settler movement after
the second city. In the other 40 the unit had moved.

On seed 2704 with authored seats and north planning first, a
settler completed on turn 31. It began turn 32 on (6, 2), two
hexes from a patrol, and died that turn. Record the spawn tile,
visible threats, safe exits and actual moves before the first
attack. Compare protection at the producing city with a change
to the first move. Preserve production timing in the control and
track the first planner's win share and score finishes.
