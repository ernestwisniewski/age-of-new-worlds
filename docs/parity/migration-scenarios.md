# Game acceptance matrix

[Migration plan](migration-plan.md) · [M0 and M1 results](start-m0-m1.md) · [Interface and dialogs](ui-comparison.md)

The statuses describe the migration baseline. Each row is a verification task. **Gap** identifies a demonstrated difference in a code path or data. **Compare** means both implementations are available for comparison. **Preserve** marks a new client feature that needs regression coverage. **Check** marks a hypothesis that requires running the game. No row certifies that a device test has passed.

## First test from the menu

1. Use the production catalog and application bundle. Choose Single, a map, a nation, AI and fog settings. Record the seed, parameters and hashes. Use the original map JSON, unit list, costs and world state.
2. Check each participant's start inside a Rust test and separately through that participant's permitted view. Each settler must be able to reach a city site with enough land. Verify at least one complete founding path for every start, including distance from neighbors.
3. Select a technology, move, draft territory, cancel, select again, confirm and advance turns as required. Compare the name, population, borders, growth and costs. Check the actions the AI actually takes.
4. Queue a worker, complete production and build an available improvement. Save while work is underway, close the process and resume. Replay the same segment. Compare progress, events and the result with an uninterrupted match.
5. Repeat on Starter, Dravonia, Myranth, Terenos and Verdantia. Include both Single turn modes, sequential hotseat and simultaneous online play. Vary the starting player and fog between runs. When CI time is limited, keep one real start per map and run the full matrix before release.

## Match setup

| ID | Status | Scenario and acceptance criteria |
|---|---|---|
| S01 | Gap | A regular match uses the deterministic start in the [plan](migration-plan.md). Test scenarios retain their own units. Loading restores the saved placement. |
| S02 | Gap | Place extra starting resources with bonus, luxury and strategic categories, occupied tiles, existing deposits and objectives in mind. Keep artifacts clear of starts and objectives. Test the trip to an artifact and the return with cargo. |
| S03 | Gap | The archive supported pace selection. At baseline, [local setup](../../clients/aonw_flutter/lib/features/local_game/infrastructure/local_match_mapper.dart) and [online setup](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/multiplayer_match_document_source.dart) omitted rules. The [SDK](../../packages/aonw_engine_client/lib/src/protocol_match.dart) defaulted to unlimited play without a score decision. Select a profile by ID and compute and validate its parameters in Rust. |
| S04 | Gap | Support two people in hotseat, including on maps with higher capacity. The baseline filter required at least two opponents. Restore name and roster editing, including two people plus AI. Track slot capacity separately from the actual player count. Changing maps removes incompatible slots and units. |
| S05 | Preserve | Keep nation, fog and turn mode selection, plus individual AI difficulty and personality. Returning from review preserves settings. Review shows effective rules, player count, map and active victory conditions. |
| S06 | Gap | Support official and custom maps, previews, validation before starting and a clear error for a damaged map. Restore direct resume of an active online match from the menu after verifying access. |

Use the pace reference in `../aonw/packages/aonw_core/lib/game/domain/match_rules/` to check parity. The profile name describes the intended pace. Do not automatically impose a real-time limit.

| Profile | Archive scenarios | Turn limit | Score at limit | Domination |
|---|---|---:|---|---|
| `standard60` | Single and lobby | 120 | yes | 45% for 10 turns |
| `normal90` | Single, default | 180 | yes | 47% for 12 turns |
| `long120` | Single and lobby | 240 | yes | 50% for 14 turns |
| `unlimited` | Single and lobby | none | no | 60% for 5 turns |

Check science, growth, construction, worker tasks, scaled objectives and countdowns in each profile. Cost, forecast and actual completion turn must agree after resuming and on the server. The [pace guide](../game-design/pace-profiles.md) contains historical implementation names.

## 28 interface intents

These are concrete `GameIntent` subtypes from `../aonw/packages/aonw_core/lib/game/domain/command/`. Many carry the historical `Command` suffix. The table omits only that suffix. The distinction matters when moving handling into [local interaction state](../../clients/aonw_flutter/lib/features/map/application/map_interaction_state.dart).

