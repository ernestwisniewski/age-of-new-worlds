# Settler exits during simultaneous planning

Moving sheltered settlers farther from approaching patrols reduced
games with a settler loss by turn 45 from 411 to 400 on Starter.
By turn 60 the count rose from 992 to 994. Northern wins fell from
53.38% to 52.56% and first-planner wins from 53.27% to 52.44%.
Changing the planning order still reversed the winner in 828 of
1,760 pairs.

## When a path opens

The [departure trials](expansion-departure.md) found 68 northern
recruits lost before moving in their first two turns when the north
planned first. The opening view alone cannot tell whether a guard
stepped aside in time or whether the settler declined a safe exit.

The planner already reconsiders movement after each command. A hold
excludes the settler from ordinary movement for a single decision.
In particular, a reserve that moves later in the turn can free a
tile for a waiting settler. The planner still assigns at most one
movement destination to each unit during a request.

For a player with two cities under fog, the new fallback applies
to a sheltered settler with no known city site. First try the
existing survey move. If that fails and the nearest visible patrol
is three hexes away, look for a visible, reachable and unoccupied
friendly tile farther from the nearest patrol. Exclude city centers,
attack targets and tiles adjacent to a rival. Maximize the minimum
distance to visible military units, then prefer lower movement cost
and coordinates. A hidden patrol cannot trigger the move.

City posts, production, deployment order, combat and visibility
rules are unchanged. The decision uses the player's current view
regardless of map, seed, starting position and planning order.

## Recording the decision

For a ready settler with two friendly cities, record the first
movement or founding order. For a wait, stop immediately before
submission. Exclude the final submit for both players because the
last submission can resolve the entire round.

Replay the commands preceding this point in one call on a simulation
clone with the same planner configuration and profile. This keeps
the set of units already moved within the turn. Verify the session
stamp against the last observed command before sampling the player's
view. For an empty prefix reuse the starting observation.

The paired records are in `settlers` → player → `thirdStops`. Each
`decision` gives the action, earlier friendly military moves, visible
patrol distance, immediate pressure and safe exits. Here an exit is
a visible, reachable, empty destination outside the attack overlay
and more than two hexes from visible military units. It can still
be unfit for founding. A patrol can also move before the next turn.

The per-recruit summary uses the first settler produced after the
second city and before the third, completed by turn 43. It follows
the same unit through the next two turns. A loss before the first
ready view counts in the per-unit totals. Only observed turns with
a decision enter the exit counters.

## Four openings

All four use the authored positions with the north planning first.

- Seed 2704. The northern settler at (6, 2) had no safe destination
  at the start of turns 32 and 33. On turn 32 the path stayed
  blocked. On turn 33 a warrior vacated (5, 1), opening that tile
  and (4, 1). The settler moved to (5, 1) and founded on turn 37.
- Seed 2914. Two northern warriors moved on turn 32. The settler at
  (6, 2) still had no safe exit and died that turn under both policies.
- Seed 2926. The south completed its settler on turn 32 and lost it
  on turn 33 before a ready observation. There was no recorded
  departure decision to improve.
- Seed 3021. The northern settler at (5, 1) had five safe exits,
  no known city site and a patrol three hexes away. It previously
  waited and died on turn 41. It now moves to (3, 0) on turn 40 and
  survives. The north still finishes without a third city.

## Choosing the rule

On seeds 1901–1940, allowing reserves to move freely whenever the
recruiting center was empty reduced northern wins from 90 to 77 in
160 games. Games with a settler loss by turn 45 rose from 12 to 16.
Sending a reserve into an empty center on the final production turn
also increased that count, to 17. Both experiments kept existing
guard assignments.

On seeds 1501–1580, releasing reserves facing a patrol three hexes
from an empty center reduced first-planner wins from 170 to 156 in
320 games. Games with a loss by turn 45 rose from 40 to 47 and by
turn 60 from 82 to 99. The current policy keeps recruitment cover.

In a separate trial on those 320 games, moving away on friendly
ground even when all known sites were blocked yielded 155 northern
wins and 165 first-planner wins, down from 166 and 170. Games with
a loss by turn 45 fell from 40 to 38, but the count by turn 60 rose
from 82 to 83. We restricted the fallback to turns without a known
site to preserve the existing wait for a blocked site.

