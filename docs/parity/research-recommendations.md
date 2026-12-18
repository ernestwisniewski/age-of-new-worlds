# Research scores and recommendation cards

Rust computes the strategic score of every available technology. Flutter
chooses the three cards in the research panel. Opening the panel, changing
views and sorting cards leave the match and its revision unchanged. Only the
Select button issues a research selection command.

## Query and transport

The [research query](../../engine/crates/aonw_engine/src/research/recommendation.rs)
returns one score for each option whose current availability is `Available`.
It preserves catalog order. Each score includes a technology ID, the authored
catalog column and row, a nullable turn estimate and the positive contributions.
The catalog coordinates come from the [content definitions](../../engine/crates/aonw_content/src/technology/position.rs).
The Flutter dependency graph can use a different layout.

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
scrollable single column as width and text scale change.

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
