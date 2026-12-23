# Reinforcing an exposed third city

When a single patrol threatened two cities, the AI sometimes sent
the closest guard to the intact one. Giving the damaged third city
priority cut early captures of that city from 12 to 3 in 3,680 games
with city events. Losses elsewhere stayed at four. The result was
concentrated in one southern opening.

## Two cities, one patrol

The [relief trials](expansion-relief.md#follow-up) identified eight
southern cities at (0, 3) that fell in the first ten turns after
founding. No adjacent guard was available. All eight games had
swapped seats and the north planning first.

| Turn | Situation in the original games |
| ---: | --- |
| 38 | The south founds its third city at (0, 3). |
| 39 | A northern warrior reaches (1, 3). A southern reserve moves from (4, 3) to (2, 5). |
| 40 | The north attacks (0, 3). At the southern decision the city has 13 of 16 hit points. |
| 40 | The reserve takes the intact older center at (1, 5). |
| 45 or 46 | The north captures (0, 3). |

The attacker at (1, 3) is one hex from the new city and two from
the older one. After spending its movement it has no immediate
attack left. Both cities still trigger the distance alert. Founding
order breaks the tie, giving the older city the closest guard.

On world 3516, the guard at (4, 3) needed two turns to reach the new
city on turn 39. On turn 40, the engine offered a one-turn route
from (2, 5) through (1, 4) and (0, 4). The unit assigned to the new
city at (5, 2) needed four turns. The warrior at (4, 4) was already
holding the capital.

## When the reserve can switch posts

Use the [local cover conditions](expansion-consolidation.md#when-to-hold-a-defender).
Fog is on, the player owns exactly three cities with known origins
founded by that player, and the newest has no buildings. During
movement selection, consider an approaching guard assigned to an
older center. Leave the assignment alone unless all these checks pass.

- The new city is damaged. Its center is empty and no friendly
  military unit is next to it.
- The older city is intact. It has at least one visible military
  threat. Every such enemy is two hexes from it and adjacent to
  the new city. None can currently attack the older center.
- The guard is outside all friendly centers. The older city has
  no stored artifact needed to hold a completed collection.
- The engine lists the new center as reachable now and it passes
  the ordinary movement risk check. Otherwise keep the older post.

The new post affects movement ranking. The planner still evaluates
combat, recovery and artifact orders in their existing order and
reconsiders assignments after a move. It never queues the rest of a
projected route. The decision uses the current player view and the
same reachable tiles as ordinary movement.

## What changed in the replays

In worlds 1560, 1609, 1813, 3516, 3520, 3713, 3721 and 3727 the first
different accepted order was the turn 40 move by the warrior at
(2, 5). It went to (0, 3) and held the center at settlement. The
older city stayed in southern hands. The south won by domination
on turn 50 in all eight games. The original finishes ranged from
134 to 180. These worlds repeat one opening and should be interpreted
together.

The 80 new worlds produced one more instance on 4028. The south won
by domination on turn 50 where the north previously won on turn 180.
The other 319 games matched across all recorded fields.

Keeping both cities still leaves civilians exposed. On 3516, four
southern workers were killed from turns 40 through 49 under each
policy. The second worker from (1, 5) died on turn 46 instead of 47.
Count kill events because a replacement can reuse a worker ID.

## Measuring a route

Observe the owner's view before issuing orders, including any orders
already issued by the other player. Join the sample to the original
third foundation using the verified replay and the [settled round](expansion-relief.md#measuring-an-opportunity).
Use T + 1 through T + 10 and stop after the first capture or
destruction. Keep the loss turn if the owner could still act.
An unfinished round cannot establish who held the center afterward.

Count a city-turn when the player owns three cities, the third is
still the newest, a visible enemy military unit is within three hexes
and the owner has no military unit on the center or next to it.
For each ready ground unit eligible for guard duty, record its
distance, any city it occupies and the engine's estimated route time.
An approach ending short of the center counts as no route. Recheck
each turn because an earlier route can close.

Exclude guards stationed on another center from the route totals.
Count at most once per city-turn even if several reserves could
arrive. Match a one-turn candidate by unit ID to the center guard
after settlement. These observations include intact cities and
units with other priorities. They do not count orders issued by
the new rule.

## Routes, cover and deliveries in 1,280 games

The observer reproduced all earlier fields in the 960 repeated
games. The remaining 320 games came from new worlds. Both policies
had 1,265 third foundations and 1,260 complete windows.

| City-turns at the owner's first decision | Previous policy | Reinforcements |
| --- | ---: | ---: |
| Exposed third city with a nearby patrol | 4,541 | 4,508 |
| An unstationed reserve had a route to the center | 2,582 | 2,556 |
| A reserve could get there this turn | 583 | 583 |
| One of those same reserves held the center after settlement | 97 | 104 |

All seven additional arrivals were for the south when it planned
second. In that group arrivals rose from 7 to 14 in 78 opportunities.
Six of the original eight cases are in this sample, along with 4028.
The other two, 1609 and 1813, appear in the wider comparison.

| Measure | Previous policy | Reinforcements |
| --- | ---: | ---: |
| Third cities directly attacked | 253 | 253 |
| Third cities captured / destroyed | 7 / 0 | 0 / 0 |
| Foundations followed by an attack on another city | 201 | 201 |
| Foundations followed by a loss elsewhere | 2 | 2 |
| Complete windows ending with less territory | 9 | 2 |
| Third city rounds without cover among rounds with patrols | 4,330 / 7,477 | 4,290 / 7,500 |
| Other city rounds without cover among rounds with patrols | 4,301 / 23,383 | 4,340 / 23,383 |

The [cover counts](expansion-consolidation.md#the-first-ten-turns)
use settled positions in complete windows. The older cities spent
39 additional rounds without cover near a patrol. Their two losses
were on the same turns in the same games. Keep this exposure in
the comparison when testing a wider response.

| Artifact deliveries by units | Previous policy | Reinforcements |
| --- | ---: | ---: |
| Through turn 45 | 2,751 | 2,751 |
| Through turn 65 | 3,967 | 3,949 |
| Through turn 90 | 4,531 | 4,510 |
| Through the end of each match | 4,804 | 4,780 |

Delivery records differed in the seven games where the third city
survived. In the previous runs, 20 of the 24 additional deliveries
came after turn 50, when all seven games with reinforcements had
already ended. The other four were one southern delivery on turn
48 and three northern deliveries on turn 49. Count deliveries
separately from unique artifacts retained at the end of a game.

## Losses across the wider sample

The 3,200 games with recruit traces had 3,159 third foundations.
Early losses fell from 15 to 6. Another 480 opening games recorded
one loss under each policy. Across the combined 3,680 games there
were 3,634 third foundations and 3,623 complete windows.

| Events through the end of T + 10 | Previous policy | Reinforcements |
| --- | ---: | ---: |
| Third cities directly attacked | 687 | 687 |
| Third cities captured / destroyed | 12 / 0 | 3 / 0 |
| Foundations followed by an attack elsewhere | 572 | 572 |
| Foundations followed by a loss elsewhere | 4 | 4 |
| Complete windows ending with less territory | 16 | 7 |
| Third city rounds without cover among rounds with patrols | 12,871 / 21,288 | 12,820 / 21,318 |
| Other city rounds without cover among rounds with patrols | 11,558 / 68,041 | 11,610 / 68,041 |

The seven remaining losses involved the same cities on the same
turns. No new window recorded a loss. The nine cities that survived
were still held when the matches ended, just two turns after their
observation windows closed. Longer-term defense remains untested
in those nine games.

## Results across 1,200 Starter worlds

| Measure | Previous policy | Reinforcements |
| --- | ---: | ---: |
| Northern wins in 4,800 games | 2,520 | 2,510 |
| First planner wins | 2,450 | 2,440 |
| Reversals in 2,400 pairs | 1,118 | 1,122 |
| Northern / southern third city by turn 45 | 2,289 / 1,959 | 2,289 / 1,959 |
| By turn 60 | 2,396 / 2,181 | 2,396 / 2,181 |
| By turn 90 | 2,440 / 2,260 | 2,440 / 2,260 |
| Neither player founded a third city | 61 | 61 |
| Games with a settler loss by turn 30 | 64 | 64 |
| By turn 45 | 530 | 530 |
| By turn 60 | 1,329 | 1,329 |
| Reached turn 180 | 1,119 | 1,113 |
| Median finishing turn | 135 | 134 |
| Replay-verified commands | 4,830,468 | 4,817,877 |

The north won 52.29% of games, down from 52.50%. The first planner
won 50.83%, down from 51.04%. All ten winner changes favored the
south when the north planned first. Switching planning order
stopped reversing three results and reversed seven additional ones.
There were no draws.

Eleven finishes came earlier. The other 4,789 stayed on the same
turn. The mean fell from 127.71 to 127.43 turns. In the 3,680 games
that recorded victory conditions, score wins fell from 816 to 811
and domination wins rose from 2,864 to 2,869.

All recorded third founding turns matched, as did capital production
milestones and second founding turns wherever recorded. The 6,309
eligible recruit traces matched, including 203 losses within two
turns and 61 before the owner's first order. The same games had
settler losses at each of the three checkpoints in the table.

### Sensitivity to world selection

The initial 480 games from the relief and founder protection suites
helped identify the effect on garrisons. Treat those results as
exploratory. The wider comparison includes those games.

| Measure | Previous 4,480, before | Previous 4,480, after | New 320, before | New 320, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 2,350 | 2,341 | 170 | 169 |
| First planner wins | 2,274 | 2,265 | 176 | 175 |
| Reversals | 1,040 | 1,045 | 78 | 77 |
| Median finishing turn | 134 | 134 | 139 | 138.5 |

Repeat the [paired bootstrap](expansion-initiative.md#sensitivity-to-world-selection)
with 1,200 sorted worlds, 10,000 resamples and seed 3301. Retain all
four games of each drawn world for both policies. Use pairs for the
reversal denominator and individual games elsewhere.

| Change in percentage points | Observed | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | −0.21 | −0.35 to −0.08 |
| First planner wins | −0.21 | −0.35 to −0.08 |
| Reversals | +0.17 | −0.08 to +0.42 |

Only 13 games differed in any previously recorded field. On 3025
and 3518 the garrison records changed but the south won under
both policies on turn 50. The two shorter games outside the city event
sample were 2538 and 2640. Both also had a southern third foundation
at (0, 3) on turn 38. The pooled result depends on how often this
opening occurs on Starter.

The 40 Dravonia records matched exactly. In the 160 games with extra
discovery, northern wins stayed at 73 and first planner wins at 69.
The 25 full matches across five maps matched at every recorded
checkpoint after excluding elapsed time and sorting the parallel
runs. They ended in 21 score wins, three domination wins and one
conquest. Both runs verified 79,912 commands and retained 74 unique
artifacts summed across players.

## Reproduction

Use `f8924772` for the previous policy with route and delivery
observations, `1761b4ca` for the reserve change and `d4271e5a` for
the completed collection check. Use normal fog and fixed countries,
both seats and both simultaneous planning orders. Pair observations
by `seed`, `swappedStarts` and `secondPlanner`. The first authored
start is north. The new seeds are 3901–3940 and 4001–4040.

```sh
make test-expansion-reinforcements test-expansion-relief
make test-expansion-consolidation test-expansion-safety
make test-expansion-balance test-expansion-departure
make test-expansion-initiative test-expansion-exits test-expansion-routing
make test-founder-protection test-settler-defense
make test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

The first two lines give 1,280 games with both sets of route and
delivery observations. The first five give 3,200 with recruit
traces. The sixth adds 480 openings with city events. Add only the
160 ordinary geography games and 320 each for access, scouting and
timing to reach 4,800. Keep extra discovery, Dravonia and the
five-map controls separate.

For totals, select `thirdCityByStart`, then `first` or `second`,
then `consolidationByPlanningOrder` and the relative planning order.
Under `reinforcements`, inspect `exposed`, `route`, `sameTurn` and
`arrived`. The individual `consolidation[owner].reinforcements`
entries show candidates, positions, estimated turns and the guard
at settlement. A missing list means no recorded opportunity.
Count `artifactDeliveries[owner]` through the same turn in both
games. The array records each accepted `artifactStored` event
with a source unit, using the owner in the event.

## Next comparison

Look at the choice between attacking a civilian and defending an
older city before the third foundation settles. On worlds 1402,
1628 and 3905 with swapped seats and the north planning first,
the south still had two cities when planning on turn 44. Its city
at (1, 3) had three hit points. A ready warrior with seven hit
points at (2, 3) could enter the empty center for two of its six
movement units. It killed a worker at (3, 2) instead. The south
founded (2, 6) at settlement, then lost (1, 3) before its next order.

In a separate replay experiment, replace only accepted order 272
with the legal move to (1, 3) and resume normal planning. All three
cities survived the next attack. In 1402 and 3905 the city fell on
turn 83. In 1628 it held until the southern victory on turn 91,
previously turn 163. None of the three winners changed.

This intervention is excluded from the policy and the tables.
Compare the risk of losing a city with the value of the available
attack. Keep a separate count of attacks that remove an immediate
threat to the city, and follow both civilian casualties and later
captures before changing combat priorities.

The [combat priority trials](expansion-priorities.md) follow these
decisions from the first available attack through the end of the game.
