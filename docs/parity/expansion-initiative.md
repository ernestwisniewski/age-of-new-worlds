# Protecting settlers before the first order

Across 2,240 Starter matches with recruit traces, deaths before
the owner's first order fell from 62 to 47. Across all 3,840 games,
switching the planning order reversed fewer results, but the north
won 13 more games and the first planner won 11 more. Review how
the AI defends its third city before merging this change.

## What counts as a chance to act

The [exit trials](expansion-exits.md) followed settlers from their
first ready view. An empty list of ready turns left two questions
open. Where did the settler appear, and did the owner get a chance
to issue any orders before the loss?

Keep the same cohort. Follow each player's first settler produced
after founding a second city and before founding a third, provided
it finishes by turn 43. Follow that unit for the next two turns.
Join the production receipt to the city owner, city, completion turn
and unit ID. The last player to submit orders can settle production
for both sides. A later recruit can reuse an earlier unit ID.

The paired records in `newSettlers` have three distinct observations.

- `deployment.before` records the owner's view at the start of
  planning on the completion turn, when the queue is already visible.
- `deployment.at` and `deployment.after` come from the start of the
  next round, before either player acts. The observer hands a simulation
  copy to each owner. Neither player's view is given to the other.
  Missing observations are excluded from deployment counts.
- `spawn` retains its existing meaning, the first ready position on
  the owner's next turn. It can be null even when the deployment
  observer saw the unit on the board.

The two cover samples give the military units at or next to the city
and visible patrols within three hexes of the center. `adjacentGuards`
counts friendly military units next to the **settler**. These counts
say nothing about assigned duties. `underAttack` uses the attack
overlay before either side moves.

The verified replay supplies `initiative`. Start counting accepted
orders on the round following completion. Stop at the first owner
order, including an immediate submission, or the recruit's death.
Check the issuing player before the events of each command. A death
during the owner's own submission comes after the owner has acted.
An earlier attack and a later death are counted independently.
`opposingOrders` includes all opposing command types in that window.
A movement in this list can belong to a unit other than the attacker.

## When to move a reserve

For a player with two cities under fog, keep the existing recruitment
cover when a visible military unit comes within three hexes of the
city. A completed queue with no deployment space still releases nearby
reserves. Consider an extra post only when the production forecast
has one turn left and the center is occupied or has an assigned guard.

Check the first two visible, empty neighbors with suitable terrain in
the engine's deployment order. The first must be under attack or
within two hexes of a visible patrol. The second must be clear of both
risks. Terrain inspection rules out empty water and mountain tiles
that cannot serve as an alternative. The engine still determines the
actual deployment at settlement.

Choose a ready ground reserve outside the first ring, one step from
the exposed tile. Preserve existing assignments and skip units already
moved this turn. If the defender occupies the only intermediate hex
between a visible patrol and the opening two steps away, leave its
ordinary orders intact. Break ties by unit ID. The normal movement
query checks reachability and prevents a last step into a live attack.

The rule uses no map, world seed, seat or planning order. It changes
neither production priorities nor the engine's movement, deployment
and combat rules.

## Cases to keep

- Seed 2926, north plans first. The south completed a settler on turn
  32 at (4, 4). It used to appear at (5, 3) next to three friendly
  military units. It started outside the attack overlay but died on
  turn 33 before the south issued an order. The reserve now occupies
  (5, 3). The settler appears at (5, 4) and moves on turn 33.
- Seed 2914, north plans first. The northern recruit appeared at
  (6, 2). The owner had a turn but still had no safe exit immediately
  before submission. The settler died on turn 32 under both policies.
- Seed 3310, north plans first. The southern settler still dies before
  its first ready view. A guard at (3, 4) cannot cover (5, 3) in one
  step. Keep this failure visible even when the ready list is empty.
- Seed 1917, south plans first. A broader trial moved the defender
  from (5, 2) to (5, 3), opening the direct approach from (5, 1).
  The third city arrived on turn 47. The existing route test requires
  a third city by turn 45 without losing the founder. The narrower
  rule restores the original completion on turn 34.

## First orders and losses

