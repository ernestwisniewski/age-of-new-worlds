# Settler recruitment and movement under pressure

The [previous trials](founder-protection.md) identified two different
ways to lose a settler. The first involves a move toward a known city
under fog. The second begins with production several turns before a
new recruit can move. Both decisions belong to the Rust AI and use
the current player's view. The replay can reveal who attacked later.

## Two openings on Starter

Run `make test-expansion-safety` and select seeds 1527 and 1509. The
first starting position is (2, 1). Its owner is player 1 unless
`swappedStarts` is true. Each owner plans first and last in separate
games. The outcomes below refer to that starting position.

On **1527**, the settler was at (3, 1) on turn 16. The only friendly
warrior was defending the capital. The settler had no planned site
and saw no foreign unit. The ordinary movement score took it back to
(3, 2), two hexes from the remembered city at (4, 4). The replay shows
a warrior leaving that city for (3, 3) and killing the settler. The new
fallback avoids closing to within two hexes of an unseen city when
cities are the only known opponents. When planning first, either owner
now founds on turn 18. When planning last, each still founds on turn 14.

On **1509**, the second city at (5, 1) ordered a settler on turn 25
while a visible enemy warrior was at (5, 3). Production finished on
turn 28. On turn 29 the settler at (6, 2) faced a warrior at (5, 2).
The city center was occupied by its own guard and the only reachable
destination, (6, 3), was also under attack. Waiting for the recruit
to move left no safe exit. With the new production decision neither
owner loses a settler by turn 30 in either order. The second city still
opens on turn 18 when planning first and turn 19 when planning last.

## Paired comparison

The baseline at `47eac701` runs the AI from `c7490677` with the same
report fields as the new policy at `00d3c28f`. All 1,280 games per
policy use Starter, Normal90, simultaneous planning and ordinary fog.
In each pair the world, countries and seat assignment stay fixed while
planning order changes. Each world supplies two pairs. We used seeds
1701 through 1740 to examine alternatives and reserved 1801 through
1840 until both decisions were fixed.

Losses count games with at least one settler death by the stated turn.
An early loss before expansion includes the turn of the owner's second
founding and cases where the owner never founded again. Founding times
count the owner's second and third founding events, even after a capture.
A reversal means the two planning orders produce different winners
or a win in one game and a draw in the other. Early means by turn 30.

Read each cell from the earlier policy to the new one.

| Measure | Previous 960 games | 1701–1740, 160 games | 1801–1840, 160 games |
| --- | ---: | ---: | ---: |
| First planner wins | 565 → 504 | 103 → 80 | 77 → 79 |
| First starting position wins | 493 → 502 | 85 → 76 | 83 → 85 |
| Draws | 1 → 0 | 0 → 0 | 0 → 0 |
| Reversals | 241 → 230 | 39 → 36 | 43 → 37 |
| First planner wins both games | 163 → 127 | 31 → 18 | 20 → 18 |
| Last planner wins both games | 77 → 103 | 8 → 18 | 23 → 19 |
| Loss by turn 30 | 125 → 72 | 9 → 18 | 17 → 16 |
| Early loss before or at second founding | 42 → 6 | 0 → 0 | 8 → 0 |
| Early loss without moving | 72 → 56 | 6 → 16 | 8 → 12 |
| Loss by turn 45 | 406 → 277 | 63 → 53 | 64 → 56 |
| Loss by turn 60 | 704 → 604 | 117 → 105 | 126 → 105 |
| First position founds again by turn 30 | 920 → 956 | 160 → 160 | 152 → 160 |
| Second position founds again by turn 30 | 958 → 958 | 160 → 160 | 160 → 160 |
| First position founds a third city by turn 45 | 12 → 22 | 1 → 0 | 2 → 7 |
| Second position founds a third city by turn 45 | 288 → 325 | 46 → 60 | 41 → 55 |
| Players with a third founding by turn 60 | 697 → 721 | 110 → 124 | 112 → 121 |
| Median final turn | 124 → 121 | 122.5 → 113.5 | 134.5 → 131.5 |
| Domination wins | 681 → 780 | 113 → 124 | 102 → 119 |

The first planner won 663 of 1,280 games (51.8%), down from 745
(58.2%). The first starting position won 663, up from 661. They are
separate measures. Reversing the planning order still changed the
result in 303 of 640 pairs, down from 323. No founding order was
interrupted through turn 30 in either version. All recorded capital
worker and first settler production milestones matched.

