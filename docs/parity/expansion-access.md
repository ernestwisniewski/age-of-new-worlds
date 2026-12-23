# Land access for the next settler

On Starter, moving the second city away from the middle of a group of
sites often leaves a route from the northern cities to the west. The
first position now builds more third cities. Most of the gain comes
when that position plans second. Keep the two orders separate when
evaluating the next policy.

## What the AI can see

The [settlement planner](../../engine/crates/aonw_ai/src/policy_actions/settlement.rs)
uses the player's known city sites and unclaimed tiles. When a settler
can reach its usual second city site now, the planner counts adjacent
candidate centers. If at least three are candidates it considers
farther sites with fewer such neighbors and at least five free tiles.
A safe, visible move must reach the site or finish one hex away. The
founder may settle on the intermediate tile after it moves.

Adjacent candidates measure local crowding. Some could still conflict
under minimum city spacing. The AI has no access to the observer's
map, future borders, starting position labels or planning order.

For the second city the AI takes the engine's highest-ranked first
ring tiles if the entire choice is discovered and the nearest known
rival city is more than three hexes away. Without a known rival, the
previous tile order is preserved. For a third or later city the AI can
use a site with three or four free neighbors if it can get there now.
It still prefers larger rings. Three leaves room for both initial
claims and one more tile to grow under the standard rules.

## Measuring access

Run `make test-expansion-access`. Each world uses both seat assignments
and both simultaneous planning orders, with country choices fixed and
ordinary fog throughout. Match rows by map, seed, swapped starts and
second planner. The first Starter position is (2, 1), the second is
(4, 4). Either player can occupy either position.

The [geography observer](expansion-geography.md) measures physical
land connections from friendly cities to remaining sites. It ignores
unit traffic, military threats and movement points. An available
connection can lead to an undiscovered site. The first ready turn
through turn 45 is sampled **before** planning, using the last
settled borders from an earlier round.

- Connected means at least one site has a land route.
- Blocked means no site has a route under current borders but there
  is one if the observer allows crossing foreign territory.
- If neither test finds a route the settler can be ready and count
  in neither group. A missing ready turn is recorded separately.

The observer also records the first loss of a connection from the
round when both sides have two cities until the first third city or
the end of turn 45. It matches newly closed tiles with claims from
the same replay round. Multiple claims may coincide with a closure.

The table compares the previous and selected policies. Each column
covers 160 games. The second set of worlds was reserved for
confirmation. All four player and planning order combinations share
the same world, so each column contains 40 distinct worlds.

| Measure | Seeds 2101–2140 | Seeds 2201–2240 |
| --- | ---: | ---: |
| First position ready by turn 45 | 159 → 160 | 160 → 160 |
| Connected when ready | 6 → 62 | 5 → 51 |
| Blocked when ready | 152 → 95 | 155 → 109 |
| Lost access before the first third city | 158 → 100 | 156 → 110 |
| Second position ready by turn 45 | 156 → 156 | 149 → 148 |
| Connected when ready | 154 → 117 | 147 → 117 |
| Blocked when ready | 0 → 0 | 0 → 0 |
| First position third city by turn 45 | 2 → 53 | 2 → 42 |
| Second position third city by turn 45 | 33 → 28 | 34 → 32 |
| Games with a settler loss by turn 60 | 79 → 80 | 82 → 76 |
| First position wins | 77 → 74 | 86 → 72 |
| First planner wins | 78 → 60 | 90 → 82 |
| Median final turn | 111.5 → 92.5 | 118 → 101.5 |

On the first 160 Starter games, the second position moved from (1, 3)
to (1, 5) in 58 openings. Closures coinciding with the southern
capital's claim at (2, 4) fell from 140 to 82. Another 18 coincided
with a claim at (5, 4) under each policy. The first position's
additional connections also leave fewer sites for its opponent.

## Comparing complete games

The baseline is the [previous policy](expansion-balance.md) with
observation added at `85dfac82`. The selected AI is `584ca9bc`. The
confirmation test was added at `f7126fb2`. To reproduce the earlier
policy on these worlds, apply the test and Makefile changes from
`f7126fb2` to `85dfac82`. For the earlier 1,440 games use the first
six targets in the expansion balance report. Run
`make test-expansion-geography` for the separate 160 ordinary games
and their 160 discovery experiments.

