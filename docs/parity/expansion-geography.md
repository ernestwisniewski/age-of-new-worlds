# Who can reach the last city site on Starter?

Borders closed the route from the first position before its next
settler was ready. In the most common layout this happened in all
154 ordinary games and all 154 games with the map discovered. The
first closure came on turns 20–25. The first ready settler from that
position appeared on turn 29 at the earliest.

## Reproduce the comparison

Run `make test-expansion-geography` for 40 additional Starter worlds
(seeds 2001 through 2040). Each seed uses both seat assignments and
both simultaneous planning orders. Countries stay fixed. The first
position starts at (2, 1) and the second at (4, 4).

Each of the 160 rows pairs an ordinary Normal90 match with a second
run from the same start. The ordinary replay identifies the round
when both sides have founded their second city. Only completed
foundings count. The comparison skips openings that end or have a
third founding by that round. All 160 qualified here.

After verifying the replay through that round, the second run gives
both players a fully discovered map. Units retain their live sight
and fog stays enabled. Discovery can disclose cities, borders and
resources. The next replay starts from the changed state at the
previous event offset. Initial stamps, second founding turns, city
locations and the opening access history must match across each pair.

## How much room is left?

The packaged terrain and minimum center distance leave nine possible
sites beyond the two starting capitals. Before considering claims,
22 pairs and 16 triples of those sites respect the distance rule.
No set of four does. As long as both capitals remain in place, the
map can support **at most five simultaneous cities**. A third city for
each player would require six.

| Second cities by starting position | Pairs | Remaining sites at both second foundings | First position can reach after turn 27 | Second position can reach after turn 27 |
| --- | ---: | ---: | ---: | ---: |
| (5, 1) and (1, 3) | 154 | 2 | 0 | 2 |
| (5, 1) and (2, 6) | 6 | 3 | 3 | 3 |

In the common layout the remaining centers at (2, 6) and (3, 6) are
adjacent. Founding at either excludes the other. At the end of turn
18 or 19, both sides still had a land connection to both sites.
The next table counts the first round in which a foreign claim
closed the last crossing from the first position. Both discovery
conditions produced the same counts.

| Round | 20 | 21 | 22 | 23 | 24 | 25 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| First closures | 88 | 20 | 6 | 16 | 22 | 2 |

The final newly closed land tile was (2, 4) in 128 games and (5, 4)
in 26. For example, on seed 2001 with the original seats and player 1
planning first, both second cities were in place by turn 18. Claiming
(2, 4) on turn 24 closed the last crossing. The first position's
settler became ready on turn 40.

### Reading the access history

Each arm records changes in `access` at the end of rounds through 45.
Use the latest record at or before the round of interest. For each
starting position, `sites` counts planning candidates on a fully
discovered private copy of that state. The copy never guides a move.
The calculation starts from all friendly city centers and ignores
units, movement points and threats. It gives an upper bound on the
number of sites connected by land at that instant.

- `currentBorders` applies the game's current diplomatic access rules.
- `throughTerritory` permits crossing foreign land for the calculation.
  Foreign city centers remain blocked in both cases.
- `closed` lists the passable land excluded by the current borders.

In all 154 common openings, allowing passage in the calculation
restored access to both sites at turn 27. The closure can be temporary.
Under ordinary fog, the first position had a ready settler by turn 45
in 152 of these games. In 150 of them the border still blocked both
sites at the end of the preceding round.

## What the actual settlers could do

Each cell counts games out of 160 per condition through turn 45.
The arrows go from ordinary play to full discovery after the second
cities. The observations use the [third city trials](expansion-balance.md)
and only the player's view before planning.

| Milestone | First position | Second position |
| --- | ---: | ---: |
| Ready settler | 158 → 157 | 154 → 148 |
| Known candidate | 8 → 151 | 103 → 144 |
| Route ending on an unoccupied candidate | 7 → 9 | 101 → 144 |
| Route with a safe target and visible stopping point this turn | 7 → 9 | 100 → 144 |
| Visible site reachable safely this turn | 6 → 7 | 57 → 52 |
| Accepted founding order | 6 → 5 | 25 → 32 |
| Third city founded | 6 → 5 | 25 → 32 |

The route planner can return an approach to an occupied destination.
Only routes ending on the site count. A safe stopping point does not
guarantee safety along the entire path. An accepted order also catches
a settler that moves and completes a draft within one planning turn.
Under ordinary fog, all six third cities for the first position came
from the six less common openings. The sample is too small to treat
those second city locations as a winning strategy.

| Match outcome | Ordinary | Fully discovered |
| --- | ---: | ---: |
| First position wins | 79 | 93 |
| First planner wins | 71 | 85 |
| Games with a settler loss by turn 45 | 36 | 57 |
| Games with a settler loss by turn 60 | 84 | 104 |
| Median final turn | 120 | 126.5 |
| Replay-verified commands | 151,067 | 164,070 |

## Decisions and next comparison

This branch keeps the [previous settlement policy](expansion-balance.md).
We tried letting a safe settler wait on friendly ground when no exact
route existed to any of up to four known sites. Across the previous
1,440 ordinary games, both versions had 331 games with a settler loss
by turn 45 and 707 by turn 60. The first position's third cities by
turn 45 fell from 34 to 33. On seed 1520, with the original seats and
player 1 planning first, a delay cost that player the founding at (2, 6)
on turn 41. A route can reopen as units and borders change.

A separate trial accepted an approach to a second city with just two
known free neighbors when no standard approach worked. On seeds
1501 through 1510 the third cities by turn 45 moved from 1 versus 6
to 12 versus 11, but the median final turn rose from 96.5 to 180.
Neither experimental rule was retained.

Next compare second city choices and early territorial growth while
the crossing is still open. Keep live fog and normal diplomacy. Test
whether a player can preserve an exit using only discovered terrain.
Measure access when the next settler becomes ready, losses through
turn 60, match length and wins in both planning orders. Use Dravonia
as a control before generalizing from a five-city map.