A settler died by turn 30 in 106 games, down from 151. The new AI
avoided a loss in 141 games and incurred a new one in 96. Ten games
had a loss in both versions. By turn 45 the count fell from 533 to
386, with fewer losses in every group. The median finish moved from
turn 125 to 123. Domination wins rose from 896 to 1,023.

Third cities appeared earlier overall but the starting positions
remain uneven. By turn 45 the first position had founded a third city
in 29 games and the second in 440. Across both positions 966 players
had founded three cities by turn 60, up from 919. By match end that
count fell from 1,244 to 1,238. These are repeated fixtures on one map.

## Recruitment trade-offs

Once the empire has two cities, the planner can skip a new settler in
a threatened city when another city is outside the usual patrol and
attack checks. An existing order continues. A safer city may be busy,
so the decision can delay recruitment. If every city is threatened
the ordinary priorities still apply.

The following trials all use the same movement change on worlds
1501–1540 and 1701–1740. Each row covers 320 games. The wider radius
screened the producing city for a visible military unit within three
hexes. The check for a safer alternative city stayed unchanged.

| When to defer a settler | Early loss | First planner wins | First position wins |
| --- | ---: | ---: | ---: |
| Adjacent enemy military unit | 8 | 186 | 162 |
| Pressure and no military unit in the center | 18 | 200 | 162 |
| Military unit within three hexes | 0 | 143 | 73 |
| Usual pressure check, selected | 28 | 161 | 153 |

The usual check kept both win counts closest to half and protected
the first expansion on these worlds. There is a cost for later recruits.
On 1701–1740 early losses doubled and deaths before a first move rose
from 6 to 16. The confirmation set also had more early losses without
movement despite fewer losses overall.

## Reading a replay

- `earlySettlerLosses` reports each owner's first settler death through
  turn 30. The entry records the recruit, attacker, producing city,
  completion turn and whether the settler actually moved. Initial units
  and detached settlers may lack production details. An unexecuted move
  order does not count as a move.
- `settlerLossTurns` tracks the first loss by owner across the full
  match. Compare it with `secondCityTurn` and `thirdCityTurn`. Missing
  milestones stay absent. Use `interruptedFounders` for accepted orders
  interrupted before settlement.
- `firstPlannerWinsBoth` and `lastPlannerWinsBoth` count pairs where
  the winning seat switches with planning order. A draw contributes to
  neither. The totals describe these deterministic games only.

## Verification

The first five targets cover the paired comparison. To repeat both
groups at either policy commit, use the current
[`settler_defense` test](../../engine/crates/aonw_ai/tests/packaged_ai_start/starter_order.rs)
with offsets `700..740` and `800..840`. The two commits originally ran
the first group alone. The table counts each completed game once for
the new policy and excludes trial runs and baseline replays.

| Target | Games | Replay-verified commands |
| --- | ---: | ---: |
| `make test-settler-defense` | 320 | 386,929 |
| `make test-expansion-safety` | 320 | 374,206 |
| `make test-founder-protection` | 160 | 190,634 |
| `make test-capital-openings` | 160 | 189,259 |
| `make test-starter-openings` | 320 | 360,715 |
| `make test-settler-visibility` | 140 | 148,712 |
| `make test-full-matches` | 25 | 80,722 |
| `make test-start-rotation` | 80 | 139,810 |
| `make test-start-validation` | 80 | 138,365 |
| `make test-starter-order` | 80 | 95,067 |
| Total | 1,685 | 2,104,419 |

The five-map suite exercised 12,722 AI turns. Its busiest turn used
20 of 256 commands. On Dravonia the first position won 24 of 40
rotation games and 31 of 40 validation games. Neither group lost a
settler by turn 30.

## Next comparison

All 98 losses on turn 30 followed a turn 29 recruit at (5, 1) when
the first position planned first. In 82 cases the recruit never moved.
On world 1708 the threat near that city receded on turn 26, allowing
an order one turn after the city started a granary. By turn 30 a
warrior at (5, 2) could attack both the recruit and its only exit.

Compare the defender's available attacks before the recruit appears
on 1708 with the second position's loss at the capital on 1801. Check
whether covering the exit can help without leaving the center open.
Keep measuring third cities by starting position, losses through
turn 60 and wins in both planning orders.
