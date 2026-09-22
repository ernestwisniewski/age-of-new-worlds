# City presentation field map

Reference revision: `flame_4x` `c6473641e57eb4337218234669c361db01c45d6e`.
Sources are `city_selection_view_model_factory.dart`,
`city_cohesion_selection_item.dart`, `city_objective_selection_items_factory.dart`
and `city_yield_breakdown_view_model.dart` with its rows/text parts.

| Field or action | Recipient-safe source | Current state / remaining work |
| --- | --- | --- |
| Name, owner identity/color, location, disclosed HP | City and participant projection | Disclosed participant name and color shown; unavailable identity uses a localized fallback |
| Own population, food storage, specialization, completed buildings/wonders, queue | Own city details and production queries | Summary and completed-item inspection connected; completion is supplied by Rust |
| City illustration and player accent | Existing city art catalog, own population and disclosed technology visuals | Map, selection and empire thumbnails share the engine-supplied own research profile and disclosed owner accent |
| Territory count and effective capacity | Own territory plus Rust `city::territory_capacity` | Panel displays effective Rust capacity, including persistent technology effects |
| Founding center, required count, available and recommended fields | `CityFoundingOptions` | Commands and animated map selection connected |
| Manual/automatic/idle worked fields, allowed selection limit | `CityWorkedHexOptions` | Commands and map overlay connected |
| Expansion candidate order, score, distance, tile yields and preferred choice | `CityExpansionOptions` | Commands and map overlay connected |
| Tile contributions: center, population, worker, passive improvement, artifact | `CityYieldQuery` | Coordinate evidence is transported separately; the economy panel presents authoritative aggregate source rows |
| Building, river, specialization, technology and wonder contributions | Shared Rust city settlement calculation | API 33 transport and source breakdown connected |
| Gross food, population upkeep, net food and actual food deposit | Rust city settlement calculation | Separate gross, surplus, upkeep, building/stability effects and storage deposit shown |
| Growth threshold and ETA/stagnation | Paced Rust growth cost, current storage and actual deposit | Paced threshold, conditional ETA and halted/stagnant states shown |
| Gold and production modifiers, stability and rounding adjustments | Rust settlement, in its actual operation order | Signed source rows and Rust gross/net totals shown without client recalculation |
| City science: base, diminished building yield, specialization, technology, cap, artifacts, wonders, active project | Shared Rust research settlement and production forecast | Every source, signed cap adjustment and authoritative total shown |
| Core city, distance, connected territory and cohesion charge | Shared Rust stability settlement | Core identity, authoritative distance, connection and charge shown |
| Stored artifact title, illustration and effects | Recipient-filtered stored locations and city economy query | Dedicated city inspection, eight shared vector glyphs and exact aggregate city yield/science contributions; per-type rules are never inferred from descriptive text |
| Objectives on owned city territory, hold/contested/completed state and public rewards | Own territory, authored objectives and recipient objective progress | Shared objective cards in city inspection and global HUD; current status supplied by Rust API 35 |
| Production catalog, target inspection, sorting, rush and specialization actions | Production queries/commands | Connected; see `production-field-map.md` |
| Field selection, expansion and founding confirmation/cancellation | Revision-bound city commands and workflow | Connected; preserve panel/inner-overlay input ownership |

## Required authoritative breakdown

`CityYieldQuery` describes tile contributions, not final city settlement. Keep that
meaning intact. The separate own-city inspection returns source rows, adjustments,
final totals, growth and cohesion under the existing full recipient/state stamp.
It shares the arithmetic used by `economy/turn/city_output.rs`, research and
stability settlement, rather than reconstructing these values in a widget.

Gold applies technology and wonder additions before stability. Production applies
stability before the wonder bonus. Population food is subtracted and clamped before
sequential building deposit multipliers and the stability food bonus; a growth halt
sets deposited food to zero. Preserve each integer rounding boundary. Science
buildings use descending amounts and per-building rounded diminishing multipliers;
the base/technology/specialization/building subtotal is capped before artifact and
wonder contributions. Active project science is a separate production output.

The core city is selected by Rust's existing founding-owner rule and fallback,
not the first visible city or a client-side coordinate calculation. Opponent city
inspection must not expose private food, production, science or cohesion, even
when its center is visible. Changing actor, revision, digest, map or ruleset must
invalidate previously loaded details and reject late responses.

