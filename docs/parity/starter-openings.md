# Starter expansion trials

On 22 December 2026 we compared the AI from `177c5c33` with `d0a9affa`.
Reversing the planning order changed fewer winners, but the original
second starting position became stronger. Both effects matter when
assessing this change. Across 320 matches the second planner won 197
games instead of 232. Wins from the first position fell from 142 to 79.
The current planner still needs work before a balance release.

## Paired matches

Run `make test-starter-openings` from the repository root. The
[duel harness](../../engine/crates/aonw_ai/tests/packaged_ai_start/starter_order.rs)
plays two batches of 40 world seeds. Each world runs four times with
the same deposits and artifacts. The test exchanges ownership of the
starting units and runs each arrangement in both planning orders.
The seats keep their countries and AI seeds. These are simultaneous
Normal90 games with fog enabled. The actors submit commands in sequence
and can observe the consequences of earlier commands.

Each row covers 80 pairs. The first position starts at (2, 1) and the
second at (4, 4), regardless of the owner or order. The earlier planner
was run with the new test harness. The map and starting units were unchanged.

| World seeds | Second planner wins | First position wins | Pairs with a different winner after reversal | Second planner expands first |
| --- | ---: | ---: | ---: | ---: |
| 1031–1070 | 113 → 99 | 71 → 39 | 39 → 23 | 131 → 109 |
| 1201–1240 | 119 → 98 | 71 → 40 | 43 → 24 | 140 → 121 |

The tests replayed 322,334 commands before the changes and 404,617
afterwards. A repeat of the first batch agreed on all 160 match rows.
The 320 results share 80 worlds. They do not estimate independent player
win rates.

## What happens before the second city

The [replay reader](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events.rs)
records accepted attack and fortification commands. It counts a founding
only when the engine emits a `cityFounded` event, using the owner in that
event. A single submission can settle both players' cities. The second
founding counts even if the player subsequently loses a city. The first
settler casualty is identified from the unit roster and production events.

In both versions the first attack came from the first position and the
first settler casualty occurred on that turn in every game. The median
turn moved from 19.5 to 20.5. The first side to found a second city won
279 games before the changes and 201 afterwards. First fortification
occurred in 302 games before and 311 afterwards. Its median turn among
those games moved from 43 to 57 in the first batch and from 44 to 52
in the second.

The [planner](../game-design/turn-flow-and-action-focus.md#defense-and-recovery)
now guards the first founding site and recalls a mobile reserve when
necessary. Founders can complete connected territory through a narrow
opening. When choosing a fallback destination they avoid the vicinity
of visible military units. These changes do not prevent a settler from
encountering an unseen patrol.

In a separate experiment the capital prioritized a scout after its first
worker when it had sufficient defenders. On seeds 1001–1010 there were
no settler casualties by turn 30, but the first position lost all 40 games.
The production policy was left unchanged.

## Position checks

A separate local experiment changed the initial unit coordinates in the
test scenario before world generation. For each layout we repeated the
seat swap and order reversal on seeds 1001–1010. The columns give the
warrior and settler coordinates for each starting location. Each row
covers 40 matches. Changes to settler coordinates can also change the
generated deposits. The paired comparisons inside one layout preserve
the same deposits and artifacts.

| First warrior, settler | Second warrior, settler | First position wins | Second planner wins | Changed pairs |
| --- | --- | ---: | ---: | ---: |
| (2, 2), (2, 1) | (5, 3), (4, 4) | 14 | 24 | 10 |
| (2, 1), (2, 2) | (5, 3), (4, 4) | 26 | 24 | 10 |
| (2, 2), (1, 2) | (5, 3), (4, 4) | 33 | 17 | 7 |
| (2, 2), (1, 2) | (4, 4), (5, 3) | 31 | 27 | 7 |
| (2, 2), (2, 1) | (4, 4), (5, 3) | 3 | 21 | 1 |

Exchanging only the first warrior and settler positions on seeds 1201–1240
gave 111 first-position wins, 93 second-planner wins and 39 changed pairs
in 160 matches. The geographic advantage reversed. The packaged scenario
keeps its original coordinates.

## Other regression checks

The five suites completed 585 matches at `d0a9affa` and replayed 877,455
commands. The totals exclude the earlier planner and exploratory runs.
The suites reuse openings.

| Command | Matches | Verified commands |
| --- | ---: | ---: |
| `make test-starter-openings` | 320 | 404,617 |
| `make test-start-rotation` | 80 | 146,232 |
| `make test-start-validation` | 80 | 142,268 |
| `make test-starter-order` | 80 | 103,566 |
| `make test-full-matches` | 25 | 80,772 |

The [earlier paired suites](victory-and-starts.md) use the same maps
and seed ranges as the previous report. On the fixed-country validation
seeds the first position won 11 of 40 matches on Starter and 19 of 40
on Dravonia. The second planner won 27 and 23 respectively. Changing
the planning order changed the winner in nine Starter pairs and seven
Dravonia pairs.

Across the five packaged maps, the 20 AI-only matches finished on score
19 times and domination once. The five observer games finished on score
four times and domination once. No game ended in a cultural victory.
The most active turn used 18 of 256 commands.

## Next comparison

A useful next comparison would hold the generated world fixed, vary the
initial sight lines and record which safe sites each settler can reach
on the turn it leaves the capital. The current trials cannot separate
information gained through exploration from the effect of nearby deposits.
