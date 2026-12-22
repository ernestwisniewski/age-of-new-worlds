# Protecting settlers as they leave production

Across 3,200 Starter games, the number with a settler loss by turn
45 fell from 527 to 365 (30.7%). The north won 52.9% of games, up
from 49.8%. The first planner's share rose from 51.4% to 53.1% and
the median game lasted four turns longer. The survival gain came
with a larger advantage for the north, especially when planning first.

## What the planner can do

The [routing trials](expansion-routing.md) identified 126 northern
losses on turns 30 and 32. The north planned first in all 126
games. In 86 of them there was no recorded settler movement after
the second city before the loss.

When the city center is occupied, the engine looks for an available
neighbor and then checks the city's other controlled tiles. A
recruit can start with a patrol two hexes away even if the current
attack overlay is clear. Two changes apply to players with exactly
two cities under fog.

- During ordinary movement, keep eligible reserves already adjacent
  to a city training a settler in place when a visible enemy military
  unit is within three hexes of the center. Preserve existing city
  posts. Keep combat and artifact choices separate. When the engine
  reports a completed unit waiting for space, allow those reserves
  to move. A test covers a city with a single land exit.
- A settler on safe friendly ground can skip ordinary movement
  when every known site is occupied or exposed. This applies even
  after the first two turns. Reassess after other units act. If a site is
  safe, use the existing approach policy. With no known sites, the
  settler can still survey.

Production priorities, queue contents, deployment order, attack
rules and fog remain under their existing policies. Neither rule
uses the starting position, map, seed or planning order.

## Observation window

Track the first settler completed after the player founded a second
city and before it founded a third. Require completion by turn 43
so the next two turns fit within the observation window through
turn 45. A replacement or a spare settler can own other milestones
in `thirdExpansion`. The `newSettlers` record follows the produced
unit ID, including across replay segments.

- `spawn` is the ready position observed before the owner's first
  decision on the turn after production. A production event has
  no coordinates. Missing observations stay null. The unit may have
  died before its owner planned.
- The corresponding `settlers` → player → `thirdStops` row records
  visible patrol positions, the immediate attack overlay and
  `safeExits`. These exits are visible, reachable, empty destinations
  outside the attack overlay and more than two hexes from visible
  military units. A safe destination does not guarantee survival.
- Replay events give actual moves in order until the first attack,
  the first attack turn and any loss in the two-turn window.
  The observer stops following a killed unit even if the ID is
  reused. Losses without a move refer to moves before the attack.

## Comparing the choices

On seeds 1501–1580, 320 games tested each rule alone and together
before the exception for blocked production. All runs used the
same production policy and both seat assignments and planning orders.

| Measure | Routing | Wait only | Reserve only | Both |
| --- | ---: | ---: | ---: | ---: |
| Games with a loss by turn 30 | 10 | 6 | 6 | 6 |
| By turn 45 | 54 | 48 | 42 | 40 |
| By turn 60 | 105 | 105 | 82 | 83 |
| Third city by turn 45, north / south | 130 / 151 | 128 / 151 | 133 / 154 | 133 / 154 |
| Northern wins | 147 | 146 | 170 | 169 |
| First planner wins | 165 | 158 | 172 | 169 |
| Score finishes | 61 | 57 | 76 | 74 |
| Median finishing turn | 119 | 118 | 126.5 | 126 |

The reserve accounted for most of the reduction in losses and most
of the increase in northern wins. Waiting alone helped earlier in
the game but left the turn 60 loss count unchanged. The final policy
allows reserves to leave when production is blocked and applies the
hold only to ordinary movement. On the same seeds it gave 40 games
with a loss by turn 45, 82 by turn 60, 166 northern wins and 170
first-planner wins. Only that final run enters the combined results.

## First two turns on 160 worlds

The 320 routing games and the 320 new departure games were run
with the same observer under both policies. Each position planned
first in 320 games. Compare the northern first recruit when the
north planned first.

| Northern recruit, north plans first | Routing | Departure |
| --- | ---: | ---: |
| Completed by turn 43 | 311 | 309 |
| Observed on the next turn | 311 | 309 |
| Inside the current attack overlay | 111 | 18 |
| Visible military unit within two hexes | 151 | 134 |
| No safe exit in the first view | 49 | 38 |
| Lost on the next turn | 25 | 20 |
| Lost on the following turn | 27 | 6 |
| Lost in either turn | 52 | 26 |
| Lost without moving before the attack | 25 | 26 |

Most of the gain came on the second turn. Losses without a move
before the attack remained a problem. The drop in direct exposure
was also much larger than the drop in nearby patrols.

| Recruits lost in the first two turns | North plans first | South plans first |
| --- | ---: | ---: |
| North | 52 → 26 | 3 → 3 |
| South | 7 → 13 | 0 → 0 |

The 13 southern losses with the north planning first had no
next-turn observation of the recruit. All 13 occurred on the turn
after production. A change to the settler's first movement decision
alone cannot cover cases where it never gets a decision.

### Three openings with authored seats and north planning first

- Seed 2704. The unit completed on turn 31 and appeared at (6, 2).
  There was no visible safe exit at the start of turns 32 or 33.
  It survived and moved to (5, 1) during turn 33. The same unit
  founded the third city on turn 37. Previously it died on turn 32
  and a replacement founded on turn 78.
- Seed 2718. Both policies completed the unit on turn 28. Previously
  it started at (5, 2), moved to (4, 1) and then to (4, 2) before
  dying on turn 30. It now starts at (4, 1) and founds on turn 31.
- Seed 2914. The unit still starts at (6, 2) with no safe exit.
  The attack overlay is clear and the nearest patrol is two hexes
  away. The loss moved earlier, from turn 40 to turn 32. Neither
  policy completed a third city for the north.

