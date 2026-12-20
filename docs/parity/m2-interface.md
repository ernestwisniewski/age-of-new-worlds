# M2. Expedition setup, map controls, dialogs and unit orders

This 19 December 2026 report covers work since [playable starts on all five maps](start-m0-m1.md) in `261a122f`. The reference is the archived `aonw` project at `c6473641`. Flutter controls the setup, map, input and dialogs. Rust supplies technology rules, current orders and effective unit health through the recipient queries shared by the client and server. The save format and gameplay rules remain unchanged.

## From the main menu to the map

Single Player and Hotseat use the expedition background and heading, a two-step setup, map cards in an expandable picker and a fixed bottom bar. Players still choose the mode in the main menu and keep the newer settings, including AI slots and parameters. The buttons adapt to the available window width.

| Expedition setup | First turn on Starter | Return to the menu |
|---|---|---|
| ![Expedition plan](../../clients/aonw_flutter/test/features/local_game/presentation/goldens/setup_singlePlayer_phone.png) | ![Selected warrior](m2/hud_starter_current.png) | ![Save and exit](m2/exit_phone.png) |

The Starter image comes from the latest [paired captures](m2-visuals.md#matched-hud-on-all-five-maps) on macOS ARM64. The exit dialog comes from the earlier macOS ARM64 run. Both used the native Rust engine and a 390 × 844 viewport. The [archived screenshot](reference-map/phone_map.png) shows a later turn with a city. The [paired Starter scenes](m2-visuals.md#matched-starter-scenes) now match turn, camera, visibility and units across both renderers. They cover the board and Mining dialog. The [five paired HUDs](m2-visuals.md#matched-hud-on-all-five-maps) compare the same opening state and camera in both renderers on macOS ARM64.

- The Menu button sits in the upper left. The resource bar reserves space for it. The side toolbar keeps the original core icons in order and includes the newer actions.
- The [exit dialog](../../clients/aonw_flutter/test/app/navigation/aonw_router_map_exit.dart) lets local players save and exit, leave without saving or return to the map. A save error keeps the dialog open for another attempt. Online, the dialog reports connection status at the time it opens and hides the local save option.
- [Closing research](../../clients/aonw_flutter/test/features/map/application/map_coordinator_turn_research_test.dart) or switching panels changes only Flutter state. The required decision remains available. Navigation sends no command and leaves the match revision unchanged.

## Maps and markers

The [map comparison](../../tool/check_reference_maps.py) covers 2,624 hexes and 11 objectives. A [native map test](../../clients/aonw_flutter/test/features/map/infrastructure/native_reference_maps_test.dart) checks the three fields Rust now derives for each hex, `displayTerrain`, `yieldTerrain` and `terrains`.

| Map | Hexes | Objectives | Texture comparison |
|---|---:|---:|---|
| Starter | 49 | 1 | Generated texture. The archive had no JPEG for this map. |
| Dravonia | 1,200 | 4 | Six JPEG pages match the archived bytes and placement. |
| Myranth | 475 | 2 | Six repacked pages correct the lower edge of odd columns. All 475 hexes retain the archived color samples. |
| Terenos | 300 | 2 | Four JPEG pages match the archived bytes and placement. |
| Verdantia | 600 | 2 | Six JPEG pages match the archived bytes and placement. |

The graphical map restores the original grid thickness and elevation walls. It draws shared edges once. In tile mode, the top face and grid rise by 12 world units before the 0.62 vertical scale, equivalent to 7.44 logical pixels at 1× zoom. The camera inverts this offset for [tile picking](../../clients/aonw_flutter/test/game/static_map_layers_test.dart) after undoing pan, zoom and cinematic projection. Changing modes updates picking even if the cached map stays the same. The graphical view retains its original image placement. The era tint and fog mask stay on the base grid in both modes. Flutter applies the tint before projection and keeps its 650 ms transition. It draws adjacent terrain regions separately in board order so their shared edges retain the original shading. At the top and left edges, the first terrain region includes five world units of antialiasing margin. This covers a logical pixel at the minimum 20% zoom. The mask still covers the outer perimeter when every hex is visible and fog is enabled.

Flutter computes territory contours in unprojected coordinates and projects the resulting paint strokes. This preserves the archived turns of the outline and keeps the bounds used for culling in sync with the path. Flutter preserves fractional texture bounds when cropping the fog mask and projects the territory mask before softening its edges. The [camera comparisons](m2-visuals.md#camera-zoom-and-display-density) cover nine zoom settings and three display densities. Flutter uses physical pixels for blur and sprite sampling. Camera zoom alone controls marker size and border emphasis.

The [unit shadow cache](../../clients/aonw_flutter/lib/game/map/map_sprite_shadow.dart) records the three original operations so they render directly at the current scale. Status badges keep the original anchor and the larger touch target. Objectives, artifacts and cities share [tile order](../../clients/aonw_flutter/lib/game/map/tile_marker_stack.dart) below units. A city can overlap an objective on a different row at low zoom, so painting a whole category at once would hide the wrong marker.

The [marker tests](../../clients/aonw_flutter/test/game/map_marker_parity_test.dart) cover 43 terrain and resource icon mappings. Ten 160 × 96 RGBA renders matched the archive pixel for pixel on the same Mac with reduced motion enabled. They cover selection, movement, blocked movement, attack, city founding, worker activity, trade, a worked hex, inspection and expansion.

Units again show health bars, status icons and an artifact marker that scale with zoom. [City labels](../../clients/aonw_flutter/test/game/city_marker_label_test.dart) show the city name. Only the owner sees the population. A 62 × 4 health bar lifts the label and its hit area by 10 pixels when the public base health is known.

The [visual comparison](m2-visuals.md) covers the city draw order, objective and artifact badges, animated fog, inspection, combat feedback and the discovery dialog. Run `make test-reference-m2` to check the reference frames.

### Selecting a hex and reading unit orders

A bare terrain selection gets the gold outline. A selected unit or city uses its own marker. Inspection, target previews and movement paths remain separate. [Unit markers](../../clients/aonw_flutter/test/game/unit_map_layer_test.dart) follow board row and column order so the lower unit's health bar and status stay visible when two ranks overlap.

The [opening toolbar](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_selection_gameplay_test.dart) contains Move, Attack, Skip and Fortify. A unit eligible to attack can enter attack mode with zero targets. The counter reports distinct legal target hexes, including cities. Tapping Move again exits targeting before a destination is chosen. The context card opens Description and Terrain. Compact layouts and standalone controls retain access to inspection.

[Mouse and touch](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_screen_move_tap_test.dart) share the same command path. The first tap previews a route. Tapping the same destination again confirms a ready preview for the same unit and revision. A different destination replaces the preview. Pending taps cannot submit another command. After a rejection the player must preview again. The confirmation button remains available. The rest of the movement pill passes taps through to the board. The worker palette still captures its own input.

[Tapping the active unit](../../clients/aonw_flutter/test/features/map/application/map_unit_tap_test.dart) cancels a movement preview and keeps the unit selected. Tapping again selects the terrain. A remembered enemy city cannot trigger an attack while hidden. The player can plan into fog without opening a terrain card for an undiscovered hex. The stack picker and long-press inspection remain available.

The warrior card reads movement and effective health from [unit action options](../multiplayer-protocol.md#unit-action-options) for the selected owner, unit and session stamp. If that query is unavailable, the card can use health disclosed by the visible unit. Flutter never guesses full health.

The map uses the engine's resource visibility unlocks for authored deposits and the recipient's fog projection for generated deposits. A handoff or stale catalog hides authored strategic icons until the matching research data arrives. This can temporarily hide otherwise visible strategic deposits if the query is unavailable. The resource display preference still controls the entire icon layer.

## A1. Active unit orders in the HUD

Flutter now chooses which order to show when several activities coexist. The [Rust query](../../engine/crates/aonw_engine/src/unit_action_options.rs) checks general cancellation, worker job cancellation and worker assignment cancellation independently. Client API 49 and server host API 13 replace the single `activeOrder` field with separate rejection codes for the two worker commands. [ADR 0015](../adr/0015-unit-order-priority.md) explains the contract change. See [active unit orders](active-unit-orders.md) for cancellation and movement details.

The [Flutter priority rule](../../clients/aonw_flutter/lib/features/unit_actions/read_model/active_unit_orders.dart) combines those results with the selected player's view of the unit at the same revision. The first matching activity supplies the [toolbar button](../../clients/aonw_flutter/lib/features/unit_actions/presentation/active_unit_order_toolbar.dart).

1. A pending action for the selected unit, such as choosing an attack target or a merchant destination.
2. A city founding draft or an ongoing founding order.
3. Automatic exploration by a scout or automatic work by a worker.
4. A worker's current job, then its assignment.
5. Artifact excavation.
6. Fortification, shown as healing when the fortified unit is injured.

Imported units can carry work outside their usual role. Those activities retain their own cancellation commands after the standard choices. Queued movement, reversible turn skips and saved trade routes keep their ordinary controls.

A blocked primary action stays visible and disabled. For example, when a worker has both a job and an assignment, a blocked job cancellation cannot end the assignment or clear all orders. The [priority tests](../../clients/aonw_flutter/test/features/unit_actions/read_model/active_unit_orders_test.dart) cover overlapping activities. The [callback tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_active_order_callback_test.dart) check that a double tap sends one command and a stale control sends none after a selection change or reload.

### Caption comparison

**72 of 72 captions matched the archive exactly.** The comparison checked 12 generated Flutter strings per language against the corresponding `selectionAction…` entries in the archived `lib/l10n/app_*.arb` files for Dutch, English, French, German, Polish and Spanish.

| Controls | Captions checked per language |
|---|---:|
| General cancellation, also used for city founding | 1 |
| Cancel attack, worker construction, trade route selection, merchant travel or troop merge | 5 |
| End a worker assignment | 1 |
| Stop automatic exploration, automatic work or excavation | 3 |
| Stop healing or fortifying | 2 |

The [caption tests](../../clients/aonw_flutter/test/features/unit_actions/presentation/active_unit_order_caption_cases.dart) measure these labels at 100% and 200% in each language with the packaged Cinzel font. All 144 combinations fit their button. At normal scale the full Polish translation of “End work” extends into the trailing padding, as it does in the archived chip.

### Visual reference

![Five Polish controls rendered by the archived client](../../clients/aonw_flutter/test/features/unit_actions/presentation/goldens/archived_active_orders_pl.png)

The [reference test](../../clients/aonw_flutter/test/features/unit_actions/presentation/active_unit_order_layout_cases.dart) uses a 400 × 480 image from the archived `SelectionCommandChip` at `c6473641`. Its five rows show cancellation, stopping healing, cancelling construction, ending an assignment and disabled construction cancellation. Both clients rendered each control centered in a 400 × 96 row on `#0A0A0F` with the same fonts, Polish locale, 1× pixel ratio and 100% text scaling. All 192,000 pixels matched on macOS ARM64. The reference PNG has SHA-256 `5eb2033f7386c3585ee2001e36d6e6dcfb5892845f0a6366d2023d286d0cb6c5`.

The [toolbar screenshots](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_active_order_toolbar_golden_test.dart) separately check the current client at 200% on phone, landscape and desktop layouts. The comparison above covers the five isolated controls. The [full HUD captures](m2-visuals.md#matched-hud-on-all-five-maps) include a selected warrior in movement mode. Long-press descriptions and physical device rendering still need independent comparisons.

## Selecting a city by its label

Players can tap the name above a city even when it overlaps a neighboring hex. In normal selection mode the name opens the city, including when a garrison occupies it. While choosing an order target, Flutter directs the tap to the city's hex. An open map palette takes precedence over the label.

The [label geometry tests](../../clients/aonw_flutter/test/game/city_marker_label_test.dart) cover name width, rounded corners, zoom, drawing order and viewport clipping. The [input test](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_city_label_input_test.dart) checks city selection in two camera modes, rejection of a stale identifier and merchant route selection.

<a id="changing-production"></a>

## Changing production

The [confirmation dialog](../../clients/aonw_flutter/lib/features/production/presentation/production_change_dialog.dart) opens when the player switches a city's production target after investing production or reserving resources. The [engine](../../engine/crates/aonw_engine/src/production/commands.rs) carries existing progress over to the new target. Flutter uses the options and player balances provided by Rust to show the resources released, the new reservation and the remaining stock.

The catalog stays visible under the [confirmation transition](m2-visuals.md#production-changes). While the dialog fades out it still blocks catalog input.

The archived client ignored a second selection of the same unit. Players can now choose a different supply option for that unit and confirm the revised reservation. Selecting the identical option has no effect. Rushing production and setting a specialization remain separate actions.

- The [map test](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_production_change_test.dart) checks dismissal by button, Escape and gamepad. The catalog stays open. Only confirmation sends the command.
- The [supply option tests](../../clients/aonw_flutter/test/features/production/presentation/production_change_preview_test.dart) cover stock calculations, duplicate confirmation and invalidating a choice when its underlying data changes.
- The [dialog test](../../clients/aonw_flutter/test/features/production/presentation/production_change_dialog_test.dart) covers six languages, both screen orientations and 200% text scaling.

## Resource and combat dialogs

The [popup comparisons](m2-visuals.md#resource-and-combat-popups) cover the top resource strip, victory panel and combat preview. Selecting resources shows a compact summary of shortages, balances, sources and production reservations. The economy button opens the full inventory with trade agreements and known partners. A resource requirement in the production catalog still opens the inventory directly.

Flutter chooses the layout, localized text, status colors and dismissal controls. Rust supplies the visible inventory, current health and forecast ranges and validates the eventual command. Inspecting a forecast or changing the city conquest choice leaves the attack uncommitted.

## Verification

The 18 December A1 run on macOS ARM64 passed 930 Rust tests, 182 engine SDK tests and 3,287 Flutter tests. The server checks passed 45 native package tests, 118 server tests and 64 integration tests against an isolated PostgreSQL database. The live Serverpod journey also passed. The start suite reached the first founding order from the menu on all five maps. These suites overlap and their counts should be read separately.

The [performance review](../performance-benchmarks.md#unit-order-priority-review-2026-12-18) covers 300 workloads. Both runs agreed on the stable metrics. The workloads exclude the selected-unit action query, so they cannot establish its latency.

- `make test-reference-start` compares the maps with the pinned revision in the adjacent `aonw` directory and runs archive tests in a temporary copy. Set `AONW_REFERENCE_REPO` to use a different location.
- `make test-start` covers native map loading, markers, city labels and the path from the main menu to the first order. It runs without the archive.
- `make flutter-client-check` also checks expedition setup screenshots, Flame scenes, replays, static analysis and architectural boundaries.
- `make generated-code-check` checks generated files, including all six localizations.

## Opening counters and player placement

The [paired HUD captures](m2-visuals.md#matched-hud-on-all-five-maps) use the same camera and recipient view in both clients. On a 390 × 844 phone without insets, the settings button begins at (8, 86), help at (8, 148) and objectives at (8, 196). The active portrait is centered at (358, 108) and the first opponent at (358, 171). The [player rail](../../clients/aonw_flutter/test/features/players/presentation/player_rail_layout_test.dart) respects safe areas, leaves room for touch targets and steps aside while diplomacy is open.

The [landscape and later-turn comparisons](m2-visuals.md#larger-screens-and-later-turns) cover turns 5 and 15 on Starter and Dravonia. Flutter presents the leading player's control percentage and the match threshold on landscape screens. Income uses the archived green and red arrows. A pending action can expand the selection details temporarily. Once the action resolves, the panel returns to its default state unless the player expanded it explicitly.

When the strip overflows, Flutter paints its leading edge 64 logical pixels from the safe area and accepts touches from 84 pixels onward. The menu sits above the strip until a panel opens. The [later captures](m2-visuals.md#larger-screens-and-later-turns) include the complete attack badge. The [ruins comparison](m2-visuals.md#visible-ruins-and-hidden-city-centers) separates a difference in disclosed control from marker rendering.

On live local maps with several opponents, consecutive rival portraits sit 42 logical pixels apart. Single rivals, enlarged text and accessible navigation retain larger touch targets. The menu cross, help symbol, badge borders and separators are drawn by Flutter.

The [gear panel](m2-visuals.md#quick-options) groups the view selector, grid, elevation walls, map details, camera, animations and automation. View changes affect the current session. The other switches share the full settings screen's preference store. Scroll down for full settings, diplomacy and local saves. Selecting a rival still opens diplomacy directly. Online games and replays never offer a local save. Embedded maps without the full menu keep their standalone controls.

With a gamepad, press the left stick to focus the menu, move down to the gear and press A. B dismisses the panel without clearing the selected unit. Escape, system Back and a tap outside the panel also dismiss it. The [gamepad tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_hud_gamepad_test.dart) check that a preference change leaves the turn and selection intact.

The [popup captures](m2-popups.md#help-and-objectives) compare the menu, movement and automation cards, and active goals. On short screens the objectives panel opens below the horizontal row of map actions so the close button remains reachable.

The [help menu](../../clients/aonw_flutter/lib/features/onboarding/presentation/map_hint_menu.dart) counts a minimized tutorial, the current map instruction and minimized research or diplomacy notices. At the opening, the two entries are the minimized tutorial and movement. A completed or disabled tutorial no longer contributes to the badge. The tutorial and automatic turn shortcuts are always available. Restoring a notice uses its existing local inbox. Only the explicit automation toggle changes the setting.

The [map instruction](../../clients/aonw_flutter/lib/features/onboarding/presentation/map_hint_mode.dart) follows the active selection. A combat preview takes priority over movement even when the player selected the enemy directly. Worked hexes and expansion have separate instructions, as do trade routes and one-way travel. The worker hint appears only when the toolbar can offer improvements for the selected worker at the current revision.

Flutter selects up to three [active goals](../../clients/aonw_flutter/lib/features/objectives/read_model/active_objectives.dart) from the current recipient view. Urgent strategic goals come first. Score and domination pressure can replace the count with a short label. Authored objectives and their rewards remain separate. The client counts improvements visible on controlled hexes because historical builder IDs are unavailable. It checks actor and snapshot identity before using research options. Without matching options or evidence of research, it suggests choosing a technology only on turn one. These suggestions change neither victory rules nor command availability.

## Diplomacy, research and match results

- [Diplomacy](diplomacy-field-map.md) distinguishes first contact, requests and passive events. Dismissing an encounter or minimizing a request stays local to the recipient. The explicit reply controls use existing engine commands.
- [Technology details](research-recommendations.md#inspecting-a-technology) open from recommendations, the catalog and the tree. Closing a nested unlock restores focus to its entry. Only the research action can start work.
- [Match results](match-outcome.md) display the winner, condition and standings from the terminal projection. The same menu action handles touch, keyboard and gamepad.
- [Visual comparisons](m2-visuals.md#diplomacy-and-match-results) distinguish exact full frames from checks of selected regions. Run `make test-reference-m2` to include the archived client.

## Remaining work

The [migration plan](migration-plan.md) tracks supply verification and the remaining map checks. Compare long rosters, turns beyond 15 and non-score victory conditions against the pinned client. Run the [device checks](m2-visuals.md#device-checks) for edge shading at fractional zoom, scrolled options and long technology descriptions. Keep the current localized titles. The [city health bar](city-field-map.md#city-health) is restored. The [capital marker](m2-visuals.md#city-markers) uses known founding order in new worlds. The [inspection comparison](m2-visuals.md#reference-frames) now covers four animated frames and reduced motion.

## City founding

The confirmation row uses the archived flag and cancel controls. There is
no second confirmation dialog. At the standard text size the pair occupies
216 and 136 logical pixels with an eight-pixel gap. Narrow layouts and larger
text keep the count and icons visible and expose full labels through tooltips.

The [desktop dock](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/decision_dock_founding_desktop.png)
is a single-field widget fixture. Packaged maps require two fields. A separate
comparison of the paired controls used Polish labels, Cinzel and Lato at
400 × 96 pixels. The empty, partial, ready and locked states matched the archive
pixel for pixel. This comparison covers only the controls. The Flutter detail
panel also exposes coordinate chips for choosing fields.