This audit identifies remaining work; it does not mark the city panel complete.
Validation must include reconciliation with actual turn settlement, research caps,
river/technology capacity, disconnected or captured cities, foreign recipients,
local/server equality and save/replay, followed by the three screen sizes and six
locales at 200% text.

Core semantics and validation: `city-economy-inspection.md`.

## Illustrated selection summary

The summary consumes `CityView`, its recipient-filtered `OwnedCityDetailsView`,
the matching disclosed participant and the current city economy inspection.
Effective capacity and growth threshold are omitted while inspection is absent;
the client does not substitute base capacity or recalculate growth rules. Foreign
cities show only their disclosed identity and health, with no private counters.

The map, summary and empire select city art through `MapSpriteCatalog.city`.
The owned research projection supplies `cityArchitecture` in Client API 37. Rust
weights completed technologies by one plus their authored catalog column and
chooses growth/civic, trade/knowledge/maritime, military/fortified or
industry/modern. Ties retain that order. The catalog position is shared with
research recommendation ranking, without duplicating technology tables in Dart.
Active research and partial progress do not contribute.

Foreign cities retain the neutral growth/civic illustration: their private research
is never inspected or inferred, including when their city is currently visible.
Population still selects the purely visual growth row of the existing atlas. Keyed thumbnail scopes release the previous atlas when the visual level
changes and the final atlas when selection closes. Tests verify both releases.
Three reviewed goldens and all six locales at 200% cover the summary.
A research-only profile change updates existing city components, with no scene
rebuild or added idle loop. Projection tests cover independent recipients and
patches; client regressions cover strict parsing, frame replacement, unchanged
population and foreign-city fallback. The city mapper also rejects private
details attached to a foreign city before any presentation model is created. City objective inspection
is documented in `objective-control.md`.

## Completed structures

The city opens a lazy list of buildings and wonders whose production availability
is marked `completedInCity` by Rust. Inspecting a row uses the existing stamped
production details query and shared details dialog. It works without opening the
production catalog, preserves the city selection and submits no gameplay command.
Local, online and replay sessions use the same workflow and capability port.

Closing details returns to the structure list; closing that list restores the city
summary. The economy and structure panels share scrolling and input ownership.
Late responses after close, selection or recipient changes cannot reopen details.
Tests cover the normal and read-only map flow, keyboard/gamepad cancellation,
unbuilt-item rejection, three reviewed goldens and six locales at 200% text.


## Stored artifacts

The own-city inspection joins only projected `StoredArtifactLocationView` values
with the inspected city ID. A stale inspection, foreign city, carried artifact or
another city's storage does not expose a stored-artifact view. Its yield source
rows and science contribution come directly from the current Rust city-economy
query. They describe the combined city contribution; the client does not infer
individual bonuses, empire-wide stability or combat effects from artifact kinds.

Eight cached vector outlines reproduce the reference artifact glyphs and serve
the city panel, selection rows, map markers and radial palette. The map retains
component identity, culling and shared paint objects; no new update loop or atlas
is needed. Normal/replay MapScreen tests cover Escape/B and preservation of city
selection. Six locales at 200%, three city goldens and the eight-symbol sheet are
reviewed. Synthetic yield values in the presentation fixture deliberately differ
from stock artifact bonuses to catch accidental client-side reconstruction.

Trade targets display only disclosed participant names. If an existing recipient
disappears from the available contacts, sending is disabled until a new target is
chosen explicitly. The entered amount remains intact. Engine commands retain
exact artifact and participant IDs.

## Architecture profile verification and budget

Client API 37 adds one required enum to the recipient research projection, once
per snapshot rather than per city. Canonical state, save/replay fingerprints and
behavior version 4 are unchanged. Validation passes 9 Rust research/projection
cases, 45 contract/local/server cases, all-target Clippy, 122 SDK tests and the
full 1735-test Flutter suite. The architecture budgets remain unchanged.

Two reports agree on all 273 structural workloads. The prior 270 retain every
numeric ceiling and minimum sample count; 82 JSON signatures reflect API 37.
The default profile adds 33 bytes to a serialized research object. Three new
full-snapshot JSON cases cover 1 / 64 / 512 units and verify the response tag,
unit census and profile outside the measured interval. Their payloads are
4,781 / 38,018 / 275,016 bytes, with 11,401 / 102,504 / 801,796 allocated bytes.
The existing object-only snapshot benchmark remains separate. These exact new
ceilings describe this corpus, not all possible research/city compositions.