## The 80 new worlds

Seeds 2901–2940 and 3001–3040 use both seat assignments and both
planning orders. These 320 games are included in both the 640-game
observation above and the full comparison below.

| Measure | Routing | Departure |
| --- | ---: | ---: |
| Northern wins | 153 | 165 |
| First planner wins | 165 | 165 |
| Games with a settler loss by turn 30 | 14 | 2 |
| By turn 45 | 56 | 37 |
| By turn 60 | 106 | 91 |
| Northern / southern third city by turn 45 | 122 / 153 | 118 / 148 |
| Score finishes | 68 | 74 |
| Median finishing turn | 118.5 | 122 |

## Combined results

The comparison uses 800 Starter worlds with both seat assignments
and both simultaneous planning orders. A loss counts a game once
when either player loses a settler by the stated turn. A reversal
means the winner changed when the planning order switched and the
seats stayed fixed.

| Measure in 3,200 games | Routing | Departure |
| --- | ---: | ---: |
| Northern wins | 1,595 | 1,692 |
| First planner wins | 1,645 | 1,700 |
| Draws | 0 | 0 |
| Reversals in 1,600 pairs | 697 | 740 |
| Northern / southern third city by turn 45 | 1,475 / 1,326 | 1,516 / 1,312 |
| By turn 60 | 1,536 / 1,516 | 1,581 / 1,458 |
| By turn 90 | 1,572 / 1,550 | 1,614 / 1,507 |
| Neither side founded a third city | 49 | 49 |
| Games with a loss by turn 30 | 124 | 44 |
| By turn 45 | 527 | 365 |
| By turn 60 | 1,082 | 892 |
| Reached turn 180 | 667 | 704 |
| Median finishing turn | 122 | 126 |
| Replay-verified commands | 3,048,676 | 3,056,226 |

| Measure in 1,600 games per order | North plans first | South plans first |
| --- | ---: | ---: |
| Northern wins | 820 → 896 | 775 → 796 |
| Northern third city by turn 45 | 559 → 638 | 916 → 878 |
| Southern third city by turn 45 | 711 → 686 | 615 → 626 |
| Games with a loss by turn 45 | 420 → 273 | 107 → 92 |
| By turn 60 | 693 → 515 | 389 → 377 |
| Reached turn 180 | 301 → 287 | 366 → 417 |
| Median finishing turn | 121 → 122 | 122.5 → 131 |

By turn 45, 250 games avoided a loss and 88 recorded a new one.
By turn 60 those counts were 451 and 261. The gap between the
north and south in third cities founded by turn 45 widened from
149 games to 204. The north won 56% of games when planning first
and 49.75% when planning second.

### Revisiting the original losses

In the original 126 cases the recruiting city, unit ID and completion
turn stayed the same. In 72 of those games the north avoided a loss
through turn 45. It still lost a settler in 54 games by turn 45 and
59 by turn 60. The north founded a third city by turn 45 in 99 of
these games, up from 59.

Adding the new worlds brings the opening sample to 2,080 games.
Neither side's second-city timing changed in any of them. When
the north planned first, northern losses on turn 30 fell from 66
to 14 and those on turn 32 from 82 to 57. Of the 71 remaining
games with a loss on either turn, 57 also had one on either turn
under routing.

These opening games also report victory types. Score finishes rose
from 419 to 442 as 233 games changed from domination to score and
210 changed in the other direction. Score finishes fell from 193
to 178 when the north planned first and rose from 226 to 264 when
the south planned first. The full sample reports games reaching
turn 180 separately.

### Controls

- Charting the map after the second cities on 160 Starter games
  changed northern / southern third cities by turn 45 from 67 / 74
  to 61 / 41. Games with a loss by turn 60 rose from 44 to 74.
  Only ordinary discovery enters the combined results.
- All 40 Dravonia records matched routing. Both players founded
  a third city by turn 45 in every game.
- The separate 25 full matches across five maps verified 79,917
  replay commands. Score decided 22 games, domination decided two
  and conquest decided one.

## Reproduction

Use `586e40c1` for the routing policy with the new observer. Commit
`0416c021` introduces both decisions, `ca35352c` adds per-order
summaries and regression cases, and `98965c3b` limits the reserve
rule to ordinary movement and releases it on blocked deployment.

```sh
make test-expansion-departure test-expansion-routing
make test-expansion-safety test-founder-protection test-settler-defense
make test-expansion-balance test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

Pair individual results by seed, swapped starts and second planner.
The first start on Starter is north and the second is south.
The first three commands give 2,080 opening games, including 1,600
with third-city stops. The ordinary geography runs add 160 games.
Access, scouting and timing add 320 each. Keep extra discovery,
Dravonia and the full-match tests separate.

For the 640 games on the first line, read `thirdCityByStart` →
`first` or `second` → `newSettlersByPlanningOrder`. In this block
`first` means that the selected position planned first. Compare
`finishedByTurn43` with `observedNextTurn` before using the counts
of immediate threats and missing safe exits. The two-turn loss
counts include units lost before observation.

The departure run records individual recruits in 1,600 games.
Recounting those records independently reproduced all 40 summary
blocks by starting position and planning order.

## Next comparison

When the north planned first, all 68 northern recruits lost within
two turns of completion had no move before the first attack.
Their first observed positions were (6, 2) in 50 games, (5, 1)
in 14 and (5, 2) in four. In the same planning order, 37 of the
38 southern losses had no ready observation on the next turn.

Compare the exits at turn start with the exits after nearby guards
act and before the planner submits its orders. Start with seeds
2704 and 2914. Separate recruits that never get a decision from
those that wait despite a safe exit. Keep production fixed and
check both planning orders for losses, win rates and game length.
