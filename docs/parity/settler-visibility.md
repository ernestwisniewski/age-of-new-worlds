# Starter discovery trials

On Starter, showing the second player four additional tiles around
(5, 1) was enough for it to found a second city on turn 17 and win
all 20 comparisons. Showing it just the location of the opposing
capital produced no turn-17 expansions. Under ordinary fog the second
player won 11 of the 20 matches.

## What changed between matches

Run `make test-settler-visibility` from the repository root. These
results use `8318cf4e`.
The [test](../../engine/crates/aonw_ai/tests/packaged_ai_start/settler_visibility.rs)
runs ten Starter worlds (1001–1010) in both planning orders with seven
initial discovery settings. Each group of seven keeps the map, deposits,
artifacts, units, countries, AI seeds and planning order fixed.
The games use simultaneous turns at Normal90 pace.

The whole-map setting adds all 49 tiles to a player's discoveries before the
first command. Fog remains enabled. Initial live sight and unit views
stay the same. A chart also reveals [cities](../../engine/crates/aonw_projection/src/city.rs)
on discovered tiles and their effect on [candidate sites](../../engine/crates/aonw_engine/src/city_planning.rs).
The first four settings measure the combined effect of that information.

| Players with a chart | First position wins | First position expands first | Median turn of second position's second city | Games with a settler loss by turn 30 | Verified commands |
| --- | ---: | ---: | ---: | ---: | ---: |
| Neither | 9 | 17 | 47 | 20 | 26,497 |
| First only | 3 | 20 | 43.5 | 20 | 22,874 |
| Second only | 0 | 0 | 17 | 3 | 15,264 |
| Both | 0 | 0 | 17 | 3 | 14,578 |

Each row covers 20 matches. The second position founded a second city
in all 80 games above. The first position did so in 17, 20, 4 and 4 games.
These comparisons reuse worlds and do not estimate independent win rates.

## Local discovery

Three more settings change only the second player's knowledge. The
first player's discoveries stay at their ordinary values. Completing
the ring adds (6, 1), (4, 2), (4, 1) and (5, 0). The capital setting
adds just (2, 1). The third setting combines both changes.

| Additional tiles | Second player's first destination | Second cities founded by that player on turn 17 | Second player wins | Verified commands |
| --- | --- | ---: | ---: | ---: |
| Ring only | (5, 1) | 20 | 20 | 9,297 |
| Capital only | (3, 1) | 0 | 12 | 24,856 |
| Ring and capital | (5, 1) | 20 | 20 | 10,705 |

Each destination refers to the first settler move after founding the
capital. It was identical across all 20 games in its row. The ring
alone reproduced the early founding from the whole-map setting.
This experiment gives the AI extra knowledge only in the test harness.

## From options to a move

At the start of each seat's first planning turn with a ready additional
settler, the test asks the local runtime for city sites and reachable
destinations. It excludes the starting settlers. A missing observation
is null. The `unthreatenedSites` field includes only visible, unoccupied
sites outside reported attack range. The [planner](../game-design/turn-flow-and-action-focus.md#founding-another-city)
also keeps its distance from visible military units that have already
acted. The engine decides whether founding is legal after movement.

- In all 80 whole-map and ordinary comparisons the second position's
  settler was ready at (5, 3) on turn 17. Both (5, 1) and (6, 2) were
  reachable and unthreatened. Without a chart it moved to (4, 3).
  With a chart it could see the full ring at (5, 1), moved there and
  founded a city on that turn. The other site lies on the map edge.
- Under ordinary discovery the first position's settler was ready on
  turn 27 in six games and turn 31 in fourteen. It had no reachable
  candidate at that point. With a chart for the first player alone it
  had one reachable candidate outside the unthreatened set. The median
  turn of its second founding fell from 40 to 32 among games where it
  founded one.

The [replay reader](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events.rs)
records the first executed settler move order after a player's first
founding. Its endpoints can span multiple hexes. It also checks for a
settler death in the receipt of the first accepted attack. A death
later in the same round does not count toward that measure.

## Route changes under ordinary fog

The [earlier trials](starter-openings.md) used the same generated worlds
and starting positions. Across 320 matches on seeds 1031–1070 and
1201–1240, the new routing reduced second-planner wins from 197 to 191.
First-position wins fell from 79 to 73. Reversing the planning order
changed 47 of 160 winners in both versions.

In all 320 new matches the second position's first settler move after
founding ended at (4, 3). The first position killed a settler with the
first attack every time. The median loss turn remained 20.5. The patrol
check covers visible risks and leaves this opening problem unresolved.

A separate experiment preferred unexplored destinations farther from
home with at least two known, unclaimed neighbors. Across 80 ordinary
games on seeds 1001–1020, the first position founded a second city by
turn 40 in 78 games instead of 38. The median first settler loss moved
from turn 20.5 to 17.5. We discarded that rule.

## Losing sight of the guard

We inspected the second player's view before and after each turn on
the 20 ordinary openings in the discovery suite. All 20 followed the
same sequence.

| Turn | Second position's settler | Information at the start of its turn |
| --- | --- | --- |
| 17 | (5, 3) to (4, 3) | No known foreign city |
| 18 | (4, 3) to (3, 2) | No known foreign city |
| 19 | (3, 2) to (3, 3) | A warrior guards the city at (2, 1) |
| 20 | (3, 3) to (3, 1) | The city remains known. Its guard is out of sight |

The [fallback move ranking](../../engine/crates/aonw_ai/src/actions.rs)
still favors proximity to known opponents, including cities. A visible
patrol rules out nearby destinations. When the guard disappears from view,
the city remains a target for that ranking.

In 80 exploratory games on seeds 1001–1020 we excluded fallback moves
within two hexes of known enemy cities. Once a founder knew of a foreign
city, we also removed its preference for approaching opponents. Settler
losses by turn 30 fell from 80 games to zero. First-position wins fell
from 25 to 17 and second-planner wins from 45 to 29. Preferring visible
destinations within that variant gave the same totals. Removing only
cities from the list of pursuit targets while keeping the exclusion zone
left the first position with five wins. We kept these experiments out
of the planner.

## Regression coverage

The six suites ran 725 games and verified 1,003,897 commands. The totals
count the 140 discovery matches once and exclude temporary policy trials.
Several suites share initial worlds.

| Command | Games | Verified commands |
| --- | ---: | ---: |
| `make test-settler-visibility` | 140 | 124,071 |
| `make test-starter-openings` | 320 | 404,592 |
| `make test-start-rotation` | 80 | 148,484 |
| `make test-start-validation` | 80 | 141,593 |
| `make test-starter-order` | 80 | 101,846 |
| `make test-full-matches` | 25 | 83,311 |

The five-map suite covered 13,172 AI turns. Its busiest turn used 23 of
256 commands. Of the 20 AI-only games, 19 ended on score and one on
domination. The five observer games ended four times on score and once
on domination.

## Next comparison

On fresh seeds, record when each capital starts and completes its first
worker and settler, then compare the city sites still available to the
slower side. A useful policy should reduce early settler casualties
without leaving the later starter unable to expand.
