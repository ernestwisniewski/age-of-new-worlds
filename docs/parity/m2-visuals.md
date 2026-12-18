# M2 visual comparisons

On 18 December 2026 we compared the Flutter client with the archived `aonw` renderer at `c6473641`. Both Linux x64 and macOS ARM64 ran Flutter 3.44.2. Rust still determines visibility, ownership, control, accepted movement and combat results. Flutter decides how to draw those facts, animate changes and handle input. This work preserves the newer game settings and changes no save, replay or network format.

## Opening boards

All five maps opened through Single Player with a native Rust session. These are first-turn widget captures at 390 × 844 logical pixels, pixel ratio 1, with English defaults and the warrior selected. The capture loaded Cinzel, Lato, Material Icons and the unit and resource atlases before taking each frame. Open a screenshot for the full-size view.

| Starter | Dravonia | Myranth | Terenos | Verdantia |
|---|---|---|---|---|
| ![Starter with an artifact and a ruin](m2/starter_phone.png) | ![Dravonia by the river](m2/dravonia_phone.png) | ![Myranth with a settler to the west](m2/myranth_phone.png) | ![Terenos near the coast](m2/terenos_phone.png) | ![Verdantia north of the mountains](m2/verdantia_phone.png) |

The [map audit](m2-interface.md#maps-and-markers) compares all 2,624 hexes and 11 objectives. Dravonia, Terenos and Verdantia retain the archived JPEG pages and destinations. Myranth uses repacked pages with the original samples at all 475 hexes. Starter uses a generated texture because the archive shipped no JPEG for it.

The five captures show the current opening. Full-screen comparison still needs an archived frame with the same turn, camera, selected unit, visibility and language. The [Starter scene tests](../../clients/aonw_flutter/test/features/map/presentation/widgets/flame_static_map_golden_test.dart) separately cover the tile and graphic views, loaded artwork, unit stacking and the cinematic camera.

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

The reference command extracts the pinned commit into a temporary directory, exposes the original private discovery widget there and omits the unused native build hook. It compares with copies of the committed images. Neither checkout is used as a destination for newly rendered reference images.

The initial Linux x64 run passed 70 client tests and seven archive tests. The expanded macOS ARM64 run passed 152 client tests and eight archive tests. On the same Mac all 3,361 Flutter tests passed, including menu-to-founding journeys on every packaged map. The focused client checks are part of that suite. Separate runs passed 185 Dart engine SDK tests and 41 Rust content tests.

The archived fog shader and three discovery frames produced different pixels across platforms, but each current render matched its archive on the same host. The [platform selector](../../clients/aonw_flutter/test/support/archived_golden.dart) uses separate reference images for these four cases. For the other reviewed client renders the [Apple Silicon comparator](../../clients/aonw_flutter/test/flutter_test_config.dart) binds each exact PNG pair by SHA-256. A changed image invalidates its pair. The Starter scene checks on Apple Silicon now use this exact comparison instead of the earlier one-pixel allowance.
