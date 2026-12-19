# UI field and behavior authority

The reference is the archived `aonw` revision
`c6473641e57eb4337218234669c361db01c45d6e`. The original audit covered
client API 44 and behavior 4. The current queries use client API 54,
server host API 18 and behavior 5. See [ADR 0017](../adr/0017-recipient-facts-and-replay-receipts.md). The linked audits describe individual panels
and their verification scope.

Gameplay data below comes from shared local/online adapters or recipient-safe
recorded observations in replay. Queries carry the expected revision; adapters reject
inconsistent recipient, map/ruleset identity or response stamp. Only accepted
engine outcomes update gameplay projections. Replay does not acquire command
capabilities or issue selected-unit action-options queries.

| Surface and required fields | Authoritative source | Flutter responsibility / detailed audit |
| --- | --- | --- |
| Map identity, dimensions, terrain, height, river, authored zoom, objectives and reference pages | Rust reads immutable map content | Hex geometry, textures, camera limits, zoom gestures and labels |
| Visible/discovered coordinates, visible units/cities/artifacts/improvements/roads | Recipient projection in `aonw_projection` | Draw disclosed objects; never discover a hidden object locally |
| Unit ID, owner, kind, name, position, health, posture and public presentation | Visible unit projection | Marker, stack, health bar and animation clip |
| Own movement allowance, orders, work/founding/excavation progress, carried units/artifacts | Owner-only unit details | Status label and supplied action availability; omit private details for foreign units |
| Fortify, skip, general cancel, worker job and assignment cancellation, injury, queued movement timing and movement scale | Rust `unitActionOptions` and the owned unit projection | Flutter chooses [order priority](active-unit-orders.md), captions, badges and icons. [Routine actions](unit-action-affordances.md) retain their query context. |
| Movement allowance, queued order, reachable cells and costs, route steps, turn boundaries and road edges | Rust reachability, route queries and owned stored routes | [Targeting and cursor lifetime](../multiplayer-protocol.md#movement-and-attack-queries), confirmation, [path and ghost](route-presentation.md) |
| Attack capability, rejection, legal targets, effective stats, damage bounds, counters, retreat and actual damage | Rust attack options, combat preview and accepted execution evidence | Attack mode, target count, confirmation, effects and labels |
| Selection, hover and target palette | Local input over disclosed projection, with Rust action options | Transient UI intent; choosing an icon does not validate a command |
| Hex classification, scores, recommendations, yields/defense, resource visibility, improvements/technology/build turns | Rust `hexInspection` | Inspect cursor without changing selection; no terrain yield table in Dart |
| City-site and growth markers | Rust `cityPlanning` | Display preferences and overlays |
| Worker improvement options/build turns, assignment/road availability and automatic target/action/cost | Rust `workerOptions`; own job details | Select, preview, confirm/cancel; never choose an automatic worker target |
| Explore target/cost, merchant travel/route destinations, detachment kind/destination | Rust `unitLogisticsOptions` | Present choices and send the selected typed command |
| Founder center, selected/available/ranked territory and required count/radius | Rust `cityFoundingOptions` | Render each returned selection, submit a toggle for preview and send the approved fields on explicit confirmation |
| City founder, relative order among known cities and current health | Rust exposes recipient-scoped `origin` and health. The SDK supplies the ruleset's public base health. | Flutter chooses [capital stars](city-field-map.md#capital-markers), [health bars](city-field-map.md#city-health), label placement and hit areas. |
| City name/owner/color, population, completed technologies, growth/capacity, structures, artifacts and objective control | Own inspection plus disclosed identity | Choose city architecture and sprite levels. [City field map](city-field-map.md), [objective control](objective-control.md) |
| Worked/manual/effective hexes, limit, expansion candidates, tile yields and full economy sources/totals | Rust city queries, shared economy/science/turn policies | [City economy](city-economy-inspection.md); no local settlement or yield calculation |
| Production target/investment/overflow/cost/rate/ETA, spawn blockage, rush quote, availability and reservations | Rust production queries using command policies | [Production fields](production-field-map.md), [production composition](city-production.md) |
| Building/wonder effects/requirements/current-versus-completed output; unit effective stats/supply/upkeep; eight sort priorities | Rust production details and rankings | [Production details](production-details.md); localized tie-breaking only after equal engine ranks |
| Treasury, income/cost breakdown, stability sources/costs, war weariness | Own economy projection | Deficit warning, numeric formatting and popovers. [status policy](hud-status-policy.md) |
| Strategic stock/output/reservations/deposits/trades/known partners and shortages | Recipient resource inventory | [Strategic inventory](strategic-resource-inventory.md); navigation uses supplied city/contact IDs |
| Science yield/sources, active research/progress/cost/overflow, availability, prerequisites/exclusions/unlocks, scores/reasons/ETA and authored catalog positions | Rust research query and projection | [Research](research-recommendations.md); card priority and count, graph layout, atlas art and localized prose |
| Own discovery, event identity and completion payload | Accepted recipient events and observed AI/replay frames | Bounded popup acknowledgement, minimize/restore/suppress; no research completion in Dart |
| Player name/country/color, own submission and aggregate submitted/required counts | Recipient roster and turn projection | Avatar rail and participant popup; other players' individual submission flags remain private |
| Contact/status/score/expiry, bilateral history, proposals/messages/answers/promises and awaiting-response flag | Rust diplomacy projection/query and shared response predicate | [Diplomacy](diplomacy-field-map.md); conversation filter and popup acknowledgement |
| Resource offer/exchange options, payment/duration/availability | Rust trade-offer query and command validation | Collect player intent; [trade offers](resource-trade-offers.md) |
| Victory configuration/progress, objective controller/hold state, scores, outcome and shortfalls | Rust victory rules and recipient projection | Goal priority and warning levels. [Guidance](victory-guidance.md), [outcome](match-outcome.md) |
| Empire city comparisons, balances, unit readiness/composition and current statistics | Rust `empireOverview`, shared unit-work and city-output rules | [Empire](empire-field-map.md); city row order, tables and supplied focus targets |
| Activity categories/facts/turns/subjects, cursor, truncation and timeline bins | Rust recipient activity history/timeline | [Activity](activity-history.md); filter/page/plot/focus, no synthetic domain history |
| Manual work, attack and contact facts, activation flag, lifecycle eligibility, turn mode/number/actor/phase | Rust `pendingTurnActions` and turn projection | Navigation priority, end-turn control, keyboard and gamepad. Automation checks all manual work |
| First-turn guide steps and anchors | Authored client help text and visible controls | Local acknowledgement per session/recipient; [guide](first-turn-guide.md) |
| Hotseat actor/turn, private handoff and AI participant/profile | Rust local lifecycle and turn runtime | Opaque handoff, native AI scheduling and user settings; [handoff](hotseat-handoff.md) |
| Lobby roster/seats/host/ready/connected/start, visibility/invite/discovery/queue | Server application policy, authenticated membership and leases; Rust validates match setup | Input/forms, pagination and stream display; [presence](lobby-presence.md), [discovery](lobby-discovery.md) |
| Timeout actor/order/revision and completion | Rust timeout preparation; server scheduling and transaction | Display only; [timeout boundary](turn-timeout-boundary.md) |
| Save metadata, mode/turn/fingerprint, document validation/resume/replay | Rust persistence and local session runtime | Atomic platform storage, named slots, file picker and export |
| Online archive identity, access, checkpoint verification, recipient frame and fixed replay boundary | Server membership/journal plus Rust replay/query | [Online archives](online-archives.md); client imports a same-origin/account reference, never canonical online state |
| Profile identity/name and version compatibility | Authenticated server endpoints | Forms and failures; history retains account identity |
| Languages, text/contrast/motion, map/camera/audio/gamepad/window and performance preferences | Client settings and platform ports | [Settings inventory](settings-audit.md); AI profile is passed to Rust |

Numeric contract validation in `recipient_economy_validator.dart` checks that
received sums and breakdowns agree. `route_metadata_validation.dart` checks
received turn labels for consistency. Neither produces a missing domain result
or becomes a fallback engine. Randomness in the audio adapter shuffles music;
combat and AI randomness remain in Rust. Camera interpolation, sprite timing,
screen breakpoints, localized number formatting and modal/input ownership are
presentation behavior and remain in Flutter.

The server owns accounts, admission, presence, persistence transactions and time
scheduling. These are hosting policies, not a second gameplay engine. Gameplay
commands, queries, timeout preparation and replay all call the same Rust rules.
The 44 canonical-command fixtures and all 40 closed command shapes compare
local/server outcomes and every recipient snapshot in
`aonw_server_runtime/tests/player_command_parity.rs`.
