# Protecting a founder before the round closes

On Starter world 1503 the first position lost a settler after the
engine accepted its founding order. The [new route](../game-design/turn-flow-and-action-focus.md#founding-another-city)
changes an earlier decision while there is still room to move. The
capital keeps its defender. The AI uses the same public queries,
movement budget and fog of war as before.

## Replaying world 1503

Run `make test-expansion-safety` and select the four rows for seed 1503.
The first position starts at (2, 1). In the authored assignment it
belongs to player 1. Swapping the owners produces the same founding
turns on this world.

With the previous policy, when planning first, the settler moved from
(4, 1) to (5, 1) on turn 20. Immediately after moving, the only visible
enemy was a warrior at (2, 3) with six movement units. It did not
threaten the site. The same warrior was visible after submission.
The replay shows a different warrior leaving the enemy capital at
(4, 4), moving to (5, 2) and killing the founder before settlement.
The attacker was outside the founder's view. Choosing the other
reachable site at (6, 2) still left the founder next to (5, 2).

The only friendly warrior was defending (2, 1). A warrior cannot
share the settler's hex or intercept an attack from a neighboring
tile. An escort would have needed to block an approach or reveal the
attacker before the settler moved.

The new route diverges on turn 17. The settler at (2, 2) sees no
candidate site and a rival settler at (2, 3) with movement left.
It moves to friendly ground at (3, 1) instead of returning to (3, 2).
It reaches (5, 1) and completes the city on turn 18. With the planning
order reversed the rival has spent its movement. The founder takes
the open route via (4, 1) under pressure on turn 18 and completes
the city on turn 19, one turn later than before.

| First position plans | Previous second city | New second city | Previous finish | New finish |
| --- | --- | --- | --- | --- |
| First | Never founded | Turn 18 | Turn 114, second position wins | Turn 85, first position wins |
| Last | Turn 18 | Turn 19 | Turn 55, first position wins | Turn 73, first position wins |

## Measuring exposure

The [survey](../../engine/crates/aonw_ai/tests/packaged_ai_start/expansion.rs)
records a founder's first pending site after submission through turn
30. It includes the visible enemy units, their remaining movement
and the current attack overlay. The last planner settles immediately
and has no pending window. An empty observation does not establish
that the site was safe.

The [verified replay](../../engine/crates/aonw_ai/tests/packaged_ai_start/duel_events.rs)
provides the attacker ID for a death matching the first expansion
order by owner, unit and turn. The planner never reads that result.
In the previous policy's 480 traced games, all 26 early interruptions
came from attackers absent from the pending view. None of those sites
was in a visible attack overlay at submission.

## Comparing routes

The comparison uses simultaneous turns, Normal90 and ordinary fog.
Each world runs with both ownership assignments and both planning
orders. The first 800 games repeat the [earlier openings](expansion-safety.md).
The additional 160 use seeds 1601 through 1640. Compare `9b15381d`
and `6ab1a580` using the first four commands below. The first three
cover the 800 games. The fourth covers the new worlds.

Each planning order accounts for half of each sample. Reversals
therefore use 400 and 80 pairs respectively. A loss before expansion
also counts when the owner never completes a second city. All loss
counts below are games, so a game with multiple casualties counts once.

| Measure | Previous 800 | New 800 | Previous 160 | New 160 |
| --- | ---: | ---: | ---: | ---: |
| Settler death by turn 30 | 146 | 103 | 20 | 22 |
| Early loss before or on the turn of that owner's second city | 132 | 36 | 16 | 6 |
| First expansion order interrupted by turn 30 | 44 | 0 | 8 | 0 |
| First position expands by turn 30 when planning first | 310 | 368 | 68 | 74 |
| First position expands by turn 30 when planning last | 360 | 398 | 76 | 80 |
| Second position expands by turn 30 | 798 | 798 | 160 | 160 |
| First position wins | 377 | 416 | 81 | 77 |
| Last planner wins | 379 | 323 | 73 | 71 |
| Pairs with a different winner or draw | 195 | 210 | 51 | 31 |
| Median finishing turn | 113 | 125 | 113 | 114.5 |

Across all 960 games, the first position completed a second city
by turn 30 in 920 games, up from 814. The gap between planning
first and last narrowed from 58 to 36 games. Capital production
milestones matched in every comparison. The only interruption
after the change was on turn 47 of world 1528.

The earlier expansion comes with a cost. On 36 previously successful
openings the first position lost a settler on turn 16 and missed the
turn 30 target. Deaths on turns 29 and 30 rose from 18 to 83. All
83 came after the owner's second city. On the additional 40 worlds
the total number of games with an early casualty rose by two.

Planning order still matters. The first planner won 565 of 960 games,
up from 508, with one new draw. Reversals fell from 246 to 241 of
480 pairs, with opposite trends in the two samples. The median finish
moved from turn 113 to 124. Domination wins fell from 721 to 681.
These are paired deterministic openings on one map. They do not
establish an overall win rate against people or on larger maps.

## Alternatives on the original 800 games

Regrouping alone removed all 44 early interruptions, but games with an
early settler loss barely changed from 146 to 144. Reversals rose to
232. Changing only costly retreats reduced losses to 40 games but
gave the first planner 539 wins. Combining the decisions retained
more second cities than the original policy and kept first-planner
wins below the retreat-only variant. Neither rule depends on a map,
turn number, seed or player identity.

## Verification

The nine suites completed 1,365 games and verified 1,763,959 commands
on 22 December 2026. Totals exclude previous policies, repeated runs
and diagnostic replays. Some suites share worlds. A repeat of all
160 additional games produced identical per-game records.

| Command from the repository root | Games | Verified commands |
| --- | ---: | ---: |
| `make test-expansion-safety` | 320 | 394,815 |
| `make test-capital-openings` | 160 | 189,868 |
| `make test-starter-openings` | 320 | 375,499 |
| `make test-founder-protection` | 160 | 185,667 |
| `make test-settler-visibility` | 140 | 156,091 |
| `make test-full-matches` | 25 | 81,844 |
| `make test-start-rotation` | 80 | 140,328 |
| `make test-start-validation` | 80 | 149,419 |
| `make test-starter-order` | 80 | 90,428 |

The five-map suite covered 12,763 AI turns. Its busiest turn used
18 of the 256 available commands. Sixteen AI-only games ended on
score and four on domination. The five observer games ended four
times on score and once on domination. On Dravonia the first position
won 26 of 40 rotation games and 31 of 40 validation games. Neither
Dravonia set recorded a settler death by turn 30.

## Next comparison

Start with two distinct losses on Starter. Replay each in both orders
while keeping the capital defended.

- On world 1527 the first position previously founded its second city
  on turn 16. After regrouping it returns from (3, 1) to (3, 2) and
  dies to the original enemy warrior on that turn. Check the return
  step against the last visible patrol position.
- On world 1509 the new city at (5, 1) finishes a settler on turn 28.
  A warrior kills it at (6, 2) on turn 29. Record the recruit's first
  sight and available exits before changing production or guard duty.

Track casualties before and after the second city separately. Compare
wins by planning order, paired reversals and match length on unchanged
worlds and a fresh sample before adopting a further change.
