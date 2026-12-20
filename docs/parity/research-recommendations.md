# Research scores and recommendation cards

Rust computes the strategic score of every available technology. Flutter
chooses the three cards in the research panel. Opening the panel, changing
views and sorting cards leave the match and its revision unchanged. Only an explicit
research action issues a selection command.

## Query and transport

The [research query](../../engine/crates/aonw_engine/src/research/recommendation.rs)
returns one score for each option whose current availability is `Available`.
It preserves catalog order. Each score includes a technology ID, the authored
catalog column and row, a nullable turn estimate and the positive contributions.
The catalog coordinates come from the [content definitions](../../engine/crates/aonw_content/src/technology/position.rs).
For a complete catalog the [Flutter tree](../../clients/aonw_flutter/lib/features/research/presentation/research_tree_layout.dart)
uses the archived rows and columns for all 54 cards. The query supplies the
edges and availability. A partial catalog uses dependency depth to avoid
empty columns. Duplicate IDs, missing parents and cycles fall back to the list.

Local and server queries use the [same encoder](../../engine/crates/aonw_contract_mapping/src/player_query/research.rs).
The SDK bounds both lists by the number of technology IDs, currently 54. It
rejects duplicate score IDs, invalid catalog coordinates and malformed estimates
or reasons. The [Flutter mapper](../../clients/aonw_flutter/lib/features/research/infrastructure/research_recommendation_mapper.dart)
checks that scores cover exactly the available choices and their estimates agree
with the catalog. Input order carries no priority.

Both runtimes and the SDK must deploy together. Older responses omitted
`catalogColumn` and `catalogRow` and could drop all but three scores. These
fields belong to the transient `researchOptions` response. Saved state, replay
commands, recipient snapshots and stored command outcomes retain their formats.

## Scoring and forecasts

| Contribution | Score |
| --- | --- |
| Currently fulfilled boost | 80 |
| Agriculture, mining, hunting, animal husbandry, fishing, woodworking or stoneworking | 48 |
| Each unlock in the authoritative definition | 16 |
| Each effect in the authoritative definition | 20 |
| Estimated completion in T turns | max(0, 24 − 3T) |
| Authored catalog column C | −2C |

The [forecast](../../engine/crates/aonw_engine/src/research/forecast.rs)
uses current science income and the remaining effective cost. An available
choice includes the capped science overflow that selection would transfer.
Active research already includes that transfer in its progress. Completion
requires at least one positive tick. With no positive science income the
estimate is absent. Flutter displays the estimate supplied with the option.

## Panel behavior and regression checks

The [card selector](../../clients/aonw_flutter/lib/features/research/read_model/research_recommendation_cards.dart)
sorts a copy by descending score, then by ascending turn estimate, catalog
column and row. An unknown estimate compares as 999. Technology identity
breaks any remaining tie. The panel takes up to three entries and retains
the full catalog and dependency tree. Cards adapt from three columns to a
scrollable single column as width and text scale change. A card shows the
estimated turns, progress, reasons and unlocks. Its title opens technology
details and each unlock opens a separate inspection. The catalog remains
available alongside the recommendations.

The [full tree](../../clients/aonw_flutter/test/features/research/presentation/goldens/tree_1440.png)
scrolls in both directions. The horizontal scrollbar stays in reach when the
player scrolls down. Inspecting a locked technology highlights its prerequisite
path. The animation plays once and respects reduced motion. The toolbar can
center the active or last inspected technology. Closing a detail view returns
to the previous view without starting research.

The [reference fixture](../../engine/crates/aonw_engine/tests/fixtures/research_recommendations_reference.json)
captures 60 scenarios from the archived Dart view model at revision
`c6473641e57eb4337218234669c361db01c45d6e`. Six candidate groups cover five
science rates with and without a mining boost. The [capture template](../../tool/reference/capture_research_recommendations_test.dart.template)
records the inputs and expected choices. Rust tests use the recorded costs,
unlock counts and effects to isolate scoring from catalog changes. They also
check all 54 catalog positions, recipient isolation and unchanged state.

[Flutter ranking tests](../../clients/aonw_flutter/test/features/research/read_model/research_recommendation_cards_test.dart)
cover shuffled input, ties, unknown estimates and missing choices. The [panel
tests](../../clients/aonw_flutter/test/features/research/presentation/research_recommendation_cases.dart)
supply four scores with the weakest first. They check the three visible cards,
selection, navigation and the existing phone, tablet and desktop goldens.

## Inspecting a technology

The [detail panel](../../clients/aonw_flutter/lib/features/research/presentation/technology_details.dart)
opens from the tree, catalog or a recommendation. It shows the era, illustration,
description, progress, effective cost, estimated turns when known, requirements,
unlocks, passive effects and possible boosts. The panel is at most 560 logical pixels wide on
desktop and leaves an eight-pixel margin on compact screens. Large text scrolls.
Opening an unlock and returning restores focus to the same entry. Closing the
panel, switching views and inspecting another choice send no research commands.
The explicit selection button requires an available technology and enabled input.

The [research query](../multiplayer-protocol.md#research-options) supplies the
era, typed effects and boost conditions for each option. Rust determines the
effective cost and applied discount. Flutter formats the numbers and translates
the conditions. A possible discount does not mean the player has earned it.
Only a positive applied discount adds the active boost message.

The [native session test](../../clients/aonw_flutter/test/features/research/infrastructure/native_research_smoke_test.dart)
checks three examples. Agriculture unlocks Farm, River Farm and Orchard and
offers 25% off for controlling wheat or rice. Storage requires two farms for
its boost. Military Organization grants one extra hit point to armies.

The [catalog comparison](../../clients/aonw_flutter/test/reference/m2_technology_capture.dart)
reads the Starter session and renders the labels in all six languages. The
[archive harness](../../tool/reference/capture_m2_technology_test.dart.template)
compares those labels and the row and column of every technology with the
archived catalog. It uses the same active boost flag on both sides. It counts
differences in localized titles separately because the current glossary
includes translation corrections. The comparison leaves eligibility to
the engine and checks pixel placement separately for Agriculture.

The [interaction tests](../../clients/aonw_flutter/test/features/research/presentation/technology_details_test.dart)
exercise nested details, back navigation, 200% text, all eight effect types,
both boost conditions and a separate 12.5% discount. The
[paired Agriculture images](m2-visuals.md#technology-details) use two shared
improvements and empty effect and boost rows to isolate the panel geometry.
The explicit selection button remains outside the matching regions.
