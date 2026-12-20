# M2 visual comparisons

The reference for these comparisons is the archived `aonw` renderer at `c6473641`. Both projects ran Flutter 3.44.2. The latest paired board captures are from macOS ARM64 on 19 December 2026. Rust determines visibility, ownership, founding history, accepted movement and combat results. Flutter decides how to present these facts and handle input. The [recipient queries](../multiplayer-protocol.md#movement-and-attack-queries) require client API 54 and native server host API 18 together.

## Movement overlays

The [archive test](../../tool/reference/check_m2_routes_test.dart.template) runs the original `UnitMovePreview` with the same coordinates, road segments, turn boundaries and frame times as the Flutter goldens. Run `make test-reference-m2` with `AONW_REFERENCE_REPO` pointing to the pinned checkout. These counts compare the overlay on a solid background. They exclude terrain and HUD pixels.

| Fixture | Pixels | Different before | Different after |
| --- | ---: | ---: | ---: |
| Current and future turn markers | 154,000 | 444 | 0 |
| Queued route and partially traversed merchant route | 384,000 | 2,990 | 93 |
| Straight road and curved route, six frames each at 140 ms intervals | 652,800 | 291 | 291 |

The current turn boundary has a larger dot and halo. The traversed prefix ends at the unit’s position and uses a dim, round-ended stroke. Small differences remain around curves and the commander sprite. The client keeps its projection precision and packed atlas. It shows the selected route and hides it during attack targeting. The archive also dimmed other units’ routes. See [route presentation](route-presentation.md) for the engine inputs.

## Matched HUD on all five maps

Each opening pair starts with a fresh native Single Player game. The [Flutter capture](../../clients/aonw_flutter/test/reference/m2_hud_capture.dart) goes through the menu and records the recipient’s turn-one view, camera, selected warrior and movement mode. The [archive fixture](../../tool/reference/capture_m2_hud_test.dart.template) gives the same visible units, artifacts, roster, terrain, fog and camera to the original `GameRenderer` and `GameHud`. Both sides use English, tile mode, the packaged fonts and a pixel ratio of 1. The phone measures 390 × 844, the tablet 1024 × 768 and the desktop 1440 × 900. These are software-rendered viewports without safe-area insets. The current client enables reduced motion before loading the session and checks that every unit is on its first idle frame. Both clients skip the tutorial. The archive waits four seconds for the highlight to finish.

Both sides use the warrior's health from the recipient query. The archive map now includes generated deposits reported by the fog projection. This adds sheep to Starter and deer to Terenos. The original HUD comparison omitted those deposits. The updated images use the same known resources on both sides. The packaged maps and archive checkout are unchanged.

The projection contains no hidden opponents’ units. The archived local conquest detector would interpret their absence as elimination, so only the disposable archive fixture disables that condition. Live victory rules and Rust remain unchanged. The test checks the camera center and zoom, selected unit, movement mode, turn, gold and income, science, stability, strategic resources, victory percentage, the contents of the minimized hint list and the position and text of both counters. The opening capture checks the six resource controls, a minimum touch height of 44 logical pixels, the hidden resource types and the warrior card showing 3/3 movement and 10/10 HP. On the phone, each 48 × 48 command begins at y = 664. Move, Attack, Skip and Fortify begin at x = 81, 143, 205 and 261 respectively.

### Phone menu and terrain results

On 19 December 2026 the full-frame comparison found 1,050 changed pixels across five frames, down from 5,904 at `9a0177df` (82.2% fewer). Each frame contains 329,160 pixels. A change to a single channel counts as a difference. All five menu crops at (10, 10) matched across 71 × 35 pixels.

| Map | Previous full frame | Updated full frame | Mean channel difference out of 255 | Menu pixels changed |
|---|---:|---:|---:|---:|
| Starter | 888 | 17 | 0.0000 | 0 |
| Dravonia | 1,398 | 366 | 0.0011 | 0 |
| Myranth | 1,266 | 259 | 0.0002 | 0 |
| Terenos | 1,110 | 189 | 0.0002 | 0 |
| Verdantia | 1,242 | 219 | 0.0002 | 0 |

The 48 × 312 side rail at (8, 86) includes the help symbol, separators and both counters. Eleven pixels differed on Dravonia and two on Terenos. Both counter crops matched on all five maps. The capture also checks the adjacent column, the full roster and the area exposed by moving extra controls into the gear panel.

### Quick options

The gear opens a scrollable panel at (60, 86) on Starter. The 286 × 560 panel leaves the action deck visible. The client keeps its translated labels, separate animation settings and close button. The [widget tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_quick_options_test.dart) cover all six locales with 200% text in portrait and landscape. The Dravonia session checks switching to graphic mode without losing the warrior or ending the turn. The Myranth session toggles AI battery saving in both directions. Neither settings check changes the selected unit, stored map mode, session revision or turn.

| Archived quick options | Current quick options |
|---|---|
| ![Archived options](m2/options_archive.png) | ![Current options](m2/options_current.png) |

Compare panel bounds and control placement separately from the wording. The current captions and extra preferences are intentional.

### HUD images and measurements

The tables in this section describe the five phone openings.

The five phone openings match the previously checked-in PNGs in both clients. Two independent runs produced byte-identical current HUD images across all 27 cases. Opening AI seeds come from the menu and can change the state digest without changing the visible scene. Later turns use fixed seeds.

The table counts a pixel as changed if any channel differs. The last three columns give the mean absolute difference per RGBA channel out of 255. The top 64 and bottom 200 rows include terrain between controls. These measurements describe the differences and do not enforce a tolerance.

| Map | Archived `aonw` | Current Flutter | Changed / 329,160 | Full | Top | Bottom |
|---|---|---|---:|---:|---:|---:|
| Starter | ![Archived Starter HUD](m2/hud_starter_archive.png) | ![Current Starter HUD](m2/hud_starter_current.png) | 17 | 0.0000 | 0.0000 | 0.0000 |
| Dravonia | ![Archived Dravonia HUD](m2/hud_dravonia_archive.png) | ![Current Dravonia HUD](m2/hud_dravonia_current.png) | 366 | 0.0011 | 0.0000 | 0.0001 |
| Myranth | ![Archived Myranth HUD](m2/hud_myranth_archive.png) | ![Current Myranth HUD](m2/hud_myranth_current.png) | 259 | 0.0002 | 0.0000 | 0.0001 |
| Terenos | ![Archived Terenos HUD](m2/hud_terenos_archive.png) | ![Current Terenos HUD](m2/hud_terenos_current.png) | 189 | 0.0002 | 0.0000 | 0.0000 |
| Verdantia | ![Archived Verdantia HUD](m2/hud_verdantia_archive.png) | ![Current Verdantia HUD](m2/hud_verdantia_current.png) | 219 | 0.0002 | 0.0000 | 0.0001 |

The following crops include any visible map behind the controls. Counts use the same per-pixel comparison. Coordinates are measured from the top left.

| Map | Resources, 270 × 40 at (110, 8) | Players, 48 × 107 at (334, 84) | Help, 18 × 18 at (37, 145) | Goals, 18 × 18 at (37, 193) |
|---|---:|---:|---:|---:|
| Starter | 0 / 10,800 | 0 / 5,136 | 0 / 324 | 0 / 324 |
| Dravonia | 0 / 10,800 | 0 / 5,136 | 0 / 324 | 0 / 324 |
| Myranth | 0 / 10,800 | 0 / 5,136 | 0 / 324 | 0 / 324 |
| Terenos | 0 / 10,800 | 0 / 5,136 | 0 / 324 | 0 / 324 |
| Verdantia | 0 / 10,800 | 0 / 5,136 | 0 / 324 | 0 / 324 |

Each opening shows two hints and three active goals. The archive confirms the hints are the dismissed tutorial and movement mode. The automatic turn shortcut stays available without adding to this count. The [interface notes](m2-interface.md#opening-counters-and-player-placement) explain how the current recipient view drives later counts and which facts are unavailable.

The next table lists the number of differing pixels and the mean channel difference in parentheses. The selection crop includes the warrior, nearby terrain and any overlapping markers. The command crop includes the gaps between buttons.

| Map | Selection, 130 × 87 at (130, 370) | Commands, 228 × 48 at (81, 664) | Unit card, 316 × 58 at (37, 720) | Turn action, 186 × 48 at (102, 786) |
|---|---:|---:|---:|---:|
| Starter | 5 (0.0001) | 0 (0.0000) | 2 (0.0000) | 5 (0.0003) |
| Dravonia | 166 (0.0151) | 0 (0.0000) | 2 (0.0000) | 5 (0.0003) |
| Myranth | 80 (0.0023) | 0 (0.0000) | 2 (0.0000) | 5 (0.0003) |
| Terenos | 77 (0.0023) | 0 (0.0000) | 2 (0.0000) | 5 (0.0003) |
| Verdantia | 9 (0.0002) | 2 (0.0000) | 2 (0.0000) | 5 (0.0003) |

The command strip matched all 10,944 pixels on four maps. Two pixels differed on Verdantia. On Starter seven of the bottom 78,000 pixels differed. The [map and toolbar notes](m2-interface.md#selecting-a-hex-and-reading-unit-orders) explain the selection, resource and targeting rules.

The [Starter board comparison](#matched-starter-scenes) isolates the map from the HUD.

### Larger screens and later turns

Both clients use the normal 90-minute pace with a 180-turn limit, 47% control and a 12-turn hold. The previous archive setup used the default 60% threshold. For the comparison below the same corrected archive image is used on both sides of each arrow. The earlier Flutter captures share the new ones' camera, fog, units, roster and visible economy. Each number counts different pixels across the full viewport.

| Opening | Tablet before → after, 786,432 pixels | Desktop before → after, 1,296,000 pixels |
|---|---:|---:|
| Starter | 9,472 → 45 | 9,469 → 42 |
| Dravonia | 9,861 → 432 | 9,900 → 474 |
| Myranth | 9,748 → 321 | 9,764 → 337 |
| Terenos | 9,733 → 304 | 9,770 → 344 |
| Verdantia | 9,733 → 306 | 9,761 → 334 |

Across the ten landscape openings, 97,211 differences fell to 2,939 out of 10,412,160 pixels. The wide victory control now shows the leading share, player name and threshold, with the original truncation for long labels. Each 510 × 40 resource crop differs at 17 pixels with a mean channel difference of 0.0005 out of 255. Every menu, hints and objectives crop matches. The full roster differs by at most one pixel.

The [turn driver](../../clients/aonw_flutter/test/reference/m2_native_turns.dart) starts single-player matches with fog, the menu roster and fixed AI seeds 42 through 44 as needed. It founds Warszawa, chooses available research and production, resolves turns through the native controller and focuses the warrior in movement mode. The test dismisses activity notices and suppresses discovery dialogs. It resizes a paused scene without advancing the simulation. The same four local saves were reproduced in a second run.

The [archive adapter](../../tool/reference/m2_hud_projection.dart.template) checks the digest, revision, turn and actor of each local test save. The archived HUD needs every city's territory to calculate domination. Its board receives only disclosed cities. For example, on Starter at turn 5 the player's two controlled passable hexes out of 36 give 6%. The leader holds three, so the HUD must show 8%. The test compares the actual tile counts for every player before checking the rounded label. The fixture restores the dismissed tutorial in the archive tray and finishes only the 650 ms era tint transition, leaving idle sprites at their initial frame.

| Map and turn | Gold and income | Science | Stability | Resources | Leader | Warrior HP | Research |
|---|---:|---:|---:|---:|---:|---:|---|
| Starter 5 | 0 (0) | +2 | +10 | 0/7 | 8% | 5/10 | Mining |
| Starter 15 | 7 (+1) | +2 | +10 | 1/7 | 14% | 5/10 | Hunting |
| Dravonia 5 | 2 (+2) | +2 | +9 | 0/7 | 0% | 10/10 | Mining |
| Dravonia 15 | 29 (+3) | +2 | +9 | 0/7 | 1% | 10/10 | Hunting |

Each cell below gives **different pixels in the full frame / different pixels in the resource crop**. The phone crop starts at (110, 8) and can exclude part of the gold pill. The tablet and desktop crops start 520 pixels from the right edge. All three end 10 pixels from the right edge at y = 48.

| Map and turn | Phone | Tablet | Desktop |
|---|---:|---:|---:|
| Starter 5 | 4,337 / 0 | 4,457 / 15 | 4,429 / 15 |
| Starter 15 | 5,774 / 0 | 5,878 / 18 | 5,876 / 18 |
| Dravonia 5 | 1,239 / 0 | 1,314 / 17 | 1,361 / 17 |
| Dravonia 15 | 1,784 / 0 | 1,903 / 22 | 1,943 / 22 |

The menu, command strip, attack button, roster, hints, objectives counter and turn action match exactly in all 12 later frames. The largest mean resource difference is 0.0007 out of 255. Long rosters, later turns and endgame layouts still need comparison.

The attack badge extends above the command strip. The 70 × 61 attack crop includes the entire badge. Restoring the archived 0.25 logical pixel letter spacing removed all 124 differences in each of the six later Starter crops. A [toolbar regression test](../../clients/aonw_flutter/test/features/map/presentation/widgets/map_attack_toolbar_golden_test.dart) checks the shared badge geometry.

The menu matches in all 27 crops across the three viewport sizes. At turn 15 the phone crops previously differed at 192 pixels on Starter and 108 on Dravonia. The whole top 64 rows now match on both phones. At turn 5 one channel differs by one at (74, 47) on Dravonia. The [phone input test](../../clients/aonw_flutter/test/features/resources/presentation/phone_resource_strip_test.dart) checks a scrolled treasury with a left inset. The [native HUD capture](../../clients/aonw_flutter/test/reference/m2_hud_capture.dart) taps three pixels inside the menu edge, cancels the exit dialog, opens the treasury and taps the same point to dismiss it. The strip stays in place and the game revision stays unchanged.

| Scene | Archived `aonw` | Current Flutter |
|---|---|---|
| Starter, desktop, turn 1 | ![Starter, desktop, turn 1 (archive)](m2/hud_starter_desktop_archive.png) | ![Starter, desktop, turn 1 (current)](m2/hud_starter_desktop_current.png) |
| Starter, phone, turn 5 | ![Starter, phone, turn 5 (archive)](m2/hud_starter_t5_archive.png) | ![Starter, phone, turn 5 (current)](m2/hud_starter_t5_current.png) |
| Dravonia, tablet, turn 15 | ![Dravonia, tablet, turn 15 (archive)](m2/hud_dravonia_tablet_t15_archive.png) | ![Dravonia, tablet, turn 15 (current)](m2/hud_dravonia_tablet_t15_current.png) |
| Starter, desktop, turn 15 | ![Starter, desktop, turn 15 (archive)](m2/hud_starter_desktop_t15_archive.png) | ![Starter, desktop, turn 15 (current)](m2/hud_starter_desktop_t15_current.png) |

### Visible ruins and hidden city centers

At (3, 3) on Starter, the player can see the central ruins. The rival city at (4, 4) is behind fog. The archived renderer infers control from known city centers and draws neutral ruins. Rust reports the visible site's controller and completed hold, with 6 settled turns at turn 5 and 26 at turn 15. Flutter draws that [public state](objective-control.md) without disclosing the city. A [regression test](../../clients/aonw_flutter/test/game/objective_marker_parity_test.dart) covers a recipient with no visible cities or units.

The table above keeps the original archive output. A second pass runs the archived objective rules on the matching local save and verifies the disclosed controller and hold count. It updates only the visible objective markers in the test fixture. It leaves hidden cities off the board. The script prints `HUD` for the original comparison and `HUD-OBJECTIVES` for this additional pass. The latter writes separate `*_archive_objectives.png` files.

| Central ruins, 38 × 36 pixels | Phone | Tablet | Desktop | Largest channel difference out of 255 |
|---|---:|---:|---:|---:|
| Turn 5, original archive | 1,127 | 1,125 | 1,124 | 183 |
| Turn 5, same control | 29 | 34 | 35 | 1 |
| Turn 15, original archive | 1,145 | 1,144 | 1,144 | 183 |
| Turn 15, same control | 0 | 0 | 0 | 0 |

| Starter, turn 15, original archive | Archive with the same control | Current Flutter |
|---|---|---|
| ![Neutral ruins inferred from known cities](m2/hud_starter_t15_archive.png) | ![Archived renderer with the disclosed controller](m2/hud_starter_t15_archive_objectives.png) | ![Visible completed ruins and the attack counter](m2/hud_starter_t15_current.png) |

At turn 15 the only remaining differences of five or more channel levels in each matched Starter frame are 50 pixels on the rival warrior's health bar. The archive uses the base maximum of 10 HP. The current projection supplies 6 of 11 HP. Flutter uses the supplied maximum.

## Opening boards

All five maps opened through Single Player with a native Rust session. These are first-turn widget captures at 390 × 844 logical pixels, pixel ratio 1, with English defaults and the warrior selected. The capture loaded Cinzel, Lato, Material Icons and the unit and resource atlases before taking each frame. Open a screenshot for the full-size view.

| Starter | Dravonia | Myranth | Terenos | Verdantia |
|---|---|---|---|---|
| ![Starter with an artifact and a ruin](m2/starter_phone.png) | ![Dravonia by the river](m2/dravonia_phone.png) | ![Myranth with a settler to the west](m2/myranth_phone.png) | ![Terenos near the coast](m2/terenos_phone.png) | ![Verdantia north of the mountains](m2/verdantia_phone.png) |

The [map audit](m2-interface.md#maps-and-markers) compares all 2,624 hexes and 11 objectives. Dravonia, Terenos and Verdantia retain the archived JPEG pages and destinations. Myranth uses repacked pages with the original samples at all 475 hexes. Starter uses a generated texture because the archive shipped no JPEG for it.

These five opening captures predate the latest tile alignment changes. The [Starter scene tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/flame_static_map_golden_test.dart) separately cover the tile and graphic views, loaded artwork, unit stacking and the cinematic camera.

## Matched Starter scenes

The renderer aligns cropped fog masks to the full texture grid and projects territory borders before applying blur. Shadows and unit status markers use their original local coordinates. The [marker stack](../../clients/aonw_flutter/lib/game/map/tile_marker_stack.dart) sorts cities, artifacts and objectives in tile order. This matters at 20% zoom where the capital can otherwise hide an objective.

The [shared fixture](../../clients/aonw_flutter/test/support/m2_board_fixture.dart) gives both renderers the same turn-one situation on the 7 × 7 Starter map. Warsaw occupies (2, 2), has population 4 and 9 of 16 HP, and controls three tiles. The warrior stands at (4, 3). The camera centers on (330, 242) in world coordinates. Both clients load Cinzel, Lato and Material Icons. The embedded frames use one physical pixel per logical pixel.

| Scene | Archived `aonw` | Current Flutter client |
|---|---|---|
| Fully visible, 720 × 540 at 0.2× | ![Archived objective and capital](m2/board_visible_20pct_archive.png) | ![Current objective and capital](m2/board_visible_20pct_current.png) |
| Fog, 720 × 540 at 0.75× | ![Archived strategic zoom](m2/board_fog_75pct_archive.png) | ![Current strategic zoom](m2/board_fog_75pct_current.png) |
| Fully visible, 720 × 540 at 1× | ![Archived visible board](m2/board_visible_archive.png) | ![Current visible board](m2/board_visible_current.png) |
| Nine visible tiles inside 25 explored tiles, 720 × 540 at 1× | ![Archived fog](m2/board_fog_archive.png) | ![Current fog](m2/board_fog_current.png) |
| English Mining discovery, 1280 × 720 at 2× | ![Archived discovery over Starter](m2/board_discovery_archive.png) | ![Current discovery over Starter](m2/board_discovery_current.png) |

These frames cover the entire Flame viewport. The discovery scene uses each game's real modal. The [five opening pairs](#matched-hud-on-all-five-maps) include the HUD. The setup menus still need a separate comparison. Both clients consume the same authored map and a controlled view of the game. A separate native test exercises city founding, handoff, saves and replay.

| Region | Previous changes | Updated changes | Updated mean per channel out of 255 |
|---|---:|---:|---:|
| Fully visible | 436 | 58 / 388,800 | 0.0000 |
| Fog | 385 | 7 / 388,800 | 0.0000 |
| Mining with board | 116 | 116 / 921,600 | 0.0000 |
| Opaque Mining interior, 500 × 210 at (390, 256) | 0 | 0 / 105,000 | 0 |

The [comparison](../../clients/aonw_flutter/test/game/m2_board_test.dart) requires exact dimensions and an exact match for the opaque interior. Full-frame differences are diagnostic. Even a single channel changing by one counts as a changed pixel. The discovery mean rounds to 0.0000 even though 116 pixels differ.

The renderer preserves shading at shared edges, applies the era gradient on the base grid and keeps the fog perimeter when the whole map is revealed. Tile picking still follows the raised surface.

### Camera zoom and display density

Both clients rendered nine camera settings with all tiles visible and with fog, plus the Mining dialog at 200%. Each density run compared 19 full frames, for 57 pairs in total. The camera, game state and logical viewport stayed fixed across display densities. The Flutter test renderer uses software rasterization.

Each cell gives **different pixels on the visible board / different pixels with fog**. Each board contains 388,800 pixels at 1× density, 1,555,200 at 2× and 3,499,200 at 3×. The first column of measurements uses the same scenes before the renderer changes, at `fd25dd72`. At 1× the total across 18 boards fell from 81,681 to 887 (98.9% fewer). The peak channel difference at 20% zoom fell from 173 to 3 on the fully visible board at 1× density.

| Camera zoom | Previous 1× | Current 1× | Current 2× | Current 3× |
|---|---:|---:|---:|---:|
| 20% | 2,049 / 2,020 | 50 / 31 | 31 / 9 | 176 / 131 |
| 50% | 2,847 / 2,728 | 74 / 38 | 66 / 24 | 128 / 39 |
| 75% | 4,834 / 4,511 | 86 / 56 | 126 / 48 | 176 / 66 |
| 100% | 436 / 385 | 58 / 7 | 171 / 72 | 331 / 197 |
| 125% | 7,527 / 6,778 | 20 / 14 | 132 / 118 | 489 / 441 |
| 150% | 5,581 / 5,156 | 31 / 24 | 135 / 119 | 536 / 502 |
| 200% | 1,771 / 1,766 | 89 / 84 | 435 / 421 | 724 / 671 |
| 300% | 10,223 / 9,927 | 65 / 64 | 361 / 363 | 956 / 954 |
| 500% | 6,571 / 6,571 | 48 / 48 | 240 / 240 | 435 / 435 |

The [terrain renderer](../../clients/aonw_flutter/lib/game/map/map_terrain_regions.dart) keeps the antialiasing margin inside the first region so an edge that lands on a half pixel stays intact. Compared with `6e197b9c`, the peak channel difference on the fully visible board at 75% zoom fell from 12 to 2 at 1× density and from 23 to 4 at 3×. The left edge at physical pixel (357, 1067) now matches the archive at 3×.

Across all 54 boards, 11,385 of 97,977,600 pixels differed (0.0116%). The peak channel difference was 7 out of 255. Two fully visible boards reached it (200% zoom at 1× density and 100% zoom at 2×). Keep the same host, renderer and fonts when comparing runs.

| Display density | Mining frame | Different pixels in frame | Different pixels inside panel |
|---|---:|---:|---:|
| 1× | 1,280 × 720 | 116 | 0 / 105,000 |
| 2× | 2,560 × 1,440 | 675 | 0 / 420,000 |
| 3× | 3,840 × 2,160 | 719 | 0 / 945,000 |

The [discovery transition](../../clients/aonw_flutter/lib/features/research/presentation/research_discovery_overlay.dart) starts at the same viewport origin as the original modal route. This preserves gradient sampling in the title at 3×. The panel test requires zero changed pixels at all three densities.

The [city sampling test](../../clients/aonw_flutter/test/game/city_sprite_mip_cache_test.dart) checks all four architectural styles and six growth levels on a patterned atlas. At low physical resolution the renderer keeps the archived sampling grid in at most eight small images. Those RGBA base images occupy less than 1 MiB per world. Larger projections draw directly from the split sprite pages. The [territory test](../../clients/aonw_flutter/test/game/city_territory_layer_test.dart) separates glow density from camera emphasis so moving a window between displays cannot change border strength.

## Diplomacy and match results

The [diplomacy comparison](../../tool/reference/capture_m2_diplomacy_test.dart.template) renders the original widgets for the same player, accent color and incoming action. At 390 × 844 all 1,071 opaque player-color pixels in the emblem masks and 17,360 button interior pixels matched. The test covers these regions only. The new dialogs retain the turn and the additional request details, which increase their height.

| Scenario | Archived `aonw` | Current Flutter | Additional height |
|---|---|---|---:|
| First contact with Germany, Polish | ![Archived contact](m2/diplomacy_contact_archive.png) | ![Contact](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_event_contact.png) | 40 px |
| Truce proposal, Polish | ![Archived proposal](m2/diplomacy_proposal_archive.png) | ![Proposal](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_notice_phone.png) | 40 px |
| Request to avoid escalation, English | ![Archived dispatch](m2/diplomacy_message_archive.png) | ![Dispatch](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_notice_message.png) | 70 px |

The [outcome comparison](../../tool/reference/capture_m2_outcome_test.dart.template) renders three complete score results at normal text scale. All 2,411,592 pixels matched across the [Polish victory](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_phone.png) at 390 × 844, [German defeat](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_tablet.png) at 1024 × 768 and [English draw](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_desktop.png) at 1440 × 900. The [large text fixture](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/outcome_large_text.png) checks the current client separately.

## Technology selection and city panels

The [popup comparison](m2-popups.md) shows the archived, previous and current views of the help menu, objectives, Workshop, combat preview and stability breakdown.

The screenshots below cover the current Flutter views. The [archive test](../../tool/reference/capture_m2_technology_test.dart.template) checks the position of each of the 54 technology cards against the original catalog. The current client keeps a separate research action, a searchable production list and controls for locating the active and inspected technologies.

| View | Phone | Desktop |
| --- | --- | --- |
| Recommended research | [Polish](../../clients/aonw_flutter/test/features/research/presentation/goldens/recommendations_pl.png) | [English](../../clients/aonw_flutter/test/features/research/presentation/goldens/recommendations_en.png) |
| Technology tree | [Opening branch](../../clients/aonw_flutter/test/features/research/presentation/goldens/tree_390.png) | [Opening branch](../../clients/aonw_flutter/test/features/research/presentation/goldens/tree_1440.png) |
| Founding a city | [Polish at 200%](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/decision_dock_founding_phone_pl_200.png) | [English](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/decision_dock_founding_desktop.png) |
| Completed buildings and wonders | [Polish](../../clients/aonw_flutter/test/features/cities/presentation/goldens/city_structures_phone.png) | [English](../../clients/aonw_flutter/test/features/cities/presentation/goldens/city_structures_desktop.png) |

## Technology details

The comparison loads matching fixtures for Linux and Apple Silicon so both sides use the same platform's text rendering.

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

[Resource details](../../clients/aonw_flutter/lib/features/resources/presentation/resource_breakdown.dart) share a framed surface across gold, science, stability, resources, turn and victory. Portrait screens narrower than 520 logical pixels use a bottom sheet capped at 72% of the viewport height. On wider screens the strategic resource summary uses up to 430 × 560 logical pixels. The other breakdowns use up to 330 × 380.

The [phone sheet](../../clients/aonw_flutter/test/features/resources/presentation/goldens/inventory_summary_phone.png) and [desktop summary](../../clients/aonw_flutter/test/features/resources/presentation/goldens/inventory_summary_desktop.png) show the strategic resources disclosed to the player. City links use owned sources and allocations. The economy button opens the [full inventory](../../clients/aonw_flutter/test/features/resources/presentation/goldens/inventory_desktop.png) with inactive resources and trade details. The [navigation tests](../../clients/aonw_flutter/test/features/resources/presentation/strategic_resource_navigation_test.dart) cover selecting a city and opening diplomacy with a partner.

The [combat preview](../../clients/aonw_flutter/lib/features/combat/presentation/combat_preview_dialog.dart) shows localized unit types and countries, city names, health rings and stat rows. The dialog grows to 680 logical pixels wide. The rings use disclosed current health. The forecast shows damage ranges supplied by the engine. A precise outcome requires combat resolution. The city capture decision and attack confirmation remain separate. On short screens players can scroll the entire dialog to reach both actions. A new preview starts at the top.

Current client snapshots cover [phone resources](../../clients/aonw_flutter/test/features/resources/presentation/goldens/resources_phone.png), [desktop victory](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/victory_guidance_desktop.png) and Polish combat on a [phone](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/attack_preview_phone_pl.png) and in [landscape at 200% text](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/attack_preview_landscape_pl_200.png). They guard against regressions within the client. The [paired frames](m2-popups.md) isolate individual dialogs. Full-map comparisons with live player state remain separate.

## Animation and input

- [Selection](../../clients/aonw_flutter/test/game/map_selection_pulse_test.dart) highlights cities of the selected empire. Draw order follows the board, and a label tap resolves the topmost painted city. The same 50 ms timer drives visible indicators and fog between orders. Running Flame frames advance unit and city pulses only once. Deactivating the viewport or enabling reduced motion stops the timer.
- [Fog rendering](../../clients/aonw_flutter/lib/game/map/fog_shader.dart) samples the mask in board coordinates before the vertical projection. The texture includes a panning margin and is bounded to 2,048 × 2,048 pixels. On the web, the mask only needs to cover the part of the viewport within the explored bounds and the blur margin. The rest of the fog is solid black. Blurred paths remain available when the shader cannot load.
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

The reference command extracts the pinned commit into a temporary directory, exposes private discovery and diplomacy widgets there and omits the unused native build hook. The [board capture](../../tool/reference/check_m2_board.sh) and [HUD capture](../../tool/reference/check_m2_hud.sh) print their output paths. The original checkout stays untouched. To keep all comparison images and the 27 recipient snapshots and four local test saves, run the following command from the project root.

```sh
AONW_HUD_OUTPUT=/tmp/aonw-hud \
AONW_BOARD_OUTPUT=/tmp/aonw-boards \
AONW_DIPLOMACY_OUTPUT=/tmp/aonw-diplomacy \
AONW_TECHNOLOGY_OUTPUT=/tmp/aonw-technology \
make test-reference-m2 PUB_GET_FLAGS=--offline
```

Set `AONW_BOARD_DPR` to 1, 2 or 3 for paired board renders at one density. Keep the output directories separate. The default is 1. HUD captures use a pixel ratio of 1. By default the script runs all 27 cases. Filter with `AONW_HUD_VIEWPORT` (`phone`, `tablet` or `desktop`), `AONW_HUD_MAP` (a lowercase map name) and `AONW_HUD_TURNS` (`opening`, `later` or `all`). Only Starter and Dravonia have later scenarios.

```sh
AONW_HUD_VIEWPORT=desktop AONW_HUD_MAP=starter AONW_HUD_TURNS=later \
  bash tool/reference/check_m2_hud.sh --offline
```

```sh
for ratio in 1 2 3; do
  AONW_BOARD_DPR="$ratio" AONW_BOARD_OUTPUT="/tmp/aonw-boards-$ratio" \
    bash tool/reference/check_m2_board.sh --offline || exit 1
done
```

### Device checks

The [native zoom scenario](../../clients/aonw_flutter/integration_test/support/native_zoom_probe.dart) ran with the Rust engine in the Flutter test runner. It opens Starter in tile mode and Dravonia in graphic mode. Trackpad gestures move through 75%, 100%, 125%, 150% and 200%. The test checks the focal point, central and adjacent hex picking, selection, frame content, turn, state digest and unchanged request count. A map-only readback prevents HUD updates from hiding stale frames.

An additional headless run used the macOS Flutter tester with a 720 × 540 logical viewport at 3×. It recorded ten distinct 2160 × 1620 images with and without fog across those five zooms. All 64 sampled frames reported nonzero raster time. This is a software check. It provides no Metal or physical input measurements.

Physical validation is open. An Apple M1 Max with Xcode 27.3 built the ARM64 integration target in a disposable CocoaPods build with a macOS 12.0 deployment override. The project settings are unchanged. AppKit aborted during application registration before Flutter started in the restricted session. This run yielded no measurements from the display or Metal. USB and Xcode reported no connected mobile device. Wireless discovery was unavailable. The project currently has a native runner for macOS only.

To run the integration test in a graphical Mac session, resolve the client dependencies and run the following command.

```sh
cd clients/aonw_flutter
flutter test --no-dds --no-pub -d macos integration_test/map_zoom_native_test.dart
```

Repeat on a standard and a Retina display. Check border thickness while moving the window, pan across the fog boundary at 125% and 150%, and inspect overlapping objectives at 20%. Check the scrolled options and long translated technology descriptions with real input. Record the device, renderer, display scale and screenshots alongside the results. Phone testing still needs a mobile runner and native packaging.

### Movement validation on 19 December 2026

The [native movement tests](../../clients/aonw_flutter/test/features/map/infrastructure/native_map_move_test.dart) open each of the five maps from the menu with mouse and touch input in a 1280 × 900 Flutter test viewport. The first tap requests one route without changing the revision. The test compares line segments with the Rust steps. The second tap issues one move, advances one revision, reaches the target and removes the line without ending the turn. Separate tests check the [march at 60 and 120 Hz](../../clients/aonw_flutter/test/game/map_unit_march_test.dart).

The full Flutter suite passed 3,500 tests on macOS ARM64, including 696 focused M2 tests. Rust passed 944 tests, the Dart SDK 192, the native server adapter 45, the server 124 non-integration tests and the generated client one protocol round trip. The reference run checked the native catalog, 21 archive overlay and UI cases, 19 archive board renders, the client board comparison and 27 paired HUDs. Attack counters matched exactly in 25 pairs. Verdantia phone and Myranth tablet each differed by one intensity level at a single pixel.

The [performance review](../performance-benchmarks.md#movement-and-attack-queries-2026-12-19) covers 300 workloads. Xcode could not resolve Swift packages in the test sandbox. These runs cover simulated input against the native library. Desktop window, physical phone and live PostgreSQL checks remain open for this revision.

### Previous validation at `f2732a2c`

The full Flutter suite passed 3,477 tests on macOS ARM64. The focused run passed 646 checks, followed by the native catalog comparison, 18 archived UI checks, 19 archive board renders, the client comparison and 27 paired HUDs. Analysis, formatting, architecture and client dependency checks passed. The six localization catalogs, engine and protocol are unchanged.

### Previous validation at `c39a8582`

On macOS ARM64, 3,433 Flutter tests passed. The focused run covered 594 of those tests. The archive suite passed 17 visual checks, including two Agriculture cases, and one catalog comparison against the native client. Three archived Starter scenes and one current test produced the paired boards. One native client test and five archive tests produced the paired HUDs. Repeated captures reproduced the ten PNGs and five recipient snapshots byte for byte. The original HUD uses a system font for the menu cross. The fixture tries Zapf Dingbats on macOS and DejaVu Sans on Linux.

Flutter analysis, architecture and client dependency checks passed. Regenerating the six localizations produced no changes. The native run passed 941 Rust tests, 192 Dart SDK tests and 45 native server host tests. The server passed 124 non-integration tests and the generated client passed its protocol round trip. The PostgreSQL integration suite and live online journey were not repeated for this run. Deploy the client and host API changes together. Linux still needs a fresh visual run.

The archived fog shader and three discovery frames produced different pixels across platforms, but each current render matched its archive on the same host. The [platform selector](../../clients/aonw_flutter/test/support/archived_golden.dart) uses separate reference images for these four cases. For the other reviewed client renders the [Apple Silicon comparator](../../clients/aonw_flutter/test/flutter_test_config.dart) binds each exact PNG pair by SHA-256. A changed image invalidates its pair. The Starter scene checks on Apple Silicon now use this exact comparison instead of the earlier one-pixel allowance.
