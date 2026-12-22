# Scouting before the second city

The [access trials](expansion-access.md) found that the northern
Starter position almost never founded a third city by turn 45 when
it planned first. A choice made by the **southern** settler explains
part of that difference. Its position changes the field available to
the first worker. The worker's route can then reveal a different site
before the settler commits.

## One opening in both orders

On seed 2301 with authored seats, the southern settler starts turn 16
at (3, 3) with 22 discovered hexes. Under the earlier policy:

- When the north plans first, the southern settler sees its rival at
  (2, 2) and moves to (2, 3). The worker targets (4, 3) on the next
  turn and discovers nothing. The second city goes to (1, 3).
- When the south plans first, the rival is at (3, 2). The southern
  settler steps back to (4, 3). The worker targets (3, 4), moves via
  (5, 4) and (5, 5), and discovers five hexes. The settler eventually
  founds at (1, 5).

With the new policy, the southern settler moves to (4, 3) on turn 16
in both orders. The worker takes the second route. The city goes to (1, 5) on turn 20 when the north plans first and
turn 18 when the south plans first. A regression test checks for
worker discovery before founding and the same city location in both
orders. The capital guard keeps its post. There is no separate scout
in this opening.

## What changed

The [settlement planner](../../engine/crates/aonw_ai/src/policy_actions/settlement.rs)
can now regroup a settler during first expansion under fog. This
requires a worker in production, a settler outside danger and no safe,
unoccupied candidate with five known free neighbors. The nearest
visible rival founder must be two hexes away. Both founders must be
within two hexes of a candidate and the rival at least as close.

The [scouting policy](../../engine/crates/aonw_ai/src/policy_actions/settlement/scouting.rs)
counts only safe, unoccupied candidates with at least three known
free neighbors. It looks for alternatives more than two hexes away
from every visible rival founder. The move must put more of these
alternatives within two hexes of the settler. The destination must be
visible, reachable, friendly, vacant, clear of known threats and away
from foreign units. Geometric distance estimates the choices available
after a move. It cannot guarantee a route or legal founding.

When choosing among equally distant second city sites, the planner
can favor a less crowded edge if both sites offer the same growth
space and both are reachable now. This keeps the preference for a
complete ring over a closer incomplete site.

Worker automation, production, guard orders, sight and founding rules
are unchanged. The planner uses no map name, seat, order, seed or
hidden terrain. A trial that allowed regrouping with a worker already
in the field led to losses before the second city in fast openings.

## Measuring discoveries

Run `make test-expansion-scouting` for two sets of 40 Starter worlds.
Each world is played with both assignments of players to positions
and both simultaneous planning orders. The northern position starts
at (2, 1), the southern one at (4, 4). A pair keeps the world and
seat assignment fixed and changes only the planning order.

The [observer](../../engine/crates/aonw_ai/tests/packaged_ai_start/scouting.rs)
records each player's view at the start of turns through turn 30
with one city and a ready settler. It records candidates, growth,
occupation, route safety, visible rivals and worker status. A move
records its path, the discovery count immediately before the command
and newly discovered hexes in its recipient's view patch. The worker
target can differ from its last step. Discoveries at round settlement
can involve multiple units or border growth and are left unattributed.
A turn-start sample can differ from the view at a later command.

| Measure | Seeds 2301–2340 | Seeds 2401–2440 |
| --- | ---: | ---: |
| Northern third city by turn 45, north plans first (80 games) | 0 → 43 | 0 → 36 |
| Northern third city by turn 45, south plans first (80 games) | 64 → 64 | 54 → 54 |
| Southern third city by turn 45, north plans first (80 games) | 34 → 13 | 21 → 11 |
| Southern third city by turn 45, south plans first (80 games) | 5 → 5 | 18 → 18 |
| Both second cities by turn 25 (160 games) | 160 → 160 | 160 → 160 |
| Games with a settler loss by turn 30 | 18 → 10 | 16 → 4 |
| Games with a settler loss by turn 60 | 71 → 58 | 63 → 51 |
| Median finishing turn | 130.5 → 143.5 | 109.5 → 114.5 |

Across these 160 pairs, the southern second city changed location
between orders in 136 pairs before and 36 after. The two batches
contributed 16 and 20 changes respectively under the selected policy.
The southern worker
discovered terrain during the observation window in 170 of 320 games
before and 270 after. North won 173 games before and 172 after. The
first planner won 135 before and 134 after. The second set of worlds
was reserved for confirmation.

