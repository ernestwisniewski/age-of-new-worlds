# M2 visual comparisons

The reference for these comparisons is the archived `aonw` renderer at `c6473641`. Both projects ran Flutter 3.44.2. The latest paired board captures are from macOS ARM64 on 19 December 2026. Rust determines visibility, ownership, founding history, accepted movement and combat results. Flutter decides how to present these facts and handle input. The [recipient queries](../multiplayer-protocol.md#research-options) require client API 53 and native server host API 17 together.

## Matched HUD on all five maps

Each pair starts with a fresh native Single Player game. The [Flutter capture](../../clients/aonw_flutter/test/reference/m2_hud_capture.dart) goes through the menu and records the recipient’s turn-one view, camera, selected warrior and movement mode. The [archive fixture](../../tool/reference/capture_m2_hud_test.dart.template) gives the same visible units, artifacts, roster, terrain, fog and camera to the original `GameRenderer` and `GameHud`. Both sides use English, tile mode, a 390 × 844 viewport at pixel ratio 1 and the packaged fonts. The current client enables reduced motion before loading the session and checks that every unit is on its first idle frame. Both clients skip the tutorial. The archive waits four seconds for the highlight to finish.

Both sides use the warrior's health from the recipient query. The archive map now includes generated deposits reported by the fog projection. This adds sheep to Starter and deer to Terenos. The original HUD comparison omitted those deposits. The updated images use the same known resources on both sides. The packaged maps and archive checkout are unchanged.

The projection contains no hidden opponents’ units. The archived local conquest detector would interpret their absence as elimination, so only the disposable archive fixture disables that condition. Live victory rules and Rust remain unchanged. The test checks the camera center and zoom, selected unit, movement mode, turn, gold and income, science, stability, strategic resources, victory percentage, the contents of the minimized hint list and the position and text of both counters. The current capture checks the six resource controls, a minimum touch height of 44 logical pixels, the hidden resource types and the warrior card showing 3/3 movement and 10/10 HP. Each 48 × 48 command begins at y = 664. Move, Attack, Skip and Fortify begin at x = 81, 143, 205 and 261 respectively.

### Menu and terrain results

On 19 December 2026 the full-frame comparison found 5,904 changed pixels across five frames, down from 89,162 at `c39a8582`. This is a 93.4% reduction. Each frame has 329,160 pixels. A change to a single channel counts as a difference. The menu crop covers 71 × 35 pixels at (10, 10).

| Map | Previous full frame | Updated full frame | Mean channel difference out of 255 | Menu pixels changed |
|---|---:|---:|---:|---:|
| Starter | 12,677 | 888 | 0.0008 | 0 |
| Dravonia | 19,764 | 1,398 | 0.0027 | 0 |
| Myranth | 20,839 | 1,266 | 0.0020 | 0 |
| Terenos | 14,122 | 1,110 | 0.0019 | 0 |
| Verdantia | 21,760 | 1,242 | 0.0019 | 0 |

The side menu check included the help symbol, separators and both counters. In the 47 × 312 crop at (8, 86), only Dravonia and Terenos differed, by nine and two pixels respectively. The reference script also reports the adjacent column, the full roster and the map area freed by moving the extra controls into the gear panel.

### Quick options

The gear opens a scrollable panel at (60, 86) on Starter. The 286 × 560 panel leaves the action deck visible. The client keeps its translated labels, separate animation settings and close button. The [widget tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_quick_options_test.dart) cover all six locales with 200% text in portrait and landscape. The Dravonia session checks switching to graphic mode without losing the warrior or ending the turn.

Run the paired HUD capture to generate `options_archive.png` and `options_current.png` in `AONW_HUD_OUTPUT` alongside the five HUD pairs. Compare the position and size separately from the wording.

### Previous HUD images and measurements

The embedded HUD screenshots and crop tables below record the baseline at `c39a8582`. See [menu and terrain results](#menu-and-terrain-results) for the updated measurements.

The table counts a pixel as changed if any channel differs. The last three columns give the mean absolute difference per RGBA channel out of 255. The top 64 and bottom 200 rows include terrain between controls. These measurements describe the differences and do not enforce a tolerance.

| Map | Archived `aonw` | Current Flutter | Changed / 329,160 | Full | Top | Bottom |
|---|---|---|---:|---:|---:|---:|
| Starter | ![Archived Starter HUD](m2/hud_starter_archive.png) | ![Current Starter HUD](m2/hud_starter_current.png) | 12,677 | 1.8664 | 1.2387 | 0.0000 |
| Dravonia | ![Archived Dravonia HUD](m2/hud_dravonia_archive.png) | ![Current Dravonia HUD](m2/hud_dravonia_current.png) | 19,764 | 1.8777 | 1.2484 | 0.0242 |
| Myranth | ![Archived Myranth HUD](m2/hud_myranth_archive.png) | ![Current Myranth HUD](m2/hud_myranth_current.png) | 20,839 | 1.8286 | 1.2387 | 0.0596 |
| Terenos | ![Archived Terenos HUD](m2/hud_terenos_archive.png) | ![Current Terenos HUD](m2/hud_terenos_current.png) | 14,122 | 1.1178 | 1.2385 | 0.0013 |
| Verdantia | ![Archived Verdantia HUD](m2/hud_verdantia_archive.png) | ![Current Verdantia HUD](m2/hud_verdantia_current.png) | 21,760 | 2.0580 | 1.2387 | 0.0619 |

The following crops include any visible map behind the controls. Counts use the same per-pixel comparison. Coordinates are measured from the top left.

| Map | Resources, 270 × 40 at (110, 8) | Players, 48 × 107 at (334, 84) | Help, 18 × 18 at (37, 145) | Goals, 18 × 18 at (37, 193) |
|---|---:|---:|---:|---:|
| Starter | 0 / 10,800 | 0 / 5,136 | 14 / 324 | 13 / 324 |
| Dravonia | 92 / 10,800 | 18 / 5,136 | 14 / 324 | 13 / 324 |
| Myranth | 0 / 10,800 | 19 / 5,136 | 14 / 324 | 14 / 324 |
| Terenos | 3 / 10,800 | 5 / 5,136 | 14 / 324 | 13 / 324 |
| Verdantia | 0 / 10,800 | 6 / 5,136 | 14 / 324 | 13 / 324 |

Each opening shows two hints and three active goals. The archive confirms the hints are the dismissed tutorial and movement mode. The automatic turn shortcut stays available without adding to this count. The [interface notes](m2-interface.md#opening-counters-and-player-placement) explain how the current recipient view drives later counts and which facts are unavailable.

The next table lists the number of differing pixels and the mean channel difference in parentheses. The selection crop includes the warrior, nearby terrain and any overlapping markers. The command crop includes the gaps between buttons.

| Map | Selection, 130 × 87 at (130, 370) | Commands, 228 × 48 at (81, 664) | Unit card, 316 × 58 at (37, 720) | Turn action, 186 × 48 at (102, 786) |
|---|---:|---:|---:|---:|
| Starter | 593 (0.0145) | 0 (0.0000) | 2 (0.0000) | 5 (0.0003) |
| Dravonia | 955 (0.1031) | 136 (0.0141) | 239 (0.0063) | 63 (0.0028) |
| Myranth | 1,061 (0.0837) | 338 (0.0556) | 488 (0.0159) | 111 (0.0047) |
| Terenos | 557 (0.0404) | 14 (0.0021) | 2 (0.0000) | 5 (0.0003) |
| Verdantia | 907 (0.0605) | 336 (0.0391) | 462 (0.0174) | 116 (0.0045) |

On Starter all 10,944 pixels in the command strip matched. Only seven of the bottom 78,000 pixels differed, each by one channel level. The mean rounds to 0.0000. On Terenos the lower settler's status now appears above the warrior sprite. The [map and toolbar notes](m2-interface.md#selecting-a-hex-and-reading-unit-orders) explain the selection, resource and targeting rules.

The baseline shows the standalone diplomacy, save and map view controls. The live client now groups these actions under the gear. The [Starter board comparison](#matched-starter-scenes) isolates the map from the HUD.

## Opening boards

All five maps opened through Single Player with a native Rust session. These are first-turn widget captures at 390 × 844 logical pixels, pixel ratio 1, with English defaults and the warrior selected. The capture loaded Cinzel, Lato, Material Icons and the unit and resource atlases before taking each frame. Open a screenshot for the full-size view.

| Starter | Dravonia | Myranth | Terenos | Verdantia |
|---|---|---|---|---|
| ![Starter with an artifact and a ruin](m2/starter_phone.png) | ![Dravonia by the river](m2/dravonia_phone.png) | ![Myranth with a settler to the west](m2/myranth_phone.png) | ![Terenos near the coast](m2/terenos_phone.png) | ![Verdantia north of the mountains](m2/verdantia_phone.png) |

The [map audit](m2-interface.md#maps-and-markers) compares all 2,624 hexes and 11 objectives. Dravonia, Terenos and Verdantia retain the archived JPEG pages and destinations. Myranth uses repacked pages with the original samples at all 475 hexes. Starter uses a generated texture because the archive shipped no JPEG for it.

These five opening captures predate the latest tile alignment changes. The [Starter scene tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/flame_static_map_golden_test.dart) separately cover the tile and graphic views, loaded artwork, unit stacking and the cinematic camera.

## Matched Starter scenes

The updated renderer samples fractional fog texture bounds, projects the territory mask before softening its edges and paints the city tint above resource art. The embedded screenshots in this section show the previous baseline. The table compares both runs.

The [shared fixture](../../clients/aonw_flutter/test/support/m2_board_fixture.dart) gives both renderers the same turn-one situation on the 7 × 7 Starter map. Warsaw occupies (2, 2), has population 4 and 9 of 16 HP, and controls three tiles. The warrior stands at (4, 3). The camera centers on (330, 242) at one physical pixel per logical pixel. Both clients load Cinzel, Lato and Material Icons.

| Scene | Archived `aonw` | Current Flutter client |
|---|---|---|
| Fully visible, 720 × 540 at 1× | ![Archived visible board](m2/board_visible_archive.png) | ![Current visible board](m2/board_visible_current.png) |
| Nine visible tiles inside 25 explored tiles, 720 × 540 at 1× | ![Archived fog](m2/board_fog_archive.png) | ![Current fog](m2/board_fog_current.png) |
| English Mining discovery, 1280 × 720 at 2× | ![Archived discovery over Starter](m2/board_discovery_archive.png) | ![Current discovery over Starter](m2/board_discovery_current.png) |

These frames cover the entire Flame viewport. The discovery scene uses each game's real modal. The [five opening pairs](#matched-hud-on-all-five-maps) include the HUD. The setup menus still need a separate comparison. Both clients consume the same authored map and a controlled view of the game. A separate native test exercises city founding, handoff, saves and replay.

| Region | Previous changes | Updated changes | Updated mean per channel out of 255 |
|---|---:|---:|---:|
| Fully visible | 4,943 | 436 / 388,800 | 0.0003 |
| Fog | 4,338 | 385 / 388,800 | 0.0003 |
| Mining with board | 9,825 | 116 / 921,600 | 0.0000 |
| Opaque Mining interior, 500 × 210 at (390, 256) | 0 | 0 / 105,000 | 0 |

The [comparison](../../clients/aonw_flutter/test/game/m2_board_test.dart) requires exact dimensions and an exact match for the opaque interior. Full-frame differences are diagnostic. Even a single channel changing by one counts as a changed pixel. The discovery mean rounds to 0.0000 even though 116 pixels differ.

The renderer preserves shading at shared edges, applies the era gradient on the base grid and keeps the fog perimeter when the whole map is revealed. Tile picking still follows the raised surface.

## Diplomacy and match results

The [diplomacy comparison](../../tool/reference/capture_m2_diplomacy_test.dart.template) renders the original widgets for the same player, accent color and incoming action. At 390 × 844 all 1,071 opaque player-color pixels in the emblem masks and 17,360 button interior pixels matched. The test covers these regions only. The new dialogs retain the turn and the additional request details, which increase their height.

| Scenario | Archived `aonw` | Current Flutter | Additional height |
|---|---|---|---:|
| First contact with Germany, Polish | ![Archived contact](m2/diplomacy_contact_archive.png) | ![Contact](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_event_contact.png) | 40 px |
| Truce proposal, Polish | ![Archived proposal](m2/diplomacy_proposal_archive.png) | ![Proposal](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_notice_phone.png) | 40 px |
| Request to avoid escalation, English | ![Archived dispatch](m2/diplomacy_message_archive.png) | ![Dispatch](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_notice_message.png) | 70 px |

The [outcome comparison](../../tool/reference/capture_m2_outcome_test.dart.template) renders three complete score results at normal text scale. All 2,411,592 pixels matched across the [Polish victory](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_phone.png) at 390 × 844, [German defeat](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_tablet.png) at 1024 × 768 and [English draw](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_desktop.png) at 1440 × 900. The [large text fixture](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_large_text.png) checks the current client separately.

## Technology details

The [archived Agriculture panel](../../tool/reference/capture_m2_technology_test.dart.template) and [current details](../../clients/aonw_flutter/test/features/research/presentation/technology_details_test.dart) share a controlled layout fixture with Farm and River Farm, 3 of 12 science, three turns remaining, no passive effects and no boost. Each heading and diamond matched all 4,312 pixels. Each era caption matched all 2,926 pixels. The body covers the description, progress, science icon, requirements, unlocks and empty effect and boost rows.

| Screen | Archived `aonw` | Current Flutter | Changed pixels in the artwork area | Changed pixels in the body |
|---|---|---|---:|---:|
| Polish, 390 × 844 | ![Archived Polish Agriculture](m2/technology_pl_archive.png) | ![Polish Agriculture](../../clients/aonw_flutter/test/features/research/presentation/goldens/technology_details_pl.png) | 0 / 3,136 | 0 / 144,664 |
| English, 980 × 740 | ![Archived English Agriculture](m2/technology_en_archive.png) | ![English Agriculture](../../clients/aonw_flutter/test/features/research/presentation/goldens/technology_details_en.png) | 0 / 3,136 | 0 / 214,840 |

The explicit selection button and background remain outside the shared regions. A separate [native catalog test](research-recommendations.md#inspecting-a-technology) compares real descriptions, eras, effect lines and boost conditions in all six languages. Each group matched for all 54 technologies. The fixture shares the active boost flag with the archive. Of 324 localized titles, 69 differ in casing or wording. The current client keeps its revised glossary. These text checks do not compare the layout of all 324 panels.

## Reference frames

The archived and current renderers independently matched the following fixtures on the same host.

| Element | Samples | Result |
|---|---|---|
| [Objective badges](../../clients/aonw_flutter/test/game/goldens/archived_objective_markers.png) | Four site types at 0, 350 and 1,050 ms, including contested, held and completed sites | All 12 frames matched. Hidden sites have no marker. Remembered sites reveal no current control. |
| [Artifact badges](../../clients/aonw_flutter/test/game/artifact_marker_parity_test.dart) | Eight types, selected and unselected, four quarter-cycle samples | All 64 raw RGBA frames matched on both platforms. A visible unit shifts the badge away from its sprite. |
| [Inspection](../../clients/aonw_flutter/test/game/goldens/archived_inspection.png) | Cursor and touch at 0, 350, 750 and 1,100 ms plus reduced motion | All five frames matched. The magnifier varies from 24 to 26 pixels before projection and remains at 24 with reduced motion. |
| [Fog](../../clients/aonw_flutter/test/game/goldens/archived_fog.png) | The same hidden, discovered and visible cells at 0 and 1,250 ms | Both frames matched. A separate test checks mask reuse, panning, size limits and invalidation on a visibility change. |
| [City health](../../clients/aonw_flutter/test/game/goldens/archived_city_health.png) | Unset, 12, 8, 4, 0 and 20 HP against a public base of 16 | All six bar crops matched on macOS ARM64. The client also checks unknown rulesets, ownership changes and label input. |
| Mining discovery | [Polish phone](../../clients/aonw_flutter/test/features/research/presentation/goldens/archived_research_discovery_pl.png), [German tablet](../../clients/aonw_flutter/test/features/research/presentation/goldens/archived_research_discovery_de.png), [English desktop](../../clients/aonw_flutter/test/features/research/presentation/goldens/archived_research_discovery_en.png) | All 2,411,592 pixels matched at 100% text size without extra unlock details. |

The discovery dialog fades over 150 ms. Flutter keeps keyboard, gamepad and touch dismissal, large text, reduced motion and the newer unlock details. The [dialog tests](../../clients/aonw_flutter/test/features/research/presentation/research_discovery_overlay_test.dart) exercise those paths separately. A match for the basic Mining dialog cannot establish parity for every popup.

### Production changes

The [confirmation dialog](m2-interface.md#changing-production) keeps the catalog visible behind a transparent input barrier. It fades in and out over 150 ms. Reduced motion removes the delay. A second confirmation during dismissal cannot issue a second command.

On macOS ARM64 we compared the compact dialog with the archived production modal. The scenario released three units of aluminum and reserved two units of oil from a stock of seven. With identical warning and resource strings the Polish phone, German tablet and English desktop frames matched across 2,411,592 pixels. The shipped warning explains the current engine rule that invested production carries over to the new target. This isolated comparison measures layout and styling. The regular tests use the current game text.

### Resource and combat popups

[Resource details](../../clients/aonw_flutter/lib/features/resources/presentation/resource_breakdown.dart) share a framed surface across gold, science, stability, turn and victory. Portrait screens narrower than 520 logical pixels use a bottom sheet capped at 72% of the viewport height. Other layouts use a panel up to 330 × 380. The [resource tests](../../clients/aonw_flutter/test/features/resources/presentation/resource_breakdown_test.dart) exercise the details separately from the newer strategic inventory and trading controls.

The [combat preview](../../clients/aonw_flutter/lib/features/combat/presentation/combat_preview_dialog.dart) restores the framed heading, separators, health rings and stat rows. The dialog grows to 680 logical pixels wide. The rings use disclosed current health. The forecast shows damage ranges supplied by the engine. A precise outcome requires combat resolution. The city capture decision and attack confirmation remain separate.

Current client snapshots cover [phone resources](../../clients/aonw_flutter/test/features/resources/presentation/goldens/resources_phone.png), [desktop victory](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/victory_guidance_desktop.png) and [Polish combat at 200% text](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/attack_preview_landscape_pl_200.png). They guard against regressions within the client. A paired full-screen run with the archive is still needed for these dialogs.

## Animation and input

- [Selection](../../clients/aonw_flutter/test/game/map_selection_pulse_test.dart) highlights cities of the selected empire. Draw order follows the board, and a label tap resolves the topmost painted city. The same 50 ms timer drives visible indicators and fog between orders. Running Flame frames advance unit and city pulses only once. Deactivating the viewport or enabling reduced motion stops the timer.
- [Fog rendering](../../clients/aonw_flutter/lib/game/map/fog_shader.dart) samples the mask in board coordinates before the vertical projection. The texture covers the viewport with a panning margin and is bounded to 2,048 × 2,048 pixels. Blurred paths remain available when the shader cannot load.
- [Combat camera](../../clients/aonw_flutter/test/game/map_combat_camera_test.dart) tests sample the archived horizontal displacement every 35 ms through 280 ms. Picking, pan and zoom use the displaced view. Skipping the effect clears the offset without discarding player input.
- [Damage labels](../../clients/aonw_flutter/test/game/map_combat_feedback_test.dart) follow the archived rise and fade at seven sample times. [March direction](../../clients/aonw_flutter/test/game/map_unit_march_test.dart) follows the traversed segments even when one frame crosses several steps.

## City markers

A separate comparison used six populations and four city styles. It covered 24 ordinary markers and 24 selected sprite and rim crops. Of 802,944 pixels, 802,526 matched exactly. The largest channel difference was 1 out of 255.

The original Linux comparison omitted health bars and excluded the nameplate from the selected crops. The follow-up on Apple Silicon compared six nameplate and health bar crops with the original city renderer. All 28,800 pixels matched. The [health rule](city-field-map.md#city-health) uses the base value for the exact ruleset.

![Six city labels with full, partial, depleted and capped health](m2/city_health.png)

The [Flutter mapper](../../clients/aonw_flutter/lib/features/map/infrastructure/city_projection_mapper.dart) marks the first known surviving city for each founder. It uses the current owner only if the historical founder is absent. A captured capital retains its star under its new owner's colors. A city with an earlier founding position can displace the current marker on discovery. Entity IDs and the private cohesion rules have no role in this decision. [Older saves](../engine-persistence.md#city-founding-history) lack the order and show no stars.

The [capital comparison](../../clients/aonw_flutter/test/game/city_capital_marker_test.dart) checks the star, ellipsis, population badge, selection and raised health bar together. The automated fixture uses the test font. A separate Cinzel and Lato comparison of the same four labels on macOS ARM64 matched all 17,408 pixels.

![Capital labels for Gdańsk and Constantinople at four health levels](m2/city_capitals.png)

## Reproduction

Run `make test-m2-visuals` for the focused client checks. With the archive in `../aonw`, run `make test-reference-m2` to include map data and the [archived renderers](../../tool/reference/check_m2_visuals_test.dart.template). Set `AONW_REFERENCE_REPO` for a different archive location. Add `PUB_GET_FLAGS=--offline` when the locked packages are already cached.

The reference command extracts the pinned commit into a temporary directory, exposes private discovery and diplomacy widgets there and omits the unused native build hook. The [board capture](../../tool/reference/check_m2_board.sh) and [HUD capture](../../tool/reference/check_m2_hud.sh) print their output paths. The original checkout stays untouched. To keep all comparison images and the five JSON snapshots, run the following command from the project root.

```sh
AONW_HUD_OUTPUT=/tmp/aonw-hud \
AONW_BOARD_OUTPUT=/tmp/aonw-boards \
AONW_DIPLOMACY_OUTPUT=/tmp/aonw-diplomacy \
AONW_TECHNOLOGY_OUTPUT=/tmp/aonw-technology \
make test-reference-m2 PUB_GET_FLAGS=--offline
```

The menu and terrain pass on macOS ARM64 passed 628 focused Flutter tests, the native catalog comparison, 18 archive checks and the Starter board comparison. Flutter analysis, formatting and architecture checks passed. The six localization catalogs, engine and protocol are unchanged. The full Flutter run has no confirmed final count for this pass.

### Previous validation at `c39a8582`

On macOS ARM64, 3,433 Flutter tests passed. The focused run covered 594 of those tests. The archive suite passed 17 visual checks, including two Agriculture cases, and one catalog comparison against the native client. Three archived Starter scenes and one current test produced the paired boards. One native client test and five archive tests produced the paired HUDs. Repeated captures reproduced the ten PNGs and five recipient snapshots byte for byte. The original HUD uses a system font for the menu cross. The fixture tries Zapf Dingbats on macOS and DejaVu Sans on Linux.

Flutter analysis, architecture and client dependency checks passed. Regenerating the six localizations produced no changes. The native run passed 941 Rust tests, 192 Dart SDK tests and 45 native server host tests. The server passed 124 non-integration tests and the generated client passed its protocol round trip. The PostgreSQL integration suite and live online journey were not repeated for this run. Deploy the client and host API changes together. Linux still needs a fresh visual run.

The archived fog shader and three discovery frames produced different pixels across platforms, but each current render matched its archive on the same host. The [platform selector](../../clients/aonw_flutter/test/support/archived_golden.dart) uses separate reference images for these four cases. For the other reviewed client renders the [Apple Silicon comparator](../../clients/aonw_flutter/test/flutter_test_config.dart) binds each exact PNG pair by SHA-256. A changed image invalidates its pair. The Starter scene checks on Apple Silicon now use this exact comparison instead of the earlier one-pixel allowance.