| ID | Archive intents | New client behavior |
|---|---|---|
| I01 | `TileTapped`, `CityTapped`, `SelectTile`, `SelectUnit`, `SelectCity`, `SelectFieldImprovement` | Change local selection and read details. In order mode, keep target selection and confirmation separate. |
| I02 | `FocusTurnStartAction`, `FocusNextPendingAction` | Focus the highest priority at turn start. Manual navigation selects the next permitted object, keeps cycling and leaves the decision to the player. |
| I03 | `ToggleMoveTargeting`, `StartAttackTargeting`, `CancelAttackTargeting` | Keep the target local and query the route and preview. Exiting clears the draft and preserves any existing order. |
| I04 | `StartCityFounding`, `CancelCityFounding`, `StartCityWorkedHexSelection`, `CancelCityWorkedHexSelection`, `StartCityExpansionSelection`, `CancelCityExpansionSelection` | Enter and leave the mode locally. Rust queries return candidates. Only a confirmed change triggers G06 or G07. |
| I05 | `StartWorkerActionSelection`, `ChooseWorkerImprovementIntent`, `ConfirmWorkerImprovementIntent`, `CancelWorkerActionSelection` | Selecting an item updates the preview. Only confirmation triggers a single G10 operation. Closing the view and stopping work in progress are separate actions. |
| I06 | `StartMerchantTradeRouteSelection`, `CancelMerchantTradeRouteSelection`, `StartMerchantMoveToCitySelection`, `CancelMerchantMoveToCitySelection` | Preserve the existing route until the engine accepts a new G05 order. Cancelling the draft returns to the merchant. |
| I07 | `StartCommanderMergeSelection`, `CancelCommanderMergeSelection` | Document a reachable path in the archive. Local selection leaves the army composition unchanged. Every actual change requires a Rust rule and command. |
| I08 | `CancelResearchSelection` | A special case of G12. Distinguish closing a dialog, deferring selection and changing a persistent decision in a legacy match. |

## Commands and rules

The cases below group all [PlayerCommand](../../engine/crates/aonw_engine/src/application/command.rs) variants. For each variant, test a successful execution, an unauthorized player, a stale revision and at least one domain rejection where applicable. A rejection leaves the world unchanged. Retrying an online action with the same identifier must never execute it twice. Compare local and server results for all recipients. Compare the result separately with the archive.

