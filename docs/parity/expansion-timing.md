# Time to the third city

## What delays settlement

The [scouting trials](expansion-scouting.md) found an early northern
lead on Starter. In the 1,440 opening games with recruitment records,
the south finished its third-city recruit on turn 33 and first moved
a settler on turn 34 at the median. Those medians were the same for
the 265 games with a southern third city by turn 45 and the 435 that
founded one later. The median founding turns were 42 and 56.

The [map layout test](../../engine/crates/aonw_ai/tests/packaged_ai_start/geography/layout.rs)
shows why a turn without movement can have different causes. With
both capitals in their usual locations, Starter has room for only
three more simultaneous city centers. If both sides have two cities,
there can be room for just one of the next two settlers. A player
can also have a land connection to a site without knowing it exists.

## Observation window

Run `make test-expansion-timing`. Seeds 2501–2540 and 2601–2640 each
have both seat assignments and both simultaneous planning orders.
The northern position is (2, 1) and the southern one is (4, 4).
Each set covers 40 worlds and 160 complete games under ordinary fog.

The [observer](../../engine/crates/aonw_ai/tests/packaged_ai_start/geography/timing.rs)
matches the recipient's turn-start view with that unit's replay events
after the second founding. It stops sampling after the third founding
or turn 60, whichever comes first.

- A ready settler has movement left, no artifact and no current job.
  Two ready settlers during one turn count as two observations.
- A wait means that the same settler neither moved nor issued a
  founding order that turn. Moving and founding counts as one move.
- A land connection runs from **any** friendly city to a possible
  site on the last settled map. The observer ignores troops and
  threats for this test. The settler's own route is recorded separately.
  The planner never receives the observer's fully disclosed map.
- A threatened observation means the settler starts inside a reported
  attack area or within two hexes of a visible patrol.
- Delay starts with the player's first observed ready settler and
  ends at the earlier of a successful turn-start preview or the first
  accepted founding order. The order can follow a move in the same
  turn, come from a replacement or occur after turn 60. An order
  can still be interrupted. Completed third cities are counted from
  founding events. Missing intervals are excluded from the median.

## Leaving shelter

When an empire with two cities knows no site under fog, a settler
on friendly ground can take one survey move. The existing retreat
and adjacent rival responses have priority. The destination must be
visible, reachable, vacant and unclaimed. It must have at least three
known unclaimed neighbors, pass the patrol and attack checks and
stay clear of foreign units and their immediate neighbors.

The [policy](../../engine/crates/aonw_ai/src/policy_actions/settlement/scouting.rs)
counts undiscovered neighbors inside the rectangle spanned by the
player's discovered coordinates. This avoids counting the map edge
as a frontier. The move must improve on the current count. More
unknown neighbors win, then lower movement cost and coordinates.
Otherwise the settler keeps its shelter. Hidden terrain, recruiting,
worker automation, city spacing and visibility rules are unchanged.

## Results on the 80 new worlds

The timings below compare the scouting baseline with the survey
move alone. The 320 games in each column include both orders and
seat assignments. Counts of waits and threats are settler-turns.
Third city counts and observed delays each count a player at most
once per game.

| Measure | North | South |
| --- | ---: | ---: |
| Games with an observed delay | 165 → 165 | 140 → 143 |
| Median delay in turns | 1 → 1 | 14 → 4 |
| Third city by turn 45 | 157 → 157 | 64 → 105 |
| Third city by turn 60 | 162 → 162 | 127 → 134 |
| Ready settler-turns | 4,514 → 4,585 | 6,846 → 5,727 |
| Waits | 3,508 → 3,579 | 4,997 → 3,833 |
| Waits without a land connection | 3,409 → 3,508 | 3,639 → 3,639 |
| Waits with a connection but no known site | 57 → 29 | 1,343 → 150 |
| Threatened at turn start | 554 → 534 | 671 → 581 |

The median southern delay dropped from 16 to 4 turns on seeds
2501–2540 and from 11 to 4 on 2601–2640. Southern third cities by
turn 45 rose from 27 to 51 and from 37 to 54 respectively. Northern
counts stayed at 85 and 72. Repeating the survey after consolidating
the bounds check produced identical records on all 320 games.

The south recorded fewer threatened settler-turns, yet games with
a loss by turn 60 rose from 116 to 120 in this sample. By turn 30 the count was 12 in both runs. The median
finishing turn rose from 99 to 103. North won 153 → 152 games and
the first planner won 169 → 178.

## Balanced wins and slower finishes

The combined comparison covers 640 distinct Starter worlds. A loss
counts a game once if either side lost a settler by that turn.
A reversal means that switching planning order changed the winner
with the same world and seat assignment.