## Earlier Starter worlds

The [access baseline](expansion-access.md) and the selected policy
use the same 480 worlds and four combinations per world. These
1,920 matches exclude the 320 scouting games above. A loss counts
a game once if either player lost a settler by the stated turn.
A reversal means changing only the planning order changed the winner.
Third cities count completed founding events for each player.

| Measure | Previous | Selected |
| --- | ---: | ---: |
| Northern wins | 939 | 936 |
| First planner wins | 933 | 930 |
| Draws | 0 | 0 |
| Reversals in 960 pairs | 471 | 458 |
| Both second cities by turn 25 | 1,914 | 1,914 |
| Northern / southern third city by turn 45 | 549 / 451 | 869 / 339 |
| By turn 60 | 561 / 1,010 | 910 / 751 |
| By turn 90 | 566 / 1,253 | 924 / 916 |
| By the end of the game | 570 / 1,265 | 934 / 923 |
| Neither player founded a third city | 85 | 63 |
| Games with a loss by turn 30 | 134 | 68 |
| By turn 45 | 424 | 353 |
| By turn 60 | 858 | 737 |
| Median finishing turn | 102 | 111 |
| Replay-verified commands | 1,673,697 | 1,769,779 |

No game in this sample recorded **both** players founding a third
city. The close totals by turn 90 hide a substantial early lead for
the north. The order gap in northern third cities by turn 45 fell
from 547 games to 227. When the north planned first, the lead in
third cities by turn 45 switched from south to north.

| Measure in 960 games per order | North plans first | South plans first |
| --- | ---: | ---: |
| Northern wins | 456 → 453 | 483 → 483 |
| Northern third city by turn 45 | 1 → 321 | 548 → 548 |
| Southern third city by turn 45 | 271 → 159 | 180 → 180 |
| Northern third city by turn 90 | 4 → 362 | 562 → 562 |
| Southern third city by turn 90 | 869 → 532 | 384 → 384 |
| Games with a loss by turn 60 | 574 → 453 | 284 → 284 |
| Median finishing turn | 102 → 114.5 | 102 → 102 |

On the 320 access games, the north had a land connection when its
next settler was first ready in 113 → 189 games. The south went
from 234 to 186. The north had a ready settler by turn 45 in all
320 games under both policies. The south went from 304 to 312.
The connection test ignores unit traffic and military threats.

Across all 2,240 ordinary games, the north won 1,108 and the first
planner won 1,064. The selected policy recorded 82 games with a loss
by turn 30 and 846 by turn 60, down from 168 and 992. Median length
rose from 105 to 112 turns. Replays verified 2,081,084 commands.
These totals include worlds used to develop the policy.

## Controls and reproduction

On Dravonia the 40 access records were identical, including 95,685
verified commands. Both sides founded third cities by turn 45 in
all 40 games. In 160 paired geography trials on 40 Starter worlds,
revealing the map after both second cities changed the selected
policy's turn 45 third city counts from 69 / 27 to 69 / 32 and
games with a loss by turn 60 from 63 to 76. These extra runs
are excluded from the ordinary totals.

Run the following targets for the 1,920 ordinary games, Dravonia
and the additional discovery runs.

```sh
make test-expansion-safety test-founder-protection test-settler-defense
make test-capital-openings test-starter-openings test-expansion-balance
make test-expansion-geography test-expansion-access
```

Use the ordinary result of each geography pair. Match by map, seed,
swapped starts and second planner. The previous policy is
`28439c6c`. The new behavior is in `349a578e` with helper extraction
in `75a3d8b4`. For the earlier scouting results, use the test files
and Makefile from `8ff40aa6` with the previous policy and run only
`make test-expansion-scouting`. The separate regression test expects
the new behavior. Each batch prints a summary after its 160 games.

The separate `make test-full-matches` run verified 78,172 commands
in 25 games across Starter, Dravonia, Myranth, Terenos and Verdantia,
covering both turn modes and human observer games.

## Next comparison

The [timing trials](expansion-timing.md) follow up on this question.

Trace the interval between a settler becoming ready and the first
legal founding opportunity for the third city. Compare access, travel
time, threat exposure and turns waiting for a route in both orders.
In particular, check whether southern settlers can safely use their
remaining sites earlier. Track the finishing turn alongside losses
and the turn 45 and turn 90 counts. The current policy reduces losses
but slows games when the north plans first.