| ID | Status and commands | Key acceptance case |
|---|---|---|
| G01 | Compare · `MoveUnit`, `AutoExploreUnit` | Test land, water, mountains, roads, multi-turn movement, a blocked next step, a scout and loss of visibility. Preview costs and turn boundaries must match execution. Replay only the segments disclosed by movement evidence. |
| G02 | Compare · `SkipUnitTurn`, `FortifyUnit`, `CancelUnitAction` | Undoing a skip restores previous movement. Check queued movement with a skip, recurring orders and healing at the owner's turn transition. Keep the [recovery fix](fortified-recovery.md). |
| G03 | Compare · `AttackHex` | Cover units and cities, ranged attacks, counterattacks, retreat, damage, capture, recovery, promotion and target loss. Compare the preview range with the result. Confirming after a target disappears must never attack a different object. |
| G04 | Check · `DetachTroop` | Use an army with different troop types. Test detachment to a legal hex and lack of space. Trace how an army forms in regular play and how merge selection works. The presence of `CommanderMergeSelection` in data alone does not establish that the action is reachable. |
| G05 | Compare · `AssignMerchantTradeRoute`, `MoveMerchantToCity` | Use two owned cities, a one-way trip and a recurring route. Check the engine ETA, cancellation, loss of a city en route and payment of profit exactly once. |
| G06 | Gap · `FoundCity` | Select A next to the center, then B in the second ring reachable only through A. Removing A removes B. A response to an old draft must never restore B. Cancellation preserves the revision. Final confirmation rechecks terrain, connectivity and distance. |
| G07 | Compare · `ToggleWorkedHex`, `SelectCityExpansionHex` | Cover manual and automatic tiles, the population boundary, territory limit, growth and changes in expansion preference. Check displacement of passive yield and the summary before and after resolution. |
| G08 | Gap · `StartBuilding`, `StartUnitProduction`, `StartCityProject` | Check available and future items, changing a target after investment, alternative reservations, shortages, supply limits, blocked deployment and a continuous project. Selection by ID must survive result reordering. |
| G09 | Compare · `StartWonder`, `RushProduction`, `SetCitySpecialization` | Two cities complete the same wonder. Verify one winner and the correct production refund. Compare rush cost, overflow and the effect of specialization on the next turn. |
| G10 | Compare · `SelectWorkerImprovement`, `ConfirmWorkerImprovement`, `CancelWorkerJob` | In the [baseline rules](../../engine/crates/aonw_engine/src/worker/rules.rs), both selection and confirmation could start work. Preview must send zero commands and confirmation exactly one. Cancelling work preserves independent activities. |
| G11 | Compare · `AssignWorkerToHex`, `CancelWorkerAssignment`, `BuildRoad`, `AutomateWorker` | Check assignment, recall, city range, road construction, movement cost, depleted charges and automatic retargeting when a tile becomes occupied. AI, preview and resolution use the same yields. |
| G12 | Gap · `SelectTechnology`, `CancelResearchSelection` | Cover requirements, mutual exclusions, discounts, overflow and zero science. Changing panels during a pending decision sends no command. Explicitly cancelling an old commitment preserves already active research. |
| G13 | Compare · `DeclareWar`, `SendGoldGift` | Check first contact, truce, declaration of war and a gift exceeding the balance. Verify relationship changes, cost, expiry and visibility to a third player. |
| G14 | Compare · `SendDiplomaticProposal`, `RespondDiplomaticProposal`, `SendDiplomaticMessage`, `RespondDiplomaticMessage` | Test an offer and message in the same turn, acceptance, rejection, expiry and a late response after reconnecting. Verify history, promises and AI reaction while keeping the conversation private. |
| G15 | Compare · `OpenResourceTrade`, `OpenResourceExchange` | Check stock, extraction, existing reservations, paid trade and exchange, shortages after an offer changes and agreement expiry. The resource card and city balance must match settlement. |
| G16 | Setup gap · `StartArtifactExcavation`, `StoreArtifactInCity`, `TradeArtifact` | Find an item in regular play, excavate it, carry it at a movement cost, deposit it and trade it for gold. Check loss of city control and the count of unique types toward victory. |
| G17 | Compare · `EndTurn`, `SubmitTurn` | Test the next sequential turn, the last simultaneous submission, a removed participant, AI, focus loss, retry and timeout. Verify exactly one resolution and one recipient change. |

### Rules beyond the command list

**Supply.** The archived `city_unit_supply_rules.dart` in `packages/aonw_core/lib/game/domain/city` adds net food after costs and bonuses to population. The [Rust implementation](../../engine/crates/aonw_engine/src/production/supply.rs) at baseline added food from tiles. With a population of 3, a yield of 5, upkeep of 1 per person, no bonuses and before the map cap, the two results are **5 and 8** respectively. Check that the catalog and command both reject a unit that would exceed 5. Use the shared [net calculation](../../engine/crates/aonw_engine/src/economy/turn/city_output.rs). Add tests with a building, technology, specialization and replacement of the city's own queue.

**Development goals.** The archived `game_objective_catalog.dart` and `game_objective_tracker.dart` cover the opening, expansion, pressure and urgent strategic goals. The [client views](../../clients/aonw_flutter/lib/features/objectives/presentation/) show map objectives, score and victory hints. Separately restore progress for research, the capital, exploration, a worker, improvements, additional cities, forces and stability. Rust evaluates conditions and progress according to pace. Flutter orders the list and may focus a related action.

**AI.** The [Rust policy](../../engine/crates/aonw_ai/src/policy_actions.rs) includes diplomatic responses. Check independent initiatives from `ai/diplomacy_ai_initiative.dart`, surplus trading, specialization and national preferences from `ai/civilization/civilization_profile_catalog.dart`. Create situations with a new contact, shared threat, advantage, deficit and surplus. Record the chosen action and reason. Run a series of games with the same seeds while varying seats, difficulty, personality and battery saving. Measure turns to the first city, production and research, idle time, offer count, outcomes and turn duration. A new strategy may make different choices as long as they remain deterministic and legal.

**Victory.** Reach conquest, domination, cultural victory and a score decision. Separately test a draw, falling below the threshold just before the end, several conditions met at once, a disabled condition and unlimited play. Verify results, statistics, history, final-turn replay and the absence of commands after the game ends.