| Measure in 2,560 games | Previous policy | Survey move |
| --- | ---: | ---: |
| Northern wins | 1,261 | 1,298 |
| First planner wins | 1,233 | 1,294 |
| Draws | 0 | 0 |
| Reversals in 1,280 pairs | 607 | 582 |
| Both second cities by turn 25 | 2,554 | 2,554 |
| Northern / southern third city by turn 45 | 1,223 / 450 | 1,223 / 816 |
| By turn 60 | 1,275 / 955 | 1,275 / 1,076 |
| By turn 90 | 1,294 / 1,155 | 1,296 / 1,173 |
| Neither player founded a third city | 84 | 69 |
| Games with a loss by turn 30 | 94 | 94 |
| By turn 45 | 452 | 487 |
| By turn 60 | 962 | 959 |
| Median finishing turn | 111 | 121 |
| Replay-verified commands | 2,355,793 | 2,441,542 |

The gap in third cities by turn 45 narrowed from 773 to 407.
Northern wins reached 50.7% and first planner wins 50.5%. The
turn 60 loss total hides earlier losses. At turn 45 the survey
avoided a previous loss in 19 games and introduced one in 54.
At turn 60 those counts were 88 and 85 respectively.

| Measure in 1,280 games per order | North plans first | South plans first |
| --- | ---: | ---: |
| Northern wins | 607 → 656 | 654 → 642 |
| Northern third city by turn 45 | 461 → 461 | 762 → 762 |
| Southern third city by turn 45 | 214 → 434 | 236 → 382 |
| Games with a loss by turn 45 | 349 → 380 | 103 → 107 |
| Games with a loss by turn 60 | 599 → 615 | 363 → 344 |
| Median finishing turn | 114 → 118 | 105 → 124 |

The largest increase came when the south planned first. In the 1,440
opening games with victory types, 72 changed from domination to score
and 43 changed in the other direction. Even among domination wins,
the median finishing turn rose from 94 to 98. Second founding turns
were identical in all 1,440 games.

## Why keep three known free neighbors

In a separate trial a settler on unclaimed ground could finish the
third city with just two known free neighbors if it could arrive
immediately. It had to see a safe site and still pass the engine's
founding checks. The trial produced more early southern third cities
(1,032), fewer games with losses by turn 60 (870) and a shorter median
game (112 turns) than the survey move alone. But northern wins fell to
1,184 of 2,560 (46.25%). The survey alone preserved a closer split
by both position and planning order.

Restricting that exception to a settler under attack or within three
hexes of a visible patrol gave the same turn 45 third city counts
(157 / 105) and the same turn 60 loss count (120) as surveying alone
on the 320 timing games. Northern wins fell from 152 to 146.

A separate 160-game pilot on seeds 1501–1540 kept sheltered
settlers still whenever no known site met the normal size and safety
checks. Against the survey alone, losses by turn 45 fell from 27 to
18. Southern third cities by turn 45 fell from 64 to 39 and median
length grew from 107 to 120.5 turns. This blanket hold was discarded.

## Other maps and discovery controls

The 40 Dravonia records were unchanged. Both sides founded third
cities by turn 45 in every game. On the 160 Starter geography pairs,
revealing the map after both second cities changed third city counts
by turn 45 from 69 / 58 to 69 / 32. Games with a loss by turn 60
rose from 60 to 76. These deliberate discovery changes never enter
the normal match totals.

The separate 25 full matches on five maps verified 78,186 commands
across sequential, simultaneous and human observer games.

## Reproduction

The previous policy is `f672c4bc`. Commit `113715f8` adds the observer
without changing the policy. The survey move is `45cf7bd1`, and
`91b2b5f8` adds a summary of both positions to the timing target.
Match individual rows by map, seed, swapped starts and second planner.
The first position in Starter reports is north, the second is south.

```sh
make test-expansion-safety test-founder-protection test-settler-defense
make test-capital-openings test-starter-openings test-expansion-balance
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
```

Use only ordinary Starter games for the combined comparison. This
includes the 1,920 earlier matches, 320 scouting matches and 320
timing matches. Keep the 160 runs with additional map discovery,
40 Dravonia matches and `make test-full-matches` separate.

## Next comparison

Investigate fallback movement after a survey reveals only an
undersized site. In the 1,440 opening games, all 30 newly observed
losses by turn 45 affected the south. In the 20 games with a recorded
ready turn for that settler before the loss, the last observation
showed a single candidate with two known free neighbors. On seed
1511 with authored seats and north planning first, the southern
settler moved out on turn 35, later alternated between (5, 2) and
(6, 4), and died on turn 43. A replacement founded on turn 65.

Compare safe steps that improve the route to a known candidate
without approaching a patrol. Record return trips, losses through
turns 45 and 60, and how often the game reaches the score limit.
Keep both orders separate and check the northern win share before
relaxing any site requirements.