A loss counts a game once if either player lost a settler by the
specified turn. A reversal means swapping the planning order changed
the winner for the same world and seat assignment. All comparisons
below use ordinary fog unless stated otherwise.

| Measure | Earlier 1,440 Starter games | All 1,920 Starter games |
| --- | ---: | ---: |
| First position wins | 758 → 715 | 1,000 → 939 |
| First planner wins | 784 → 721 | 1,023 → 933 |
| Draws | 0 → 0 | 1 → 0 |
| Reversals | 360 → 343 | 481 → 471 |
| First position third city by turn 45 | 34 → 410 | 44 → 549 |
| Second position third city by turn 45 | 359 → 358 | 451 → 451 |
| First position third city by turn 60 | 38 → 419 | 50 → 561 |
| Second position third city by turn 60 | 988 → 760 | 1,312 → 1,010 |
| Games with a loss by turn 30 | 106 → 106 | 134 → 134 |
| Games with a loss by turn 45 | 331 → 325 | 430 → 424 |
| Games with a loss by turn 60 | 707 → 627 | 952 → 858 |
| Median final turn | 116 → 104 | 116 → 102 |
| Replay-verified commands | 1,345,235 → 1,263,650 | 1,792,243 → 1,673,697 |

The second founding turns matched across all 1,920 games. In the
earlier 1,440, the capital production milestones also matched. By
turn 60, 164 of those games avoided a previous loss and 84 incurred
a new one.

By turn 60, at most one side had founded a third city in each game.
Across all 1,920 games the number with a third city by then rose from
1,362 to 1,571. The second position still won more of these races,
but its count fell from 1,312 to 1,010. The median game ended 14 turns
earlier under the selected policy.

### Planning order still matters

| Measure in 960 games per order | First position plans first | Second position plans first |
| --- | ---: | ---: |
| First position wins | 532 → 456 | 468 → 483 |
| First position third city by turn 45 | 1 → 1 | 43 → 548 |
| Second position third city by turn 45 | 211 → 271 | 240 → 180 |
| Games with a loss by turn 45 | 346 → 343 | 84 → 81 |
| Games with a loss by turn 60 | 606 → 574 | 346 → 284 |

The entire net gain of 505 early third cities for the first position
came when it planned second. On the confirmation worlds the first position
had a connection in just one game out of 80 when planning first under
either policy. When planning second it went from four to 50. Win rates
near half across all games can hide very different openings.

## Variants and controls

In the trial allowing two free neighbors for later settlers, games
with a loss by turn 60 fell from 79 to 70 on seeds 2101–2140. The
first planner won just 48 of 160 games and the first starting position
won 64. That trial also ranked the second city's first ring in the
absence of a known rival. On Dravonia the first position won 35 of
40 games in the trial, up from 25. The selected policy requires
three free tiles for later cities and a known rival before ranking
a second city's first ring.

On Dravonia (seeds 2102–2111) both positions had a connection at
readiness and a third city by turn 45 in all 40 games under both
policies. First position wins went from 25 to 26, first planner wins
from 23 to 22 and games with a loss by turn 60 from one to two.
Median length stayed at 180 turns. This is a small control group.

On Starter seeds 2001–2040, the selected AI founded 44 and 33 third
cities by turn 45 under ordinary fog. Revealing the map after both
second cities raised those counts to 47 and 43. Games with a loss by
turn 60 rose from 75 to 82. The discovery runs are excluded from the
1,920 games above.

The separate `make test-full-matches` run verified 78,598 commands
across 25 games on five maps, including both turn modes and human
observer games.

## Next comparison

The [scouting trials](expansion-scouting.md) follow up on this question.

Trace what the second position can see just before it moves the
first additional settler. Pair the same world and seat assignment in
opposite planning orders. Record newly visible city sites, units
responsible for revealing them, occupation and available safe steps.
Test whether a scout can reveal an alternative before the settler
leaves. Keep the capital guard in place and compare both orders for
third cities, settler losses and match length. Avoid giving either
planner extra sight or a bonus tied to its place in the order.
