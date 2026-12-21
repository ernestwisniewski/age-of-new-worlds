# Victory progress and starting positions

See the [subsequent Starter trials](starter-openings.md) for a larger sample.

On 21 December 2026 the planner at `e152eba3` completed all 265 runs in
four local suites. Replay verification covered 431,463 commands. The
suites share openings, so the counts describe these test cases only.

| Command from the repository root | Runs | Commands checked |
| --- | ---: | ---: |
| `make test-full-matches` | 25 | 79,520 |
| `make test-starter-order` | 80 | 80,912 |
| `make test-start-rotation` | 80 | 136,834 |
| `make test-start-validation` | 80 | 134,197 |

## Isolating position, country and turn order

Both new [duel tests](../../engine/crates/aonw_ai/tests/packaged_ai_start/starter_order.rs)
use simultaneous turns, fog of war, Normal90 and the first two seats.
The first position means the location originally occupied by player one.
On Starter the settler starts are (2, 1) and (4, 4). On Dravonia they
are (10, 7) and (30, 22). Dravonia normally supports four seats.

The [opening helper](../../engine/crates/aonw_ai/tests/packaged_ai_start.rs)
exchanges identities and ownership in memory, leaving unit coordinates
and world generation order intact. Each duel uses the same deposits and
artifacts after swapping sides. AI seeds stay with their seats. Within
each pair the initial stamps must match and only the planning order changes.
The first attack comes from verified receipts.

The rotation suite also exchanges Poland and Germany. Every other logged
field agreed between the two country assignments in these runs. Each map
therefore has five generated worlds with eight arrangements per world.
The validation suite uses ten different worlds per map with four
arrangements each, keeping country assignments fixed.

## What changed when settlers planned their route

Compare the same harness with the planner at `bf581e31` and after
`ca407f85`. The latter asks the engine for disclosed sites and checks
for a full ring of known unclaimed neighbors. It moves only toward a
closer visible step outside reported attack range and checks again next
turn. Cities can still be founded locally when the engine allows it.
Neither map nor starting coordinates changed.

Each row contains 40 games in 20 pairs. The last column counts pairs in
which reversing the order changed the winning player or produced a draw.

| Map and world seeds | First position wins, before → after | Second planner wins, before → after | Changed pairs, before → after |
| --- | ---: | ---: | ---: |
| Starter 1001–1005 | 26 → 24 | 22 → 20 | 2 → 0 |
| Dravonia 1002–1006 | 0 → 26 | 20 → 10 | 0 → 10 |
| Starter 1021–1030 | 16 → 18 | 32 → 34 | 12 → 14 |
| Dravonia 1022–1031 | 2 → 18 | 18 → 23 | 2 → 13 |

On the independent Dravonia seeds the first position won 18 games, the
second won 21 and one ended in a draw. The strong geographic bias decreased,
but reversing planning order changed more outcomes. On the independent
Starter seeds the second planner won 34 games. The opening still has an
order effect. In both new suites the original first position attacked first
in every game. More seeds and other seat pairs are needed before editing
the maps.

An earlier experiment routed settlers to the nearest disclosed site
without checking its surroundings. On the rotation seeds it split
Dravonia 20–20 but lost all 40 games from the first position on Starter.
The planner retains the space check.

The [earlier paired benchmark](ai-planning.md) swaps coordinates, which
can change generated resources. It remains available for comparison with
earlier runs. After the changes the second planner won 55 of 80 games.
The winner changed in 15 of 40 pairs. The median final turn was 148.

## Full matches and victory checks

The [five-map suite](full-matches.md) recorded 12,946 AI turns. Its
busiest turn used 31 of 256 commands. Among 20 AI-only games, 18 ended on
score, one on conquest and one on domination. The five observer games
ended on score four times and domination once.

The sum of distinct artifact types stored per player at the end of each
game rose from 52 in the previous run to 74. The largest observed collection
at a checkpoint had five types. No full match ended in a cultural victory.
The [focused AI scenario](../../engine/crates/aonw_ai/tests/strategic_policy_families/victory.rs)
starts with five types in six cities. A spare soldier retrieves the sixth,
the AI holds its collection for five turns and the replay verifies the win.

[Sequential tests](../../engine/crates/aonw_engine/tests/turn_kernel/sequential_victory.rs)
also cover alternation, loss of eligibility and a single domination
notification. These rules use [engine behavior 7](../engine-persistence.md#behavior-7).
Earlier matches require their original engine. See the [archive trials](replay-compatibility.md).