Replaying the earlier games confirms the distinction from the exit
report. In the 1,920 original traces, the south lost 51 recruits
within two turns when the north planned first. All 49 without a
ready observation died before an accepted order from the owner.
The new rule reduces those 49 deaths to 35.

The next table adds the 320 new games. Count the first recruit per
player. An early loss means a death within two turns of completion.
The rows about the attack overlay refer to the moment of deployment.

| Measure in 2,240 matches | Before | After |
| --- | ---: | ---: |
| Early losses | 154 | 139 |
| Losses before the first owner order | 62 | 47 |
| South planning second, original seats | 29 | 15 |
| South planning second, swapped seats | 24 | 23 |
| North planning second, both seat assignments | 9 | 9 |
| Losses before an owner order, already in attack range | 28 | 28 |
| Losses before an owner order, outside attack range | 34 | 19 |

All 15 avoided losses were on the southern start, outside the attack
overlay. There were no new deaths before an owner order in these
matches. The effect depends on seat assignment. Fourteen avoided
losses used the original seats and one used swapped seats. The same
player can start in either position. A difference between assignments
alone cannot identify which decision caused it.

### Paired deployment views

The smaller comparison has both owners' deployment observations
under both policies, including surviving units. The observer reproduced
every old field in all 1,280 matches. It found every eligible deployment.
Of the 2,516 player and game pairs with a recruit under both policies,
14 changed deployment tile.

| Measure in 1,280 matches | Before | After |
| --- | ---: | ---: |
| Recruits completed by turn 43 | 2,516 | 2,518 |
| In attack range at deployment | 61 | 61 |
| Adjacent to friendly military at deployment | 1,667 | 1,669 |
| Lost before an owner order | 32 | 23 |
| Of those, outside attack range at deployment | 17 | 8 |
| Lost within two turns | 88 | 79 |

All 32 initial losses before an owner order happened next to friendly
military. The number of nearby defenders alone would have missed
the risk. The new policy prevented all nine such losses with three
adjacent defenders in this smaller comparison.

## All 3,840 Starter games

Each world supplies four games. A loss counts a game once when
either player loses a settler by the stated turn. A reversal means
the winner changes between planning orders with the same seats.

| Measure | Before | After |
| --- | ---: | ---: |
| Northern wins | 2,035 | 2,048 |
| First planner wins | 2,007 | 2,018 |
| Reversals in 1,920 pairs | 903 | 892 |
| Northern / southern third city by turn 45 | 1,815 / 1,599 | 1,815 / 1,604 |
| By turn 60 | 1,891 / 1,770 | 1,893 / 1,770 |
| By turn 90 | 1,928 / 1,834 | 1,928 / 1,834 |
| Neither side founded a third city | 47 | 48 |
| Games with a loss by turn 30 | 50 | 50 |
| By turn 45 | 438 | 419 |
| By turn 60 | 1,087 | 1,070 |
| Reached turn 180 | 868 | 874 |
| Median finishing turn | 125 | 125 |
| Replay-verified commands | 3,728,568 | 3,733,669 |

The change prevented a loss in 19 games by turn 45 and in 17 games
by turn 60. No additional game crossed either loss threshold. All
second-city turns matched in the 2,720 opening games. Score wins in
those games rose from 596 to 602. In the 2,240 matches with detailed
stops, games with a return to a previous tile without discovery rose
from 290 to 292 in the north and from 56 to 58 in the south.

### Planning order

| Each group of 1,920 games | North first, before | North first, after | South first, before | South first, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 1,061 | 1,073 | 974 | 975 |
| Northern third city by turn 45 | 775 | 775 | 1,040 | 1,040 |
| Southern third city by turn 45 | 837 | 842 | 762 | 762 |
| Games with a loss by turn 45 | 322 | 303 | 116 | 116 |
| By turn 60 | 611 | 594 | 476 | 476 |
| Reached turn 180 | 364 | 369 | 504 | 505 |
| Median finishing turn | 118 | 119 | 133 | 133 |

All the reduction in games with losses came when the north planned
first. Sixteen pairs stopped reversing and five new pairs reversed.
Across individual games, 19 winners switched from south to north
and six from north to south. Among the 15 games where a recruit
survived the opponent's first orders thanks to the change, only
five winners switched, three in favor of the north and two in
favor of the south.

