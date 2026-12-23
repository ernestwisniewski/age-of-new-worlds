# Training replacement workers under pressure

Through turn 60, losses before the owner's first order fell by
9.5% in 1,280 Starter games. The first worker in each empire arrived
on the same turn under both policies. The clearest cost was road
building, down 6.3% over the same period.

## Which city should keep training?

The [city defense trials](expansion-priorities.md#next-comparison) found
823 worker deaths before the owner's first order through turn 45 in
320 games. We traced those deaths to the producing cities. In 789
cases the worker died on a neighboring tile. In 774 cases the other
cities already had production commitments when training began.

A first trial allowed any safer city to take over, even if it had
other work queued. On worlds 4101–4120 this cut losses before the
first order from 187 to 103 through turn 45. It also cut third cities
founded by then from 72 to 54 and finished roads from 96 to 27.
Requiring a safer worker already in training still cost 17 foundations
when the rule started at two cities.

Starting at three cities and requiring an occupied center kept all
72 foundations. But accepting any finite forecast (`32b1a1f2`) had
two costs that the small pilot missed.

- In 1,280 games through turn 45, 496 of 776 skipped orders were
  followed by a later worker. The median delay was three turns and
  the longest was eleven. Through turn 60, deaths before the first
  order fell from 5,732 to 4,388, but field improvements fell from
  15,539 to 15,168 and merchant deaths rose from 1,223 to 1,984.
- Across 5,440 games the first planner won 2,498 times instead of
  2,729. That moved its win rate from 50.2% to 45.9%. Changing
  planning order reversed fewer outcomes but gave the second planner
  a larger advantage.

The final [production planner](../../engine/crates/aonw_ai/src/policy_actions/economy.rs)
compares both completion times. It skips a new worker order only
when all these conditions hold.

- Fog is enabled, the empire owns at least three cities and it still
  needs a worker after counting deployed units and current queues.
- A unit occupies the center. A visible foreign military unit is
  within two hexes or has the center in attack range.
- An owned city outside that pressure is already training a worker.
  Both [forecasts](../../engine/crates/aonw_engine/src/production/forecast.rs)
  must be finite and the safer queue must finish no later than a new
  local order. A completed worker blocked from appearing cannot cover
  the order.

The planner picks the highest ranked remaining option. It preserves
the first worker order and all existing training. When every city
is threatened, the usual ranking applies. The estimates use current
production rates. Occupancy and pressure can change before completion.

## Two orders with different costs

Use authored seats on both worlds. Each example follows the second
planner. The table gives the next worker completion anywhere in that
empire, including settlement on the decision turn.

| World | Turn | City | Previous | Any finite estimate | Compare both estimates |
| ---: | ---: | --- | ---: | ---: | ---: |
| 4102 | 36 | North (5, 1) | 37 | 37 | 37 |
| 4105 | 35 | South (4, 4) | 36 | 47 | 36 |

On 4102 the city at (2, 1) completed its worker on turn 37 in every
run. The additional recruit at (5, 1) previously died on turn 38.
Order 204 now starts a workshop there. On 4105, order 207 in the
intermediate version started a granary and left (2, 6) to supply
the next worker. Comparing forecasts keeps the faster local order.
The new worker still dies on turn 37. The rule protects timing at
the cost of some preventable casualties.

For each game, take the earliest turn when worker orders differ by
owner or city. Count each order from the previous policy missing on
that turn. Compare the next worker completed anywhere by that owner,
including settlement on the decision turn. Several cities can share
the same next completion. Through turn 45, 491 orders in 489 of
1,280 games met this definition. The next worker arrived on the same
turn in 387 cases and earlier in 104. Through turn 60, four of 824
cases lacked a subsequent completion in at least one version. None of
the remaining 820 showed a delay.

## Workers and other losses

The [worker records](../../engine/crates/aonw_ai/tests/packaged_ai_start/workers.rs)
count accepted starts and actual completions independently by owner
and city. Attribute jobs to the worker's owner when the job finishes.
A field improvement normally uses the worker's single charge. Count
combat deaths separately. The exposure window runs from completion
until the first accepted order of any kind by the owner, across saves.

| Measure in 1,280 games | Through 45 before / after | Through 60 before / after | End before / after |
| --- | ---: | ---: | ---: |
| Worker orders | 27,362 / 27,107 | 40,941 / 40,417 | 87,898 / 84,675 |
| Workers trained | 25,026 / 24,967 | 39,362 / 39,027 | 87,113 / 83,948 |
| Field improvements | 11,246 / 11,298 | 15,539 / 15,489 | 18,500 / 18,439 |
| Roads completed | 1,387 / 1,324 | 1,721 / 1,612 | 2,568 / 2,445 |
| Worker deaths | 10,962 / 10,771 | 20,112 / 19,827 | 63,456 / 60,405 |
| Before first owner order | 3,448 / 3,334 | 5,732 / 5,189 | 21,292 / 18,274 |
| Games with such a loss | 1,019 / 1,015 | 1,070 / 1,077 | 1,151 / 1,156 |
| Games with two or more from one city | 884 / 883 | 995 / 983 | 1,093 / 1,090 |
| Settler deaths | 178 / 174 | 518 / 494 | 6,976 / 7,532 |
| Merchant deaths | 55 / 62 | 1,223 / 1,280 | 16,573 / 15,300 |
| City captures including recaptures | 6 / 6 | 41 / 36 | 584 / 615 |
| Games with a capture | 6 / 6 | 39 / 36 | 498 / 528 |
| Artifact deliveries | 2,649 / 2,694 | 3,564 / 3,610 | 4,690 / 4,774 |

Both policies lost 1,825 workers before the first order by turn 30.
Through turn 60 all such losses still belonged to the second planner.
The north went from 3,594 to 3,298, with 3,110 still coming from
(5, 1). The south went from 2,138 to 1,891. Every game where the
north planned second still had a loss of this kind. Total casualties
fell even though seven more games had at least one early loss.

Opponents killed every worker in that window one turn after training.
Dividing those deaths through turn 60 by workers trained through turn
59 gives 14.87% of 38,554 recruits before and 13.58% of 38,203 after.
Some games end before another order. The median finish in this sample
moved from turn 135 to 128. Over complete games the AI lost 556 more
settlers and cities changed hands 31 more times.

| Through turn 60 | Losses before first order | Field improvements | Captures |
| --- | ---: | ---: | ---: |
| Original 320 games | 1,439 / 1,271 | 3,946 / 3,900 | 10 / 7 |
| New 320 games | 1,406 / 1,290 | 3,866 / 3,861 | 16 / 14 |

Repeat the [paired bootstrap](expansion-initiative.md#sensitivity-to-world-selection)
on these 320 worlds from the full 1,280-game sample. Draw 320 sorted
world IDs with replacement, keeping the four games per world together
for each policy. Across 10,000 resamples with seed 3301, the central
95% of changes through turn 60 ranged from 408 to 685 fewer deaths
before the first order and 71 to 148 fewer roads. For field
improvements the range was 124 fewer to 20 more. For captures it was
13 fewer to two more.

## Expansion and planning order

In the 5,440 ordinary Starter games, only two third foundations
changed turn. With authored seats and the south planning second,
the south went from turn 54 to 66 on world 3322 and from turn 81
to 84 on 4437. All 4,640 capital production records and all 4,480
second city turn records matched.

| Measure | Previous policy | Compare both estimates |
| --- | ---: | ---: |
| Northern wins | 2,845 | 2,854 |
| First planner wins | 2,729 | 2,627 |
| Second planner wins | 2,711 | 2,812 |
| Draws | 0 | 1 |
| Different outcomes in 2,720 planning order pairs | 1,277 | 1,237 |
| Northern / southern third city by turn 45 | 2,585 / 2,251 | 2,585 / 2,251 |
| By turn 60 | 2,701 / 2,496 | 2,701 / 2,495 |
| By turn 90 | 2,748 / 2,584 | 2,748 / 2,584 |
| Games with a settler loss by turn 30 | 74 | 74 |
| By turn 45 | 605 | 597 |
| By turn 60 | 1,507 | 1,505 |
| Reached turn 180 | 1,263 | 1,068 |
| Median finishing turn | 134 | 127 |
| Replay-verified commands | 5,458,513 | 5,276,337 |

The north won 1,381 of 2,720 games when planning first and 1,473
when planning second. The draw occurred on 4011 with authored seats
and the north planning second. Count a draw versus a win as different
outcomes. On the previous 5,120 games, first planner wins fell from
2,588 to 2,466. On the additional 320 they rose from 141 to 161.

Using all 1,360 worlds in the same paired bootstrap gives the following
changes in percentage points. Use pairs for the last row.

| Measure | Change | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | +0.17 | −1.16 to +1.47 |
| First planner wins | −1.88 | −3.12 to −0.59 |
| Pairs with different outcomes | −1.47 | −3.64 to +0.77 |

Comparing estimates recovered 129 first planner wins relative to the
intermediate version. The first planner still won only 48.3% of games,
down from 50.2% before the change. The new worlds alone would have
hidden this shift. Check the planning order split again before adopting
the rule on the main branch.

### Holding cities after expansion

Across 4,320 games with city events, both policies recorded 4,271
third foundations. From founding through the tenth subsequent turn,
attacks on third cities rose from 802 to 820. The same four third
cities and two older cities fell in each run. Six of 4,259 complete
windows ended with less territory under either policy.

The [turn 44 defense](expansion-priorities.md#following-the-same-city)
still worked on worlds 1402, 1628, 3905 and 4214. All four southern
third cities opened on turn 44. Later outcomes changed. On 1402 the
older city held until turn 108 instead of 83. On 1628 it fell on turn
91 after previously surviving to victory. The north won both games
on turn 120, reversing two southern wins.

### Other maps and discovery

The 40 Dravonia duels kept their winners and finishing turns. Four
records changed and verified commands rose from 95,436 to 95,454.
Of the 160 extra discovery games, 25 changed winner. In the 25 full
matches on five maps, five winners changed and 92 of 124 checkpoints
matched after excluding elapsed time. The full matches recorded
80,439 verified commands, 20 score wins, four domination wins and
one conquest.

## Reproduction

Compare `9e94ffb3` (worker observations on the previous policy) with
`820bc43e` (compare both forecasts). Use fixed countries, both seat
assignments and both simultaneous planning orders. Pair records by
`seed`, `swappedStarts` and `secondPlanner`. The first authored start
is north. The additional worlds use seeds 4301–4340 and 4401–4440.

```sh
make test-expansion-workers test-expansion-priorities
make test-expansion-reinforcements test-founder-protection test-capital-openings
make test-expansion-safety test-settler-defense test-expansion-balance
make test-expansion-relief test-expansion-consolidation test-expansion-exits
make test-expansion-departure test-expansion-initiative test-expansion-routing
make test-starter-openings test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing test-full-matches
```

The first two lines give the 1,280 games with matched worker records.
The previous policy reproduced all common fields of the 960 older
games. The full comparison reuses the [previous 5,120 results](expansion-priorities.md)
plus 320 new games. Count the ordinary geography run once. Keep extra
discovery, Dravonia and the full matches separate.

Use `workers.orders` and `workers.recruits` by owner and city, then
`workers.improvements` and `workers.roads` by owner. Include the
cutoff turn. Group `priorities.workersLostBeforeOrder` by game and
producing city, counting each game with repeated losses once. Use
`priorities.civilianLosses` for deaths and `priorities.captures`
for all changes of hands.

We repeated `test-expansion-priorities` with the verified replay windows
retained. All 320 records matched. Comparing the accepted commands in
both versions, 239 games diverged. The first change always replaced
a worker at the same city. There were 214 buildings, three wonders,
one project, 19 merchants and two scouts. Recounting worker starts,
completions, jobs and early deaths directly from both sets of replays
reproduced the reported events.

## Next comparison

Look at the first trip of each merchant. In the 320 replay pairs above,
use `cityProducedUnit` to open a new record even if the unit ID has
appeared before. Count each merchant's first `merchantRouteAssigned`
and close the record on `unitKilled`. A route assignment alone says
nothing about reaching the destination.

| Through turn 60 | Previous policy | Safer queue |
| --- | ---: | ---: |
| Merchants trained | 619 | 664 |
| Received a route | 480 | 508 |
| Killed | 251 | 288 |
| Killed before any owner order | 59 | 65 |
| Killed before receiving a route | 70 | 83 |
| Killed after receiving a route | 181 | 205 |

Every merchant killed before assignment through turn 60 came from
the city at (5, 1). Most deaths occurred after assignment.
Track the first destination reached, the return trip, losses on each
leg and the military threats visible when the AI chose a route.
Compare safer alternatives with the existing route before deferring
recruitment. Keep city losses, worker improvements and results by
planning order in the comparison.
