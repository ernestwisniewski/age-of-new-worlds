# Returning a defender to a damaged city

Returning a wounded guard cut early city losses from 26 to 13 in
2,880 traced games. Eight of the 13 cities saved in the first ten
turns fell later. Across 4,480 games the first planner won less
often, and the median finish moved nine turns later.

The [city defense trials](expansion-consolidation.md#follow-up)
found 21 city losses soon after expansion. A friendly military unit
was next to the city a round earlier in 13 cases. The owner planned
second in 18. A unit on the ring can be recovering, and the enemy
can take the center before the owner can issue another order.

These measurements predate [army supply](../game-design/road-network.md#army-supply).
Under behavior 12, world 1934 with swapped seats and the north planning
first reaches its third southern city on turn 50. The older city at
(1, 3) stays guarded for the entire observation window. The
[regression tests](../../engine/crates/aonw_ai/tests/packaged_ai_start/relief.rs)
also follow world 2609, where the defender returns to (1, 3) on turns
63 and 64 before the city falls on turn 65.

## When to return

On worlds 1934, 2911 and 2936 with swapped seats and the north
planning first, the southern warrior at (1, 3) was forced back to
(0, 4) on turn 65. It remained fortified with three hit points.
After two more hits on turn 66 the city had four hit points left.
The warrior was still recovering, but the engine allowed it to move
back. Waiting for recovery cost the city on turn 67.

Before recovery, check damaged cities when fog is enabled and the
player owns at least three cities. Require an empty center and a
visible enemy military unit one hex away. Give ready adjacent guards
priority. Otherwise a wounded, fortified ground defender next to
the city may step back if the center appears in its `Reachable`
result. Skip units already moved, units with orders, carriers and
guards on other city centers. One move wakes the unit. Replan from
the resulting position as usual.

On all three worlds the warrior returned on turn 66 and again on
67 after another retreat. The city held until turn 84. The north
won on turn 96 instead of 79. Neither the founding turn nor a history of
retreats is required for the decision.

## Measuring an opportunity

Use the [third foundation window](expansion-consolidation.md#the-first-ten-turns)
for each owner. For turns T + 1 through T + 10, inspect the owner's
view just before their first order. If the owner plans second, this
includes the effects of the opponent's orders. A city already lost
cannot produce a relief opportunity. Keep the original owner's
observations through the loss turn and exclude later recaptures or
reuse of the third city's ID. Only settled rounds have a comparison
at the end of the turn.

The two policies have planning observations in 1,120 paired games.
The 800 repeated games reproduced all previously recorded fields
with the observer alone. Both policies had the same capital production
milestones and second and third founding turns. There were 1,107
third foundations and 1,101 complete windows.

| City-turns at the owner's first decision | Previous policy | Relief |
| --- | ---: | ---: |
| Damaged, empty center, adjacent enemy military unit | 1,040 | 941 |
| Also had an adjacent friendly military unit | 497 | 389 |
| A fortified neighbor could reach the center | 205 | 97 |
| One of those same units held the center after settlement | 3 | 65 |

Count a city once per turn even if several guards qualify. The
reachability check includes healthy units, carriers and cases with
a ready reserve. Matching unit IDs at settlement measures where
a guard ended up. A guard may also have moved and then been pushed
out before settlement.

| Verified events in the same games | Previous policy | Relief |
| --- | ---: | ---: |
| Third cities directly attacked | 234 | 234 |
| Third cities captured / destroyed | 7 / 0 | 6 / 0 |
| Foundations followed by an attack on another city | 178 | 176 |
| Foundations followed by a loss of another city | 7 | 1 |
| Claims by the third city | 76 | 76 |

All seven remaining losses involved the same cities on the same
turns. Six were southern third cities with the south planning second.
The seventh was an older northern city with the north planning first.

## Excavation and replacement

On the original seats with the north planning first, worlds 2926 and
3002 kept both artifact trips. The warrior left (1, 3) on turn 54
and returned with an artifact on turn 56. It left again on turn 57
and deposited the next artifact at (2, 6). Follow the next military
move into (1, 3) separately from production there.

| World | Second deposit | Next military arrival | First changed order | Previous capture | Result with relief |
| --- | ---: | ---: | ---: | ---: | --- |
| 2926 | 61 | 63 | 87 | 94 | South on 158 |
| 3002 | 59 | 70 | 74 | 103 | South on 179 |

In both cases the first change was a warrior returning to (1, 3).
Neither city fell under the new policy. The wider comparison includes
1919 and all four seat and planning combinations on each of the three
worlds. Through turn 65, count direct attacks on the southern city
at (1, 3) up to its first capture and deliveries by southern units
to any city.

| Events in these 12 games | Previous policy | Relief |
| --- | ---: | ---: |
| Departures from (1, 3) starting excavation that turn | 8 | 5 |
| Southern artifact deposits by units | 18 | 9 |
| Direct attacks on (1, 3) before or during its first capture | 69 | 47 |
| First captures of (1, 3) | 5 | 2 |

These worlds were selected for their artifact routes. A deposit
counts a delivery even if the collection is lost later. The sample
is too small to infer an effect on cultural victory.

## Losses across the wider sample

In 2,880 games with recruit traces, both policies had 2,845 third
foundations. Count the first loss of the third city and the first
loss elsewhere separately, through the end of T + 10. No window
had both. The earlier 2,560 games contributed 21 losses and the
320 new games added five.

| Windows with an event | Previous policy | Relief |
| --- | ---: | ---: |
| Third city directly attacked | 551 | 551 |
| Third city captured | 13 | 11 |
| Another city directly attacked | 457 | 449 |
| Another city lost | 13 | 2 |
| Any city lost | 26 | 13 |

All 13 remaining losses occurred at the same city on the same turn
as before. Follow the other 13 cities beyond the window in the
verified replays. Eight fell later, including the city on world 3701
that held until turn 52 instead of 40. Five stayed in the owner's
hands until the match ended. Two of those games ended only two turns
after the previous capture, on worlds 1579 and 1623.

The 480 additional opening games recorded one loss under both
policies, on world 1402. Including these games gives 27 losses
before and 14 after in the 3,360 games with city events.

## Results across 1,120 Starter worlds

The first planner's share of wins fell from 53.44% to 50.76%.
Northern wins fell from 54.02% to 52.46%. With the north planning
first, it won 1,192 times, down from 1,287. When planning second,
it won 1,158 times, up from 1,133. Of the 554 games where the
winner changed, 312 switched to the south and 242 to the north.
There were no draws.

| Measure | Previous policy | Relief |
| --- | ---: | ---: |
| Northern wins in 4,480 games | 2,420 | 2,350 |
| First planner wins | 2,394 | 2,274 |
| Reversals in 2,240 pairs | 1,062 | 1,040 |
| Northern / southern third city by turn 45 | 2,150 / 1,829 | 2,150 / 1,829 |
| By turn 60 | 2,248 / 2,030 | 2,248 / 2,030 |
| By turn 90 | 2,288 / 2,103 | 2,288 / 2,103 |
| Neither player founded a third city | 55 | 55 |
| Games with a settler loss by turn 30 | 58 | 58 |
| By turn 45 | 490 | 490 |
| By turn 60 | 1,237 | 1,227 |
| Reached turn 180 | 913 | 1,031 |
| Median finishing turn | 125 | 134 |
| Replay-verified commands | 4,295,092 | 4,500,071 |

The cost was longer games. In 957 games the finish came later,
in 328 it came earlier and in 3,195 it fell on the same turn.
When the south planned first, the median rose from 131 to 145.
With the north first it rose from 121 to 128.5. Among the 3,360
games with victory conditions recorded, score wins rose from 652
to 731 and domination wins fell from 2,708 to 2,629.

All third founding turns matched. No game changed its settler loss
status by turn 45. By turn 60, 42 games avoided a loss and 32 had
a new one. Among 5,685 eligible recruits in the 2,880 traced games,
both policies lost 181 within two turns, including the same 54
before the owner's first order. All 18 recruits saved in the
[deployment](expansion-initiative.md) and
[local cover](expansion-consolidation.md) trials kept identical traces.

### Sensitivity to world selection

| Measure | Previous 4,160, before | Previous 4,160, after | New 320, before | New 320, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 2,255 | 2,179 | 165 | 171 |
| First planner wins | 2,231 | 2,113 | 163 | 161 |
| Reversals | 987 | 969 | 75 | 71 |
| Games with a settler loss by turn 60 | 1,143 | 1,132 | 94 | 95 |
| Reached turn 180 | 846 | 957 | 67 | 74 |
| Median finishing turn | 124 | 134 | 135 | 138.5 |

Repeat the [paired bootstrap](expansion-initiative.md#sensitivity-to-world-selection)
with 1,120 sorted worlds, 10,000 resamples and seed 3301. Retain
both seats and both planning orders for each drawn world in both
policies. Divide by pairs for reversals and by games elsewhere.

| Change in percentage points | Observed | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | −1.56 | −2.63 to −0.54 |
| First planner wins | −2.68 | −3.71 to −1.67 |
| Reversals | −0.98 | −2.90 to +0.94 |
| Games with a settler loss by turn 45 | 0.00 | 0.00 to 0.00 |
| By turn 60 | −0.22 | −0.60 to +0.16 |

The first planner's advantage shrank in the pooled sample. Most of
the change came from previously studied worlds. On the 80 new
worlds, northern wins moved in the opposite direction. These
intervals describe variation within Starter.

### Other maps and discovery

In the 40 Dravonia comparisons the first start gained two wins
(26 to 28). First planner wins stayed at 22 and reversals at 10.
In 160 games with extra discovery, northern wins stayed at 73 and
first planner wins fell from 71 to 69.

The 25 full matches across five maps went from 20 to 21 score
wins, four to three domination wins and one conquest under both
policies. They verified 79,912 commands with relief. Summing
`uniqueArtifacts` per player at the end of each match gave 75
before and 74 after. Both runs ended with at least one stored
artifact in 24 matches. Final collections and early deliveries
measure different stages of play.

## Reproduction

Use `992c03e2` for the previous policy with the new observations
and `cac6ac9d` for the policy change. The follow-up `9f2f1ae9`
excludes samples after a third city's first loss. Neither run
contained such a sample. Match games by `seed`, `swappedStarts`
and `secondPlanner` with normal fog and fixed countries. The first
authored start is north. The new seeds are 3701–3740 and 3801–3840.

```sh
make test-expansion-relief test-expansion-consolidation
make test-expansion-safety test-expansion-balance
make test-expansion-initiative test-expansion-departure
make test-expansion-exits test-expansion-routing
make test-founder-protection test-settler-defense
make test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

The first two lines give 1,120 games with planning observations for
both policies. The first five give 2,880 with recruit traces. The
sixth adds 480 openings. Add only the 160 ordinary geography games
and 320 each for access, scouting and timing to reach 4,480.
Keep extra discovery, Dravonia and the five-map controls separate.

For totals, select `thirdCityByStart`, then `first` or `second`,
then `consolidationByPlanningOrder` and the relative planning order.
The four rows of the city-turn table correspond to `relief.exposed`,
`nearby`, `reachableFortified` and `fortifiedAtCenter`. For one owner,
look at `consolidation[owner].relief` when present. Compare the
starting `guards` with `guardAfter` and the settled `centerGuardId`.

For the longer follow-up and the artifact trips, inspect the replay
windows at [verification](../../engine/crates/aonw_ai/tests/packaged_ai_start/full_matches.rs)
in round order, including windows before a save. Filter accepted
events by city ID for captures. Match a `unitMoved` from the center
to `artifactExcavationStarted` by unit and turn, then match the
artifact ID and `sourceUnitId` in `artifactStored`.

## Follow-up

The [reserve trials](expansion-reinforcements.md) trace the actual
routes and compare the two garrison assignments below.

Start with the eight southern third cities at (0, 3) on worlds 1560,
1609, 1813, 3516, 3520, 3713, 3721 and 3727. With seats swapped and
the north planning first, all eight were founded on turn 38, first
attacked on turn 40 and taken on turn 45 or 46. No settled view
from founding through the preceding turn showed a friendly military
unit at the center or next to it.

Measure when a reserve two or more hexes away could first reach
the new city, whether the route stays legal and what it would
leave unguarded. Compare with world 1628, where the guard next
to (1, 3) attacked (3, 2) on turn 44 and the city fell before the
owner's next order. Track time to victory, score wins and artifact
deliveries alongside captures before extending the defense rule.
