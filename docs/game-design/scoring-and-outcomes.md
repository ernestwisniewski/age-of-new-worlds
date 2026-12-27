# Objectives and victory

## Who wins?

[Rust resolves the match](../../engine/crates/aonw_engine/src/outcome/mod.rs)
in this order, skipping disabled conditions. Resigned and kicked participants
are excluded. With at most one remaining participant, this resolver returns
an ongoing match.

1. **Conquest** — Only one active player still has a city or unit.
2. **Domination** — A player holds the required share of passable land for
   the configured number of turns. Dropping below the threshold resets the streak.
3. **Culture** — A player holds the required collection of artifacts for
   the configured duration.
4. **Score** — At the turn limit, the highest [score](../../engine/crates/aonw_engine/src/outcome/scoring.rs)
   wins. A tie for first is a draw. Unlimited games have no score deadline.

The [result overlay](../../clients/aonw_flutter/lib/features/objectives/presentation/match_outcome_overlay.dart)
uses the winner and current player to show victory, defeat or draw.
Keep a rival's artifact collection private. The result blocks gameplay
and returns to the menu on dismissal. Replay keeps the final map inspectable.

## Consecutive turns

In a sequential match, starting a player's turn advances only that player's
domination and cultural streaks. Other players keep their progress while
they still meet the threshold. Losing enough land or a stored artifact
breaks the streak at the next check, even during another player's turn.
In simultaneous mode all eligible players advance once per settled round.
The [handoff tests](../../engine/crates/aonw_engine/tests/turn_kernel/sequential_victory.rs)
cover both conditions and a loss of control.

## Map objectives

[Control](../../engine/crates/aonw_engine/src/outcome/map_objective.rs) counts
distinct players with a unit on the site or a city controlling it.

| Visible state | What the player sees |
| --- | --- |
| No controller | Neutral |
| Several players | Contested |
| One controller | Holding, with the controller's matching hold count, initially zero |
| Required hold reached | Completed |

A hidden site has unknown status, no controller and zero disclosed turns.
A remembered marker may show its type. Never infer ownership from a public
territory total.

The objectives panel shows a newly occupied site at zero turns. When
several sites are held, highlight the one with the fewest turns left.
A rival takes priority in a tie. The site type and tile identify which
position to defend or contest. The engine still resolves the rewards.

## Opening milestones

Local play and multiplayer use the same recipient view. Suggest training a
worker only after founding a city, while no worker is present or in training.
Suggest the first improvement when the worker is in the field. Count distinct
improved tiles under the player's control. After three, spending the worker's
last charge no longer prompts another training order.

Exploration and expansion show one target at a time. Each exploration target
is capped at the number of tiles on the map. On the 7 × 7 Starter map, the
regional goal ends at 49 discovered tiles. Games with fog disabled omit it.

## What the HUD highlights

[Suggestions](../../clients/aonw_flutter/lib/features/objectives/read_model/active_objectives.dart)
show up to three tasks. An urgent goal takes the first slot, followed by
development tasks such as choosing research or founding a city. The [victory summary](../../clients/aonw_flutter/lib/features/map/application/victory_summary.dart)
selects the compact goal for the resource strip and panels. The last five
score turns take priority. Otherwise, cultural progress can lead until a
territorial rival reaches the target. Then a complete collection needs a
strictly shorter remaining hold to take priority.

Rust reports the exact missing hex count and progress toward the configured
threshold. Holding 54 of 100 hexes against a 60% goal means six more hexes
and 90% progress. With no passable tiles, omit territorial guidance.

Flutter evaluates the strongest rival separately. A short hold of one or
two turns triggers an approach warning at 90% progress. A three-turn hold
triggers it at 95%. Once the threshold is met, one remaining turn or less is imminent.
Check [priority and warning boundaries](../../clients/aonw_flutter/test/features/map/infrastructure/victory_guidance_mapper_cases.dart)
when changing guidance.