The comparison below isolates one more choice. Both versions use
the same fallback. The intermediate version permits a retreat into a
city center. The final version leaves centers free for defenders and
new production. These restrictions apply only to the fallback. The
ordinary approach to a site can still go through a center, as in
seed 2704.

## All 3,520 Starter games

Each of the 880 worlds uses both seat assignments and both planning
orders. A loss counts a game once when either player loses a settler
by the stated turn. A reversal means the winner changed between the
two planning orders with the same seats.

| Measure | Departure | Including centers | Excluding centers |
| --- | ---: | ---: | ---: |
| Northern wins | 1,879 | 1,831 | 1,850 |
| First planner wins | 1,875 | 1,857 | 1,846 |
| Reversals in 1,760 pairs | 821 | 835 | 828 |
| Northern / southern third city by turn 45 | 1,661 / 1,458 | 1,661 / 1,464 | 1,661 / 1,464 |
| By turn 60 | 1,730 / 1,616 | 1,730 / 1,622 | 1,730 / 1,622 |
| By turn 90 | 1,764 / 1,672 | 1,764 / 1,682 | 1,764 / 1,682 |
| Neither side founded a third city | 52 | 43 | 43 |
| Games with a loss by turn 30 | 46 | 46 | 46 |
| By turn 45 | 411 | 399 | 400 |
| By turn 60 | 992 | 1,012 | 994 |
| Reached turn 180 | 778 | 788 | 798 |
| Median finishing turn | 126 | 124 | 125 |
| Replay-verified commands | 3,359,462 | 3,409,910 | 3,419,492 |

The same 46 games had losses by turn 30. By turn 45 the change
prevented losses in 22 games and introduced them in 11. By turn
60 those counts were 151 and 153. Of the original reversals, 334
disappeared and 341 new ones appeared. The first planner won both
games in 457 of the final reversal pairs and the second in 371.

### By planning order

| Each group of 1,760 games | North first, before | North first, after | South first, before | South first, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 997 | 968 | 882 | 882 |
| Northern third city by turn 45 | 707 | 707 | 954 | 954 |
| Southern third city by turn 45 | 759 | 765 | 699 | 699 |
| Games with a loss by turn 45 | 307 | 297 | 104 | 103 |
| By turn 60 | 577 | 563 | 415 | 431 |
| Reached turn 180 | 316 | 328 | 462 | 470 |
| Median finishing turn | 120 | 118 | 131.5 | 134 |

### First two turns on 240 worlds

| Measure in 960 games | Departure | Including centers | Excluding centers |
| --- | ---: | ---: | ---: |
| Ready turns observed | 3,462 | 3,462 | 3,462 |
| No exit at turn start | 120 | 121 | 121 |
| An exit opened | 24 | 24 | 24 |
| Moved after an opening | 15 | 17 | 17 |
| Last exit closed | 4 | 5 | 5 |
| Waited with an exit | 1,445 | 1,039 | 1,056 |
| Used a tile vacated by a military unit before the first attack | 43 | 59 | 44 |


Of 3,467 ready turns, five fell outside the two-city observation
window. The new fallback prevented two early losses of stationary
northern settlers in these games, on seeds 3021 and 3036. Most of
the change in waiting occurred when an exit was already available.

## Sensitivity to world selection

The 3,200 earlier games and the 320 new ones disagree on the effect
of the change on the first planner. The extra games also show why
the turn 60 check matters.

| Measure | Earlier, before | Earlier, after | New, before | New, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 1,692 | 1,670 | 187 | 180 |
| First planner wins | 1,700 | 1,664 | 175 | 182 |
| Games with a loss by turn 45 | 365 | 355 | 46 | 45 |
| By turn 60 | 892 | 897 | 100 | 97 |

For a sensitivity check, draw 880 worlds with replacement 10,000
times. Use Python's `random.Random(3101)` and successive calls to
`choices` on the sorted seeds. Keep all four games of each drawn
world together and use the same draws for both policies. Sort the
changes in percentage points and take ranks 250 and 9,750, counting
from one.

