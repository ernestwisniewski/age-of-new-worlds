# Defending older cities after expansion

A local defender reduced time without cover at other cities and
preserved the early settler gains. City losses stayed level in the
paired observations. Across 4,160 games the first planner won 48
more times and switching planning order reversed 24 more results.
Keep this policy under review before merging.

## The first ten turns

The [deployment trials](expansion-initiative.md) saved southern settlers
that had been dying before their first order. Three of them founded a
city at (2, 6) on turn 34. To see what happened next, follow each
player's third foundation from the accepted `cityFounded` event
through the end of turn **T + 10**. Use the original founder even if
the other player submitted the order that settled the round.

Each `consolidation` entry contains two kinds of evidence.

- The verified replay gives the first direct attack on the city,
  capture, destruction and claims made by that city. Keep the first
  attack and loss of any other city belonging to this player separately.
  Count events in order, including events later in the founding turn.
  An attack on a stationed unit is a unit attack. A recapture cannot
  restart the observation period.
- A simulation copy gives each owner a view after settlement, before
  either player issues new orders. The founding turn supplies the
  baseline. The next ten views show the third city and the rest of the
  owner's cities. Territory includes each center once. A military unit
  on or next to a center counts as cover, independent of its assigned
  job. Patrols are visible enemy military units within three hexes.

Count one observation per city and round. A patrol can be near two
cities. For cover and territory comparisons, require all ten following
rounds to have settled. A terminal view with `settled=false` cannot
complete a window. Keep verified events even in shorter games. After
the original owner loses the third city, `third` is null. A recovered
city contributes to total territory but stays out of both cover counts.

## When to hold a defender

The planner only knows relative founding order. The ten turns above
are a measurement period. For the decision, require fog, three cities
with known origins founded by the player and no buildings in the newest
one. This condition can last well beyond ten turns.

When two or more visible enemy military units are three hexes from an
older center and none is closer, hold one ready ground defender already
at that center or next to it. Prefer the center and break ties by unit
ID. Leave units with orders, existing assignments, artifact cargo or
settlers alone. When the enemy closes in, the usual garrison logic
takes over. The extra post applies to movement selection. Production,
combat and artifact orders retain their existing priorities.

The rule is independent of seed, seat and planning order.
In 480 pilot games from the balance and departure suites, restricting
the hold to a center guard under multiple patrols added
17 northern wins. Keeping a reserve near the newest city under any
patrol added two captures of that city. Allowing an adjacent defender
at an older city when the nearest patrols were three hexes away cut
reversals from 116 to 112. Treat these 480 games as exploratory.

## Three openings

On the original seats with the north planning first, all three new
cities kept three tiles and southern territory stayed at 16 through
turn 44. None of the three cities received a direct attack in that
window. The north had already hit (1, 3) earlier on turn 34, before
the third foundation.

| World | First different order between policies | Old result | New result |
| --- | --- | --- | --- |
| 1919 | Turn 44, warrior stays at (4, 4) instead of moving to (5, 2) | North, score on 180 | South, domination on 172 |
| 2926 | Turn 74, warrior skips a move to (3, 3) | North, domination on 106 | North, domination on 106 |
| 3002 | Turn 61, warrior skips a move to (5, 2) | South, domination on 137 | South, domination on 140 |

Switching only the planning order on the original seats kept the
command streams unchanged between policies for all three worlds.
After swapping seats, the first changed turns with the south planning
first were 79, 56 and 56 respectively. With the north planning first
they were 46, unchanged and 84. On those swapped seats the new policy
also turned two southern wins into northern wins. The local change in cover
on world 1919 therefore needs a wider comparison.

## City defense in 1,120 matches

The new observer reproduced every previous field across the 800
existing games replayed with it. Another 320 games came from new
worlds. Both policies had the same capital production milestones
and second and third founding turns in all 1,120 games. The verified
events gave 1,103 third foundations, including 1,099 complete windows.

| Measure | Previous policy | Local defender |
| --- | ---: | ---: |
| Third cities directly attacked | 212 | 205 |
| Third cities captured / destroyed | 3 / 0 | 3 / 0 |
| Foundations followed by an attack on another city | 163 | 167 |
| Foundations followed by a loss of another city | 4 | 4 |
| Claims by the third city | 95 | 95 |
| Complete windows with more / less territory | 625 / 7 | 623 / 7 |
| Third city rounds without cover among rounds with patrols | 3,866 / 6,363 | 3,854 / 6,367 |
| Other city rounds without cover among rounds with patrols | 3,776 / 20,607 | 3,602 / 20,601 |

Cover improved most for the south when it planned second. Across
those windows, other cities spent 151 of 5,869 rounds with patrols
uncovered, down from 245 of 5,865. The north planning first moved
in the opposite direction, from 1,751 of 4,539 to 1,765 of 4,531.
Treat cover as a position measurement. Windows with an attack on another city
rose slightly. The same seven losses occurred in the same rounds.

## Results across 1,040 Starter worlds

The comparison uses four games per world and 2,080 pairs with the
same opening and opposite planning orders. Every recorded third-city
turn matched. Across the 3,040 games with opening records all second
founding turns also matched. There were no draws.

