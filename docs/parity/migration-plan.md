# Age of New Worlds · migration plan

**The A1–A6 contract changes are implemented.** Rust owns rules, validation, disclosure and outcomes. Flutter controls the presentation of orders, territory, turn navigation, artwork, research and victory goals. Remaining M2 work includes supply verification and visual checks.

| Stage | Current evidence | Remaining work |
|---|---|---|
| M0 and M1 | [Opening tests and results](start-m0-m1.md) cover the reference build, five playable maps, city founding, worker production, save, replay and online reconnect. | Vary match seeds, check long games and complete an artifact expedition. Verify the installed release on each target platform. |
| M2 interface | The [interface report](m2-interface.md) covers orders, city markers, resource panels, combat, production, discovery, diplomacy, technology details and match results. [Paired HUDs](m2-visuals.md#matched-hud-on-all-five-maps) cover all five openings on phone, tablet and desktop. [Later turns](m2-visuals.md#larger-screens-and-later-turns) cover Starter and Dravonia at turns 5 and 15 on all three viewports. The menu and attack badge match in those frames. [Ruins comparisons](m2-visuals.md#visible-ruins-and-hidden-city-centers) retain the original fogged view and check the same public control. The [quick options](m2-visuals.md#quick-options) and [Starter board](m2-visuals.md#matched-starter-scenes) cover the menu, controls, fog and territory edges. The [zoom matrix](m2-visuals.md#camera-zoom-and-display-density) covers Starter at nine zooms and three display densities. | Run the [physical device checks](m2-visuals.md#device-checks) for map edges, scrolled options and long technology panels. Compare long rosters, turns beyond 15 and non-score outcomes. |
| M2 contracts | [ADR 0015](../adr/0015-unit-order-priority.md), [ADR 0016](../adr/0016-recipient-queries-and-ui-policy.md) and [ADR 0017](../adr/0017-recipient-facts-and-replay-receipts.md) define the client boundary. | Rehearse an online upgrade and rollback against historical data before releasing. |

The initial audit on 17 December 2026 compared the archive `../aonw` at `c6473641` with the target at `c7d2321f`. Findings labelled **baseline** describe those revisions. Links to source files open the current implementation. Earlier test counts, screenshots and protocol versions describe the builds that produced them.

The first objective was a playable game from the menu through first production on every map. At baseline, isolated city founding tests passed while every menu scenario lacked a viable founder. For each feature, start where a player invokes it and follow the result through the visible game, save and replay.

- The [acceptance matrix](migration-scenarios.md) covers rules, 40 commands, actions that issue no command, game modes and platforms.
- The [interface comparison](ui-comparison.md) uses examples from both projects to document map, dialog and navigation behavior.

## 1. Reference and scope

| Area | Reference | Decision |
|---|---|---|
| Gameplay | `../aonw/packages/aonw_core/lib`, initialization in `../aonw/lib/game` and the archived server | Reproduce observable behavior in Rust. Keep documented fixes after checking their effects on balance and saved games. |
| Game view | `../aonw/lib/game/presentation`, `../aonw/lib/map/rendering` and the [reference images](reference-catalog.md) | Restore composition, information density, layers, artwork, sizes, triggers and navigation. Record intentional differences against the affected scenario. |
| Settings | [Current settings screen](../../clients/aonw_flutter/lib/features/settings/presentation/settings_screen.dart) and [feature inventory](settings-audit.md) | Preserve the full screen, saved preferences, reset behavior and improvements. In-game quick settings must use the same model for reads and writes. |
| Client improvements | Direct mode selection, menu background, accessibility, search, requirement inspection, AI profiles and controller support | Retain these improvements where compatible. Restore missing paths, including tools. Outside settings, use the archived appearance and behavior to resolve conflicts unless an exception is documented. |
| Privacy | Recipient-specific data in all modes, including Hotseat and replay | Give panels that once read the entire world only the information disclosed to the current player. Represent unknown values explicitly. Clear the previous view on handoff. |

The archived client lives under its root `lib/`. Its `engine/` records an intermediate migration. The target already separates engine rules, recipient projections, local and server runtimes, the SDK and Flutter/Flame. Preserve that structure and [ADR 0008](../adr/0008-engine-ownership.md). The [earlier UI report](ui-flutter-migration-verification.md) allowed more visual adaptation. The current goal requires screen-by-screen comparisons.

### Baseline audit

The audit compared source, command definitions, map content, packaged scenarios, manifests, selected images, tests and earlier reports. `make client-dependency-check client-boundary-test` passed. These checks cover imports and layer boundaries. A valid DTO can still encode a presentation decision. Flutter, Dart and Cargo were unavailable during this first review, so its conclusions came from source inspection. Gameplay, builds, native tests and performance measurements followed during implementation.

| Area | Baseline evidence | Acceptance work |
|---|---|---|
| Commands | All 39 concrete domain commands in the archive have counterparts among the [40 Rust variants](../../engine/crates/aonw_engine/src/application/command.rs). The additional `CancelResearchSelection` was one of 28 UI intents. | Check access from the menu, prerequisites, cost, result, rejection, events and visibility for each player. |
| Catalogs | Matching IDs for 17 unit types, 59 buildings, 54 technologies, 11 wonders, 19 improvements, 2 projects, 5 specializations, 8 artifact types and 24 countries. | Compare unlock order, values, rule exceptions, AI use and availability in ordinary games. |
| Maps | Five maps and 2,624 hexes. JSON matched after excluding the old derived fields `terrains`, `displayTerrain` and `yieldTerrain`. Flutter copies matched `content/maps`. | The [native decoder test](../../clients/aonw_flutter/test/features/map/infrastructure/native_reference_maps_test.dart) now checks those fields. Preserve generation, gameplay and edge hit tests across zoom and camera modes. |
| Images | Revisions, sizes and SHA-256 verified for 84 PNGs across five archive manifests, with 81 distinct digests. The target had 207 PNGs under `goldens`. | Reproduce the same scenes in both games. Some target images cover individual components only. |
| Rule tests | The [44 canonical examples](../../engine/fixtures/canonical_commands/) cover 37 moves, 3 fortifications, 2 cancellations and 2 skips. Subsystem tests and [local/server command parity](../../engine/crates/aonw_server_runtime/tests/player_command_parity.rs) add coverage. | Both Rust runtimes can reproduce the same defect. Capture independent expected results from the archive. |

## 2. Playable starts and release risks

### How ordinary matches failed at baseline

The five entries in the [client catalog](../../clients/aonw_flutter/lib/features/local_game/application/local_game_catalog.dart) referenced [packaged scenarios](../../clients/aonw_flutter/assets/scenarios/) with 16 starting seats, 16 commanders and no settlers. The separate `aonw2_starter.json` preview was excluded.

1. The [local loader](../../clients/aonw_flutter/lib/features/map/infrastructure/engine_game_session_loader.dart) and [online match creation](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/multiplayer_match_document_source.dart) both consumed those files.
2. [Scenario bootstrap](../../engine/crates/aonw_content/src/scenario/bootstrap.rs) created only the listed units. The [unit constructor](../../engine/crates/aonw_domain/src/unit/entity.rs) gave commanders empty armies. The [initial state](../../engine/crates/aonw_domain/src/game_state/mod.rs) had no cities or artifacts. [Match start](../../engine/crates/aonw_engine/src/match_start.rs) added participants, the turn lifecycle, fog and contacts.
3. [City founding rules](../../engine/crates/aonw_engine/src/city/rules/founding.rs) require a settler or a commander with settler troops. Empty armies received `CityFounderNoSettlers`. Without a city, players could not produce a settler. No artifacts were available for cultural victory.
4. The [online journey](../../clients/aonw_flutter/test_live/multiplayer_gameplay_journey.dart) changed terrain and added settlers. The [native city test](../../clients/aonw_flutter/test/features/cities/infrastructure/native_city_smoke_test.dart) supplied its own unit. The [turn automation probe](../../clients/aonw_flutter/integration_test/support/native_turn_automation_probe.dart) expected a specific commander. Keep isolated coverage alongside the [real menu journey](../../clients/aonw_flutter/test/features/local_game/presentation/packaged_opening_test.dart).

### What M1 changed

The reference implementations are `../aonw/lib/game/infrastructure/persistence/initial_game_snapshot_factory.dart`, `StartingUnits.unitsForPlayers`, `InitialResourceDistributionGenerator`, `WorldArtifactGenerator` and the archived server's `initial_multiplayer_snapshot_factory.dart`.

Version 1 preserves explicit authored and test rosters. Version 2 supplies a warrior and a settler at authored positions for each seat. [Rust validates the roster](../../engine/crates/aonw_content/src/scenario/roster.rs) and uses the actual participants, map, rules, settings and seed. It omits vacant seats, places extra resources without overwriting existing deposits or objectives, and places eight reachable artifacts. Match initialization establishes fog and contacts. Players receive only their allowed views. The base map keeps its identity. Loading a match restores the saved distribution and world.

The [opening matrix](../../engine/crates/aonw_local_runtime/tests/packaged_start.rs) covers 31 rosters in four configurations, giving 124 games and 304 occupied seats. Every player reaches a city and completes worker production. In five of these games, [worker recovery](../../engine/crates/aonw_local_runtime/tests/packaged_start/worker_resume.rs) compares uninterrupted construction with a save and restore during the job. The [AI opening test](../../engine/crates/aonw_ai/tests/packaged_ai_start.rs) checks founding and production orders. Local pace defaults to `normal90` in Single and `unlimited` in Hotseat.

**Remaining work.** Each scenario currently fixes its seed, from 1001 to 1005. Let the server choose and persist a seed per online match. Preserve the generator version, seed and output needed for replay. Test multiple seeds, long-term balance, a complete outward and return trip with an artifact and the feasibility of every enabled victory condition. Reject incompatible configurations with a reason during setup. Restore Hotseat name editing and online pace selection.

### Release and continuity risks

| Baseline finding | Current state or next action | Acceptance evidence |
|---|---|---|
| The [Makefile](../../Makefile) defaulted to a local release URL. The [release guide](../../clients/aonw_flutter/docs/release.md) used different variables. [Connection configuration](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/server_connection_config.dart) rejected the URL in release mode during [composition](../../clients/aonw_flutter/lib/app/composition/app_composition.dart). | M1 aligned HTTPS and build-number settings and added [pre-build checks](../../tool/check_flutter_release.py). Verify that local play remains independent of online availability. | Install and launch the release, reach the menu, play offline and then sign in online. Standalone macOS verification requires full Xcode. |
| The [network gateway](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/serverpod_game_session_gateway.dart) reused `MapAssetPaths.starter` after reconnect. The [validator](../../clients/aonw_flutter/lib/features/map/infrastructure/recipient_projection_validator.dart) correctly rejected other map hashes. | M1 resolves [packaged assets from lobby identity](../../clients/aonw_flutter/lib/features/multiplayer/application/multiplayer_map_assets.dart). Keep lookup consistent with [online replay](../../clients/aonw_flutter/lib/features/replay/presentation/replay_online_opening.dart). | The [two-account test](../../clients/aonw_flutter/test_live/multiplayer_packaged_starts.dart) covers creation, joining, disconnection and recovery on every map. Retain tests that reject the wrong hash or recipient. |
| The [endpoint](../../server/lib/src/game/game_endpoint.dart) exposed lobby observation. The audit found no equivalent update path for an idle map. | Verify two clients without manual refresh. If needed, publish recipient-specific revision notifications and synchronize in order. | An idle player sees the other player's accepted action and a timeout. Duplicate or missing messages never replay animations twice. |
| The [replay store](../../clients/aonw_flutter/lib/features/replay/infrastructure/atomic_local_replay_store.dart) used the scenario name. The [save list](../../clients/aonw_flutter/lib/features/save_game/presentation/load_game_screen.dart) attached a recording to the first matching save. | Introduce stable match and slot IDs bound to the revision and state digest. List ambiguous legacy recordings separately. | Start two games on one map, import a third, reverse the list, delete one slot and recover a backup. Check that each recording follows its own game. |

## 3. Rust and Flutter responsibilities

**Architecture check.** Two interfaces may use different windows, artwork and hint order for identical inputs. The same command sequence must produce identical results, revisions, events and visibility. Opening, minimizing and closing a window may request data. These actions must leave the match unchanged.

| Layer | Responsibility |
|---|---|
| Rust | State, rules, world generation, legality, exact rejection reasons, quotes, predicted effects, AI, resolution, fog, disclosure, saves and replay verification. |
| Serverpod | Accounts, membership, authorization, clocks, transactions, update delivery and reconnect recovery. It invokes Rust for gameplay rules. |
| SDK and Flutter infrastructure | Strict encoding, version checks, type and consistency validation, recipient and revision identity, immutable view models. |
| Flutter and Flame | Local action drafts, selection, focus, window order and appearance, shortcuts, localization, display sorting, camera, animation, sound and preferences. Maintain one authoritative simulation in Rust. |

### Contract changes

| Item | Original behavior | Current decision and status |
|---|---|---|
| A1 · implemented | [Order logic](../../engine/crates/aonw_engine/src/unit_action_options/orders.rs) chose a single `activeOrder` using toolbar priority. | Rust exposes independent cancellation checks. Flutter combines them with concurrent activities and chooses the main control, caption, icon and badge. |
| A2 · implemented | The first founding query supplied a fixed set of fields. Local counting missed valid second-ring territory. | The [query](../../engine/crates/aonw_contracts/src/client/request/query.rs) now previews each draft. [Flutter](../../clients/aonw_flutter/lib/features/cities/application/city_workflow.dart) retains the returned selection and discards cancelled or obsolete responses. Only <code>FoundCity</code> schedules construction. |
| A3 · implemented | Switching [HUD panels](../../clients/aonw_flutter/lib/features/map/presentation/widgets/map_hud_panels.dart) during required research could send a [command](../../engine/crates/aonw_engine/src/research/commands.rs) and advance the revision. | Closing research or changing focus now updates Flutter only. The decision remains available. Reserve domain cancellation for an explicit action with a gameplay effect. [Navigation tests](../../clients/aonw_flutter/test/features/map/application/map_coordinator_turn_research_test.dart) cover the distinction. |
| A4 · implemented | The engine chose when to show end turn and which unit to focus. | Rust exposes [lifecycle eligibility](../../engine/crates/aonw_engine/src/turn_availability.rs) and [manual work](../../engine/crates/aonw_engine/src/pending_turn_actions/query.rs). Flutter controls [navigation order](../../clients/aonw_flutter/lib/features/turns/infrastructure/pending_turn_actions_view_mapper.dart) and selection gating. Automatic play still checks all work. |
| A5 · implemented | Rust formerly chose the style of a city and the sprite column for improvements. | [Flutter](../../clients/aonw_flutter/lib/features/map/read_model/research_map_appearance.dart) uses recipient research and ownership. [Rust](../../engine/crates/aonw_projection/src/infrastructure.rs) filters foreign infrastructure after sight is lost. |
| A6 · implemented | The engine chose compact victory guidance, treasury warnings and three research cards. | Rust exposes [progress](../../engine/crates/aonw_engine/src/outcome/victory_progress.rs), income and scores. Flutter chooses [goals](victory-guidance.md), [warnings](hud-status-policy.md) and [research cards](research-recommendations.md). |

Keep `canExcavateArtifact`, founding capability, rush quotes, strategic scores, projected balances and route costs in Rust. Presentation order belongs in the client. An authored `defaultZoom` is an initial map hint. Flutter controls the camera thereafter.

### A1 implementation and regression checks

1. [Owned unit data](../../engine/crates/aonw_projection/src/unit.rs), `pendingAction` and `cityFoundingDraft` already describe the recipient's activities. For the selected unit and revision the [query DTO](../../engine/crates/aonw_contracts/src/client/response/query.rs) exposes `cancelRejectionCode`, `workerJobCancelRejectionCode` and `workerAssignmentCancelRejectionCode` directly. Each field is required. Null means its own command passes validation. A saved move and a reversible skip can coexist.
2. The [SDK parser](../../packages/aonw_engine_client/lib/src/protocol_unit_order_facts.dart) validates independent cancellation reasons and [queued movement timing](../../engine/crates/aonw_contracts/src/client/response/unit_orders.rs). The pure Flutter function [activeUnitOrders](../../clients/aonw_flutter/lib/features/unit_actions/read_model/active_unit_orders.dart) applies the archived priority from `hud_selection_unit_mode_action_specs.dart`. The [toolbar](../../clients/aonw_flutter/lib/features/unit_actions/presentation/active_unit_order_toolbar.dart) displays the chosen model.
3. Capture the recipient, session, unit, data stamp and query at selection time. Invalidate stale callbacks. Recheck the context before dispatching once. A blocked worker cancellation must never trigger the broader `cancelUnitAction`. Preserve the exact commands `cancelWorkerJob` and `cancelWorkerAssignment`.
4. Keep [local/server parity](../../engine/crates/aonw_server_runtime/tests/player_query/active_unit_orders.rs), [order priority](../../clients/aonw_flutter/test/features/unit_actions/read_model/active_unit_orders_test.dart), [toolbar](../../clients/aonw_flutter/test/features/unit_actions/presentation/active_unit_order_toolbar_test.dart) and [callback](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_active_order_callback_test.dart) coverage. Exercise concurrent activities, a queued move with a skip, healing, a merchant route and selection changes during a query. Two display orders over the same facts must retain the same legal commands. Switching layouts must issue zero mutations.

### A2 acceptance path

The [menu test](../../clients/aonw_flutter/test/features/local_game/presentation/packaged_opening_test.dart) starts each packaged map and confirms one founding command. The [native workflow test](../../clients/aonw_flutter/test/features/local_game/infrastructure/local_game_catalog_smoke_test.dart) selects a second-ring field, removes its connecting tile, cancels and reopens the preview, and checks save and replay. The [async tests](../../clients/aonw_flutter/test/features/cities/application/city_founding_preview_test.dart) cover changed recipients, state digests, revisions, failed previews and repeated confirmation.

### Compatibility and rollout

1. The audit started at client API 47 and host API 11. M1 used 48 and 12. A1 used client API 49 and server host API 13. A2, A4 and research scores used 50 and 14. Research catalogs and improvement ownership used 51 and 15. [Recipient city history](../multiplayer-protocol.md#player-snapshots-and-patches) used 52 and 16. [Technology details](../multiplayer-protocol.md#research-options) and [unit health](../multiplayer-protocol.md#unit-action-options) use **client API 53 and host API 17**. [ADR 0015](../adr/0015-unit-order-priority.md) supersedes [ADR 0014](../adr/0014-shared-gameplay-read-models.md) only for toolbar priority. Keep the [responsibility map](ui-authority-map.md) current. Engine behavior remains 5 and writes use schema 3. Schema 2 remains readable for compatible behavior.
2. Change Rust DTOs, local and server encoding, strict SDK parsing, adapters and tests together for every released contract. Inspect cached server responses. The [multiplayer protocol](../multiplayer-protocol.md) explains why the A1 query needs coordinated deployment even though its result is transient. Reject unsupported native versions before play and coordinate client builds, host upgrades and server version policy.
3. The [verification reader](../../engine/crates/aonw_local_runtime/src/persistence/verification.rs) checks historical receipts and new versioned hashes against their respective encoders. Keep both paths covered by frozen samples. [ADR 0017](../adr/0017-recipient-facts-and-replay-receipts.md) describes the older client limitation and the handling of stored online responses.
4. Review each [InteractionStateDto](../../engine/crates/aonw_contracts/src/canonical/interaction.rs) variant and its role in the state digest. Targeting drafts can be local. Reversible skips restore movement and worker jobs alter state. Preserve domain effects and the legacy reader. Evaluate behavior version changes separately for rule adjustments such as supply limits.
5. Before release, rehearse rollback of binaries and data on a copy. [Godot scripts](../../clients/aonw_godot/game/infrastructure/engine/client_protocol.gd) declare API 7. Track that existing mismatch separately from Flutter migration.

## 4. Milestones

| Stage | Scope and progress | Exit criteria |
|---|---|---|
| M0 · reference | Run pinned revisions and preserve saves, replays, responses and images. Retain tests for the failures in section 2 and for settings. Initial evidence is available. | Every case has inputs, expected results and evidence. Reproduce failures or label them unconfirmed. |
| M1 · playable opening | Shared Rust start, roster, pace, artifacts, release configuration and online map selection are in place for the documented cases. Track outstanding variants in section 2. | Each player can found a first city. Humans and AI develop a settlement. Identical seeds and commands reproduce results. |
| M2 · orders and cities | A1 through A4 are implemented. The [production confirmation](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_production_change_test.dart), [city label input](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_city_label_input_test.dart) and [return to menu](../../clients/aonw_flutter/test/app/navigation/aonw_router_map_exit.dart) have coverage. The [visual checks](m2-visuals.md) cover markers, fog, combat feedback, opening counters, portraits and warrior orders on five maps, discovery, diplomacy, Agriculture details and score results. Native research descriptions, eras, effects and boosts match the archived labels for 54 technologies in six languages. Supply verification and the remaining windows are open. | Play from the menu through a city, research, worker, production and a turn change to a save. Navigation sends no commands. Verify the supply rule before changing it. |
| M3 · turn and HUD | Maintain historical receipt verification. Extend shared dialogs, later development goals, unit controls and the remaining HUD comparisons. | Presentation changes leave state, replay verification and outcomes intact. Check appearance and input for every window. |
| M4 · complete match | Finish combat, logistics, trade, AI, every victory path, presentation and performance. | Play through to a result and run differential tests against the [acceptance matrix](migration-scenarios.md). |
| M5 · continuity and networking | Track slot identity, data migration, passive updates and account issues from M0 onward. Verify them together here. | Test two clients, network loss, Hotseat, import and backup recovery without data loss or privacy leaks. |
| M6 · tools and distribution | Complete editors, custom maps, platform support and distribution. Assess mobile Rust and web feasibility alongside the M1 work, ahead of release. | Separately demonstrate installation, input, save, restart, gameplay and performance on each platform. |

Review gameplay balance independently of presentation. Verify each projection change against frozen historical receipts and recipient disclosure tests before release.

## 5. Completion criteria

- For each matrix entry record the archived result, current result, a test or recording and the rationale for any intentional difference. File counts and test counts alone cannot measure completion.
- Run both games with shared inputs. Compare legality, cost, event ordering, effects, movement, visibility and outcomes after normalizing formats. Compare bytes and hashes within a single contract. Derive expected results independently of the engine under test.
- Run `make bootstrap`, `make architecture-check`, `make engine-quality-check`, `make flutter-client-check`, `make server-native-test`, `make server-test` and `make generated-code-check`. The project pins Flutter 3.44.2 and Rust 1.97.1.
- Run `make server-integration-test`, `bash tool/run_server_integration.sh public-client` and production client tests separately. For release, run `make release-check` and launch the installed package. See [critical journeys](../critical-e2e.md) and [persistence policy](../engine-persistence.md).
- In profile mode run `make flutter-client-full-hud-performance-check` and exercise a real Dravonia game. For the current macOS test retain the 16.667 ms p99 limits for both build and raster time, zero overruns and at most 192 MiB of resident memory growth. Measure other devices independently.