## Session, data and release

| ID | Status | Scenario and acceptance criteria |
|---|---|---|
| D01 | Gap | Test [local saves](../../clients/aonw_flutter/lib/features/save_game/application/local_save_store.dart) and replays. Include manual and automatic slots, deletion with confirmation, export, import, power loss during a write, a corrupt file and backup recovery. Associate the camera and local dialog state with the match and recipient outside engine state. |
| D02 | Gap | Old JSON files from `../aonw/lib/game/infrastructure/persistence/json_game_repository.dart` need a separate importer. Detect the version, map and data completeness. Convert a copy to a validated Rust model and compare state and the next turn. Report missing data that prevents full reconstruction. Preserve the source and never invent history. |
| D03 | Gap | [Replay](../../clients/aonw_flutter/lib/features/replay/presentation/replay_screen.dart) has a shared map, slider and 0.5×, 1×, 2× and 4× speeds. Restore stepping in both directions, event descriptions, turn markers, a free camera and 3×, 10× and 20× speeds. Only authorized viewers can change perspective. Seeking clears stale context. Viewing never modifies the world. |
| D04 | Preserve | [Hotseat](hotseat-handoff.md) blocks the map, shortcuts and accessibility semantics until handoff. Also test with an open dialog, a private message, AI movement and after loading. Changing players clears audio, focus, hints and private resources. |
| D05 | Gap | Keep the email account and profile. Restore Google, Apple and Steam sign-in from the archive in the client. The [server](../../server/lib/server.dart) supports these providers. Check cancellation, resume, token refresh, account switching and history association. |
| D06 | Compare | Test public and private lobbies, invitation codes, quick play, roster editing, a full lobby, host departure, readiness and two players claiming the last seat. After a roster change, the lobby and game must agree on participants. |
| D07 | Gap and test | Run every map on two clients, including a passive recipient, interruption and resume, and repeated delivery of the same response. Compare revision markers, reject mismatched maps or rules and hide local saves online. Keep returning to the menu separate from conceding. |
| D08 | Check | Check remote protocol compatibility before the [transport](../../clients/aonw_flutter/lib/features/multiplayer/infrastructure/serverpod_game_transport.dart) decodes data. Handle an older client, a newer server, an engine behavior change and an outdated map with clear messages. Keep API, host, schema and behavior versions separate. |
| D09 | Check | Rehearse database migration on a copy. Map accounts, memberships, history, active matches, checkpoints and replays. Count records and verify permissions. Keep incompatible matches in a supported archive or finish them on the appropriate version before switching. |
| D10 | Gap | Restore tools from the archived `lib/editor` and `lib/developer`. Create, edit, save and reopen a custom map, validate it in Rust and start a match. Separately adjust animation frames, offsets and timing. Load tools only when opened. |

### Platforms

At baseline, Flutter included only a macOS runner. The [SDK build script](../../packages/aonw_engine_client/hook/build.dart) requires the target operating system and architecture to match the build machine. The previous client also supported Windows, Linux, Android, iOS and Web. The version change from `1.1.17+89` to `0.1.0+1` requires a check of the update channel and app identifiers before publication.

| Proposed order | Scope and acceptance criteria |
|---|---|
| macOS arm64 | Verify the actual artifact, API address, signature, window, access to the previous installation's data and keychain. Restore from minimization and reactivate the app. |
| Windows and Linux | Check Flutter projects, the correct Rust library, audio, save paths, full screen, gamepad and Steam release. Restore automated build tests based on the archived `.github/workflows`. |
| Android and iOS | Build Rust for the correct ABIs. Check secure storage, lifecycle, rotation, touch, audio interruptions, memory and upgrades over an existing installation. Test on physical devices. |
| Web | Prototype Rust in WebAssembly in a separate worker, persistent browser storage and online transport early. Check `dart:io` and FFI constraints, size and startup time. Flutter Web alone does not provide the engine. |

### Recording results

For each ID, record both project revisions, map and seed, participant, profile, steps, expected and actual results, test or image pair location, difference and decision. Use the working statuses “pending verification”, “difference reproduced”, “fixed”, “verified” and “intentional deviation”. Record a reason for any intentional deviation. For UI checks, also record the language, text scale, dimensions, input mode and animation state.