### Sensitivity to world selection

| Measure | Earlier 3,520, before | Earlier 3,520, after | New 320, before | New 320, after |
| --- | ---: | ---: | ---: | ---: |
| Northern wins | 1,850 | 1,862 | 185 | 186 |
| First planner wins | 1,846 | 1,856 | 161 | 162 |
| Reversals | 828 | 818 | 75 | 74 |
| Games with a loss by turn 45 | 400 | 382 | 38 | 37 |
| By turn 60 | 994 | 978 | 93 | 92 |

For a paired bootstrap, draw 960 worlds with replacement 10,000
times with Python's `random.Random(3301)` and successive calls to
`choices` on sorted seeds. Keep all four games of a world together
and the same draws for both policies. Sort the changes in percentage
points and take ranks 250 and 9,750, counting from one. Use the
number of pairs as the denominator for reversals.

| Measure | Change in points | Central 95% of resamples |
| --- | ---: | ---: |
| Northern wins | +0.34 | +0.10 to +0.60 |
| First planner wins | +0.29 | +0.03 to +0.57 |
| Reversals | −0.57 | −1.04 to −0.10 |
| Games with a loss by turn 45 | −0.49 | −0.76 to −0.29 |
| By turn 60 | −0.44 | −0.68 to −0.23 |

These ranges describe sensitivity within the sampled Starter worlds.
Only one game on the 80 new worlds avoided a loss by turn 45.
A broader claim about other maps would require more evidence.

## Controls

Recounting the individual observations reproduced all 56 initiative
summaries by starting position and planning order. In the 160
geography controls, revealing extra terrain after the second cities
changed northern and southern third cities by turn 45 from 67 and 72
to 61 and 41. Games with a loss by turn 60 rose from 45 to 73.

All 40 Dravonia records matched the previous run. The 25 full matches
across five maps verified 78,870 commands and ended in 20 score wins,
four domination wins and one conquest.

## Reproduction

Use `10a7b9a7` for the previous policy with the new observations and
`32cd907a` for the deployment policy. The tests use the same Starter
seeds, both seat assignments and both simultaneous planning orders.
Pair on `seed`, `swappedStarts` and `secondPlanner`. The first
authored position is north. The 80 new worlds use seeds 3301–3340
and 3401–3440.

```sh
make test-expansion-initiative test-expansion-departure
make test-expansion-exits test-expansion-routing
make test-expansion-balance test-founder-protection
make test-settler-defense test-expansion-safety
make test-capital-openings test-starter-openings
make test-expansion-geography test-expansion-access
make test-expansion-scouting test-expansion-timing
make test-full-matches
```

The first two lines give 1,280 matches with paired deployment
observations. The next two add 960 earlier matches with recruit
traces. For those earlier matches, replaying the 58 cases with a
loss on the first turn after completion checks every remaining
possible death before an owner order. Running the whole suite on
both revisions also covers those cases.

The opening tests add 480 matches and the ordinary geography control
adds 160. Access, scouting and timing add 320 each. Keep Dravonia,
extra discovery and the five-map full matches separate.

Read `thirdCityByStart` → `first` or `second` → `newSettlersByPlanningOrder`
→ `first` or `second` → `initiative`. The inner order is relative
to the selected starting position. Count each recruit once. Check
`lostBeforeOwner` separately from `lostInTwoTurns`. The latter
includes losses after the owner has acted.

## Follow-up

The [city defense trials](expansion-consolidation.md) cover the
comparison below, including all twelve opening variants.

Track the ten turns after founding the third city. Compare garrisons,
first attacks, captures and territory with production unchanged.
On the original seats with the north planning first, the south now
founds on turn 34 in three useful cases.

- Seed 1919. The city used to arrive on turn 43. A southern domination
  win became a northern score win.
- Seed 2926. The city used to arrive on turn 54. The north still wins.
- Seed 3002. The city used to arrive on turn 59. A northern score win
  became a southern domination win.

Repeat with swapped seats and both planning orders. Check whether
the first difference occurs before founding, during the handoff to
a new guard or later. Keep the saved recruits and measure changes in
northern wins and first-planner wins before merging.