| Measure | Previous policy | Local defender |
| --- | ---: | ---: |
| Northern wins | 2,233 | 2,255 |
| First planner wins | 2,183 | 2,231 |
| Reversals in 2,080 pairs | 963 | 987 |
| Northern / southern third city by turn 45 | 1,978 / 1,718 | 1,978 / 1,718 |
| By turn 60 | 2,068 / 1,904 | 2,068 / 1,904 |
| By turn 90 | 2,106 / 1,971 | 2,106 / 1,971 |
| Neither player founded a third city | 51 | 51 |
| Games with a settler loss by turn 30 | 52 | 52 |
| By turn 45 | 460 | 453 |
| By turn 60 | 1,159 | 1,143 |
| Reached turn 180 | 941 | 846 |
| Median finishing turn | 124 | 124 |
| Replay-verified commands | 4,032,519 | 3,974,692 |

The first planner won 53.63% of games, up from 52.48%. With the
north planning first, northern wins rose from 1,168 to 1,203. With
the south planning first, northern wins fell from 1,065 to 1,052.
Of the 750 individual winners that changed, 386 changed to north
and 364 to south. Reversals disappeared in 292 pairs and appeared
in 316 others.

By turn 45, 11 games avoided a settler loss and four had a new loss.
By turn 60, the counts were 180 and 164. Across 2,560 games with
recruit traces, eligible settlers rose from 5,052 to 5,058. Deaths
within two turns fell from 159 to 156. All 15 recruits saved by
the previous change retained identical traces. Three more survived
the opponent's first orders and the following turn, in worlds
1520, 3007 and 3212. No new recruit died before its owner's first
order. Total losses before an owner order fell from 52 to 49.

### Sensitivity to world selection

| Measure | Previous 3,840, before | Previous 3,840, after | New 320, before | New 320, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 2,048 | 2,073 | 185 | 182 |
| First planner wins | 2,018 | 2,059 | 165 | 172 |
| Reversals | 892 | 907 | 71 | 80 |
| Games with a loss by turn 45 | 419 | 413 | 41 | 40 |
| By turn 60 | 1,070 | 1,064 | 89 | 79 |

Repeat the [paired bootstrap](expansion-initiative.md#sensitivity-to-world-selection)
with 1,040 sorted worlds, 10,000 resamples and seed 3301. Retain all
four games of each drawn world for both policies. Use pairs for the
reversal denominator and individual games elsewhere.

| Change in percentage points | Observed | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | +0.53 | −0.79 to +1.80 |
| First planner wins | +1.15 | −0.17 to +2.45 |
| Reversals | +1.15 | −1.01 to +3.32 |
| Games with a loss by turn 45 | −0.17 | −0.36 to 0.00 |
| By turn 60 | −0.38 | −1.27 to +0.50 |

These intervals include zero. All cohorts come from one map.
The 40 Dravonia comparisons matched exactly. In the 160 extra
discovery games, northern wins moved from 74 to 73 and first
planner wins from 76 to 71. The 25 full matches across five maps
again ended in 20 score wins, four domination wins and one conquest.
The new runs verified 79,374 commands in those matches.

## Reproduction

Use `7bf17f66` for the previous policy with the new observations and
`2c2f83c8` for the defender change. Compare normal fog, fixed countries,
both seat assignments and both simultaneous planning orders. Match on
`seed`, `swappedStarts` and `secondPlanner`. The first authored start
is north. The new worlds use seeds 3501–3540 and 3601–3640.

```sh
make test-expansion-consolidation test-expansion-balance
make test-expansion-departure test-expansion-initiative
make test-expansion-exits test-expansion-routing
make test-expansion-safety test-founder-protection test-settler-defense
make test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

The first two lines give 1,120 matches with detailed city views
under both policies. The first four give 2,560 games with recruit
traces. The fifth adds 480 openings. Use only the 160 ordinary
geography games and 320 each for access, scouting and timing in
the overall comparison. Keep extra discovery, Dravonia and the
five-map controls separate.

For the summary, select `thirdCityByStart`, then `first` or `second`,
then `consolidationByPlanningOrder`. The inner order is relative
to the selected start. `tenTurns` covers complete windows.
`withoutCover` is a subset of `withPatrol`. For an individual city,
inspect `consolidation` by owner and compare `rounds[0]` with
`rounds[10]`. To see who was defending before an attack, inspect
the preceding round.

## Follow-up

The [city relief trials](expansion-relief.md) revisit the following
cases and measure when returning to the center is still possible.

Look at the handoff between a center guard and adjacent reserves.
Across all 2,560 games with detailed observations under the new
policy, 10 third cities were captured and 11 windows recorded a first
loss elsewhere. In all 21 cases the center was empty a round earlier.
In 13 there was still a military unit next to it. In 18 the owner
planned second.

Start with worlds 1934, 2911 and 2936 on swapped seats with the north
planning first. The southern city at (1, 3) had a center guard on turn
64 and only an adjacent unit on turn 65. The north struck on 66 and
the city fell on 67. Compare with 3516 and 3520, where the southern
third city at (0, 3) fell on turn 46 after several rounds without any
nearby cover. Check guard casualties, legal steps, other orders and
the time available to send a replacement before changing priorities.

On the original seats with the north planning first, 2926 and 3002
had identical accepted commands through order 356, even though
different players eventually won. Order 357 on turn 54 sent the
southern warrior from (1, 3) to (1, 4) for the Temple Reliquary
in 2926 and to (0, 4) for the Merchant's Seal in 3002. Both returned
the artifact to (1, 3) on turn 56. On a second trip, the warrior
stored an artifact at (2, 6) on turn 61 in 2926 and on turn 59 in
3002. The north struck (1, 3) on turn 61 in 2926.

Track when a defender leaves for excavation, who replaces it and
how long it takes to deposit the artifact. Compare city attacks,
captures and cultural progress across swapped seats and both orders.
Isolate these decisions before changing artifact priorities. The two
worlds alone cannot establish what decided either match.