| Measure | Change in points | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | −0.82 | −2.59 to +0.91 |
| First planner wins | −0.82 | −2.59 to +0.94 |
| Games with a loss by turn 45 | −0.31 | −0.65 to +0.03 |

All three ranges include zero. The apparent improvement on Starter
needs confirmation on independent worlds and other maps.

## Wider opening traces

Of 6,962 ready turns across the 1,920 final games with detailed
stops, 6,953 had a two-city decision. In 40 cases the settler
moved after an exit opened. All 40 destinations passed the exit
check at decision time. In 36 the settler used a tile just vacated
by a military unit. An independent recount of the individual
observations matched all 120 summary blocks. These cover 960
departure games, 1,920 intermediate games and 1,920 final games.
The runs emitted 60 blocks with exit counters. For the other 60
we recomputed the counters from the recorded stops in both Rust
and Python.

Early recruit losses within two turns of completion fell from 146
to 136 across the 1,920 games. When the north planned first, it
lost 73 recruits, down from 84. Of the 73, 72 had no move before
the first attack. All 72 had no safe exit immediately before
submission. At their last ready turn start, 53 had a patrol one
hex away and 19 had one two hexes away. The 72 started at (6, 2)
in 65 cases, (5, 1) in three and (5, 2) in four.

In that same order, southern losses rose from 50 to 51. Of those
51, 49 had no ready observation. When the south planned first,
both policies lost 11 northern recruits and one southern recruit.

### Returns without discovery

Count games where the same unit returned from B to A after moving
from A to B across three consecutive recorded stops by turn 45
with no change in discoveries. Allowing retreats into centers
raised the southern count from 48 to 83. All 35 extra cases used
(1, 5), (1, 4), (1, 5), as on seed 3110 with the south planning
first. Excluding centers brought the count back to 48. Northern
returns rose from 242 to 246 in both versions.

## Controls

In the 2,400 opening games, both players' second-city turns were
unchanged. Score victories rose from 511 to 528, with 248 changes
from domination to score and 231 in the other direction.

On the 160 geography games, revealing extra terrain after the
second cities changed northern and southern third cities by turn
45 from 67 and 72 to 61 and 41. Games with a loss by turn 60 rose
from 45 to 73. Only the ordinary games enter the Starter totals.

All 40 Dravonia records matched the departure run. Both sides
had a third city by turn 45 in every game. The 25 full matches
across five maps verified 78,870 commands and ended in 20 score,
four domination and one conquest victories.

## Reproduction

Use `2c2401af` for the departure policy with both observations,
`d628f738` for the intermediate policy and `4fab8614` for the final
policy. The per-turn counters were added in `d628f738`. The same
counters can be computed from the individual observations on the
earlier commits.

```sh
make test-expansion-exits test-expansion-departure test-expansion-routing
make test-expansion-safety test-founder-protection test-settler-defense
make test-expansion-balance test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

Pair games by seed, swapped starts and second planner. The first
Starter position is north. The first three commands cover 2,400
openings. Of these, 1,920 have third-city stops. The ordinary
geography control adds 160 games. Access, scouting and timing add
320 each. Keep extra discovery, Dravonia and full matches separate.

The new sample covers seeds 3101–3140 and 3201–3240. The comparison
of individual exit decisions uses all 960 games in the first
command. Replaying the 640 previously measured departure and
routing games reproduced every pre-existing field after removing
the new decision observations.

Read `thirdCityByStart` → `first` or `second` → `newSettlersByPlanningOrder`
→ `first` or `second` → `exitTurns`. The inner order refers to the
selected position. Each ready turn counts once. An opening means
the turn started with zero exits and ended the observation with at
least one. A closure is the reverse. A move onto a military unit's
former tile can also occur when other exits were open from the start.
Use `movesBeforeAttack` to check the destination against the vacated
tile and the safe exits at decision time.

## Next comparison

Start with seed 2926. Trace the time between settler deployment
and the owner's first chance to act. Record the cover available
before production completes, the first opposing orders and the
first attack. Compare with seed 2914, where the owner had a
decision but no safe exit.

Test whether a guard can protect the deployment tile one turn
earlier without blocking the next departure. Keep recruitment and
combat rules fixed. Check losses through turns 45 and 60, reversals
and game length in both planning orders on fresh worlds before
adopting a broader change.
