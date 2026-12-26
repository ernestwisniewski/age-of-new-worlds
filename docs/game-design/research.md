# Research

## From the catalog to three cards

1. The [research query](../multiplayer-protocol.md#research-options) returns
   catalog positions, prerequisites, availability, effects, boosts and costs.
2. [Rust](../../engine/crates/aonw_engine/src/research/recommendation.rs)
   scores every available technology using its applied boost, worker yields,
   unlocks, effects, completion estimate and catalog column.
3. [Flutter](../../clients/aonw_flutter/lib/features/research/read_model/research_recommendation_cards.dart)
   sorts by score descending. Ties use lower estimated turns, column, row
   and technology ID, in that order. An unknown estimate sorts as 999.
   Show up to three cards and keep the complete catalog available.

Use the [forecast](../../engine/crates/aonw_engine/src/research/forecast.rs)
from Rust. An available choice includes the science overflow it would
receive on selection. Active progress already includes it. With no
positive science income, the estimate is absent.

## Inspecting a technology

The [details panel](../../clients/aonw_flutter/lib/features/research/presentation/technology_details.dart)
opens from a recommendation, the tree or the catalog. Show effective cost,
progress, requirements, unlocks, effects and possible boosts. Only a
positive applied discount marks a boost as active.

In the tree, each card shows progress and the estimated turns when known.
Show a benefit for an available technology and the missing requirement for
a locked one. Select the upper part of the card to inspect the technology
and browse its unlocks. The separate **Research** button starts the project.

Opening an unlock and returning restores focus. Closing the panel,
changing views and sorting issue no commands. Only an explicit selection
of an available technology starts research.

## Tests

- [Scoring](../../engine/crates/aonw_engine/src/research/recommendation_tests.rs) checks the engine independently of card layout.
- [Card selection](../../clients/aonw_flutter/test/features/research/read_model/research_recommendation_cards_test.dart) covers ties, shuffled input and absent estimates.
- [Technology details](../../clients/aonw_flutter/test/features/research/presentation/technology_details_test.dart) covers nested navigation, text scaling and discounts.
