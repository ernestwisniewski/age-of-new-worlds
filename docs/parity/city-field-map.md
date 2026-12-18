# City presentation field map

Reference revision: `flame_4x` `c6473641e57eb4337218234669c361db01c45d6e`.
Sources are `city_selection_view_model_factory.dart`,
`city_cohesion_selection_item.dart`, `city_objective_selection_items_factory.dart`
and `city_yield_breakdown_view_model.dart` with its rows/text parts.

| Field or action | Recipient-safe source | Current state / remaining work |
| --- | --- | --- |
| Name, owner identity/color, location, disclosed HP | City and participant projection | Disclosed participant name and color shown; unavailable identity uses a localized fallback |
| Own population, food storage, specialization, completed buildings/wonders, queue | Own city details and production queries | Summary and completed-item inspection connected; completion is supplied by Rust |
| City illustration and player accent | Own population, completed technologies and disclosed participant color | Flutter selects the [city artwork](#city-artwork) for the map, selection summary and empire thumbnails |
| Improvements and roads | Visible or owned improvements, visible or self-built roads, the recipient's research era | Rust filters [infrastructure](#improvements-and-roads) for each recipient. Flutter chooses the improvement frame |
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

See [city economy inspection](city-economy-inspection.md) for calculation and validation rules.

## Illustrated selection summary

The summary combines `CityView`, its recipient-filtered `OwnedCityDetailsView`,
the disclosed participant and the current city economy inspection. Flutter
omits effective capacity and the growth threshold until inspection returns.
A foreign city can remain known after its center leaves vision. The summary
uses only its disclosed identity and health. Its private counters stay hidden. The
[city mapper](../../clients/aonw_flutter/lib/features/map/infrastructure/city_projection_mapper.dart)
rejects private details attached to a foreign city. See [objective control](objective-control.md)
for city objectives.

## City health

The [recipient mapper](../../clients/aonw_flutter/lib/features/map/infrastructure/city_projection_mapper.dart) combines the disclosed current health with the public base health for the exact session ruleset. The [SDK table](../../packages/aonw_engine_client/lib/src/protocol_city_health.dart) follows the pace preset precedent. A [Rust test](../../engine/crates/aonw_content/tests/city_health.rs) verifies every entry against the authored ruleset hash and combat balance. Update both values together when the ruleset changes. The health bar itself requires no additional wire fields.

The standard base is 16. The [Flutter marker](../../clients/aonw_flutter/lib/game/map/city_map_layer.dart) treats missing current health as full and clamps the displayed ratio to the range from zero to one. An unknown ruleset leaves the bar absent and the nameplate in its original position. Private artifact bonuses can affect the actual maximum. The renderer never needs those bonuses to draw a rival's bar.

## Capital markers

The engine records the [founding history](../engine-persistence.md#city-founding-history) of surviving cities. Client API 52 and native server host API 16 introduced an optional `origin` record. The recipient sees the founding player when known and a zero-based order among disclosed cities. A patch can change these positions when the known set changes. The rank reveals no gaps for undisclosed cities.

The [Flutter mapper](../../clients/aonw_flutter/lib/features/map/infrastructure/city_projection_mapper.dart) groups known cities by founding player and uses current ownership only when that player is missing. The first surviving city in each group receives the star. Capture keeps the founder. Destruction promotes the next known city. Older worlds without the order have no capital markers. The [native smoke test](../../clients/aonw_flutter/test/features/cities/infrastructure/native_city_smoke_test.dart) covers handoff, saves and replay. The [renderer comparison](m2-visuals.md#city-markers) includes the raised bar, selected outline, population and long names.

## City artwork

Since client API 51 and native server host API 15, the [research projection](../../engine/crates/aonw_projection/src/research.rs)
has reported the recipient's `completedTechnologies` in canonical technology ID order.
Each record carries a `technologyId` and the zero-based `catalogColumn` from
the authored catalog. A research patch replaces the completed list. Active
research and partial progress never contribute to it.

Flutter's [appearance rules](../../clients/aonw_flutter/lib/features/map/read_model/research_map_appearance.dart)
follow the archived `city_marker_layer.dart`. Each completed technology adds
`1 + catalogColumn` to its style. The highest score wins. Ties favor growth/civic,
then trade/knowledge/maritime, military/fortified and industry/modern, in that
order. An empty list selects growth/civic.

The map, summary and empire use [MapSpriteCatalog.city](../../clients/aonw_flutter/lib/game/map/map_sprite_catalog.dart).
The owner's city starts at level 0 and advances at populations 4, 6, 8, 10 and 14.
Foreign cities keep the neutral growth/civic level 0 illustration even while
visible. Changing the style or level replaces the frame on the existing city
component. A thumbnail releases its previous atlas when the frame changes and
its last atlas when selection closes.

## Improvements and roads

The [Rust projection](../../engine/crates/aonw_projection/src/infrastructure.rs)
reports an improvement while its tile is visible or the improvement belongs
to the recipient. The [ownership rule](../../engine/crates/aonw_domain/src/game_state/mod.rs)
uses the current owner of the city that built it. If the builder is unknown,
it uses the city controlling the tile. The recipient receives `ownedByRecipient`
and the improvement type. [Hex inspection](../../engine/crates/aonw_engine/src/hex_inspection/improvements.rs)
uses the same visibility and ownership checks before reporting `AlreadyImproved`.

Flutter uses the recipient's `dominantEra` for owned improvements. Foundation
and settlement use column 0, expansion and specialization use 1, industry uses
2 and strategy uses 3. Foreign and unclaimed improvements always use column 0.
A research-only patch can therefore change both city and field artwork without
resending individual cities or improvements.

Roads remain available while visible or when the recipient built them. When
a foreign tile leaves vision, the patch removes the foreign improvements and
roads that no longer qualify. Previously discovering the tile gives no updates
about construction, damage or repairs until visibility returns.

### Verification and historical records

- [Appearance tests](../../clients/aonw_flutter/test/features/map/read_model/research_map_appearance_test.dart)
  cover all 54 technologies, style ties and era columns. [Cache tests](../../clients/aonw_flutter/test/features/map/infrastructure/recipient_projection_cache_research.dart)
  compare a research-only patch with a full snapshot and check a second recipient's view.
- [Projection tests](../../engine/crates/aonw_projection/src/infrastructure/tests.rs)
  cover losing and regaining vision and retaining owned infrastructure.
  [Inspection tests](../../engine/crates/aonw_engine/tests/hex_inspection.rs)
  compare a hidden foreign improvement with an empty tile.
- [Historical replay verification](../../engine/crates/aonw_local_runtime/src/persistence/legacy/mod.rs)
  reconstructs the original `cityArchitecture` and `eraColumn` bytes and historical
  infrastructure changes solely to verify old command hashes. Playback displays
  the current recipient projection. The [fog regression](../../engine/crates/aonw_local_runtime/src/persistence/legacy/improvements/tests.rs)
  checks both representations of the same changes.
- The [server adapter](../../server/lib/src/game/service/stored_recipient_projection.dart)
  handles older stored snapshots and duplicate command responses. A live resync
  can use a fresh projection for the same recipient and state. A duplicate keeps
  its original revision. Missing research or ownership facts fall back to neutral art.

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

## Historical verification for client API 37

At that milestone Rust selected the city style and supplied one required
`cityArchitecture` enum per research snapshot. Active research and partial
progress were excluded. The profile used the catalog columns shared with
research recommendation ranking. Canonical state, save and replay fingerprints,
behavior version 4 and architecture budgets stayed unchanged.

The checks passed 9 Rust research and projection cases, 45 contract, local and
server cases, all-target Clippy, 122 SDK tests and 1,735 Flutter tests. The
summary review covered three goldens and all six locales at 200% text. Tests
covered atlas release, recipient isolation, patches, strict decoding, frame
replacement without population changes and the foreign-city fallback.

Two reports agreed on all 273 structural workloads. The previous 270 kept
their numeric ceilings and minimum sample counts. The API change affected
82 JSON signatures. The default profile added 33 bytes to the research object.
Three new full-snapshot JSON cases checked the response tag, unit count and
profile outside the measured interval. The object-only snapshot benchmark
remained separate. These measurements describe the API 37 corpus.

| Units | Serialized bytes | Allocated bytes |
| ---: | ---: | ---: |
| 1 | 4,781 | 11,401 |
| 64 | 38,018 | 102,504 |
| 512 | 275,016 | 801,796 |
