# Settler safety on the way to a second city

The [planner](../game-design/turn-flow-and-action-focus.md#founding-another-city)
still prefers a site with six known, unclaimed neighbors. When none
can be approached, it now considers a visible site with five such
neighbors if the settler can arrive this turn. Both the site and the
destination must pass the usual patrol and attack checks.

In 800 matched Starter games, the first position founded a second city
by turn 30 in 670 games, up from 574. The number of games with an early
settler loss fell from 258 to 146. Reversing the planning order still
changed the outcome in nearly half the pairs.

## Comparing the same openings

The comparison uses simultaneous turns, Normal90 and ordinary fog.
On each of 200 seeded worlds both players try each starting position.
Every assignment runs twice with the planning order reversed. The
first position starts at (2, 1) and the second at (4, 4). Ownership
changes leave resources, artifacts and units in place.

The baseline uses the movement policy on `main` at `ea0aa6b4`.
The new policy is in `49696091`. To repeat the comparison, run the
first three commands in the verification table with the tests from
`53a97cc7` and each version of [settlement.rs](../../engine/crates/aonw_ai/src/policy_actions/settlement.rs).
Worker and settler production milestones matched across the two runs.

| Measure | Before | After |
| --- | ---: | ---: |
| Games with a settler killed by turn 30 | 258 | 146 |
| First position expands by turn 30 when planning first, out of 400 | 214 | 310 |
| First position expands by turn 30 when planning second, out of 400 | 360 | 360 |
| Second position expands by turn 30, out of 800 | 780 | 798 |
| First position wins, out of 800 | 338 | 377 |
| Second planner wins, out of 800 | 423 | 379 |
| Pairs with a different winner or draw, out of 400 | 183 | 195 |
| Median finishing turn | 142 | 113 |

Of the 258 games with an early casualty, 112 no longer had one and
146 still did. No other game acquired an early casualty. The advantage
in total wins shifted from the second planner to the first. Two baseline
games ended in a draw. All new games had a winner. Domination wins
rose from 523 to 594, so the change also affects the pace of the game.

## Testing on new worlds

Run `make test-expansion-safety` for two batches of 160 games. The
second batch was set aside until after the rule was chosen. The other
480 games in the table above use the [capital](capital-openings.md) and
[earlier expansion](starter-openings.md) worlds.

| Seeds | Games with a loss by turn 30 | First position expands by turn 30 | First position wins | Pairs with changed results |
| --- | ---: | ---: | ---: | ---: |
| 1501–1540 | 55 → 27 | 114 → 136 | 71 → 78 | 37 → 46 |
| 1541–1580 | 47 → 27 | 120 → 138 | 71 → 75 | 35 → 35 |

The [stop survey](../../engine/crates/aonw_ai/tests/packaged_ai_start/expansion.rs)
checks each ready additional settler, including replacements, at the
start of planning through turn 30 or the second founding. It records
the current location, a founding preview, the nearest visible patrol,
the attack overlay and reachable, visible, unoccupied candidate sites.
A patrol within two hexes or a reported attack blocks a candidate.

Across the 640 player histories in these two batches, 56 had at least
one stop in attack range before the change and 24 afterwards. The
number with at least one blocked candidate fell from 46 to 12.
No sampled stop allowed immediate founding. Settlers can still move
and issue a founding order within the same turn.

## When an order fails

[Replay receipts](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events.rs)
track the first accepted founding order after the capital separately
from city completion. A kill counts as an interrupted order only when
owner, founder ID and turn match. The [roster](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events/roster.rs)
tracks ownership across production, capture and save boundaries.

In 354 of the 400 games where the first position planned first, it
issued a second founding order by turn 30. In 310 it completed a second
city by then. In the remaining 44 the ordered settler died on turn 20
before the round closed. The same side also lost a settler on turn 20
in each corresponding baseline game. The new route has moved these
settlers onto a candidate site without removing the danger. One later
interruption occurred on turn 77, outside the early comparison.

## Verification

The eight suites below completed 1,205 games on 22 December 2026.
Replay checks covered 1,473,315 commands. Counts exclude the baseline,
repeated runs and rejected variants. Some suites share worlds.

| Command from the repository root | Games | Verified commands |
| --- | ---: | ---: |
| `make test-expansion-safety` | 320 | 347,214 |
| `make test-capital-openings` | 160 | 187,937 |
| `make test-starter-openings` | 320 | 344,396 |
| `make test-settler-visibility` | 140 | 154,935 |
| `make test-start-rotation` | 80 | 131,224 |
| `make test-start-validation` | 80 | 141,507 |
| `make test-starter-order` | 80 | 85,158 |
| `make test-full-matches` | 25 | 80,944 |

The five-map suite covered 12,609 AI turns. Its busiest turn used 18
of 256 commands. Of the 20 AI-only games, 16 ended on score and four
on domination. The five observer games ended four times on score and
once on domination. On Dravonia the first position won 26 of 40
rotation games and 31 of 40 validation games. Neither sample had a
settler loss by turn 30. The Starter results do not establish balance
on other maps.

## Follow-up

The [founder protection trials](founder-protection.md) repeat the
comparison below and test both routes on 40 more worlds.

Start with Starter seed 1503 in both orders. Record what the settler
can see immediately after moving and which enemy can still act before
settlement. Compare a different destination or an available escort
while keeping the capital defended. Check for delayed expansion,
reversals under the opposite order and changes in match length.
