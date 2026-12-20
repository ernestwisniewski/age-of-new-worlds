# Interface, dialogs and game visuals

[Migration plan](migration-plan.md) · [M2 progress](m2-interface.md) · [Acceptance scenarios](migration-scenarios.md)

**The archived `aonw` project is the reference for the in-game experience.** Players should find information in the same places and in the same order. Keep the improved settings screen. This comparison uses images saved in the repository. When the language, game state, background or test setup differs, use the images to compare composition. Different values and empty areas around the scene alone do not establish a gameplay bug.

## 1. Menu and game setup

| Archive | Current client |
|---|---|
| ![Menu with tools](reference-menu/phone_menu.png) | ![Menu with separate modes](../../clients/aonw_flutter/test/features/main_menu/presentation/goldens/menu_phone.png) |

The logo, theme, borders and footer are close to the original. Keep the background and separate Single, Online and Hotseat buttons. Restore the expandable Tools menu on native platforms, the version label and the option to resume an active online match. The archive exposed both editors through `../aonw/lib/menu/main_menu_developer_tools.dart`. The [current router](../../clients/aonw_flutter/lib/app/navigation/aonw_router.dart) lacks these routes. Restore the full instructions for mouse, touch and gamepad controls alongside the current tutorial.

| Archive | Current client |
|---|---|
| ![Expedition setup](reference-setup/phone_setup.png) | ![Map, mode and opponent selection](../../clients/aonw_flutter/test/features/local_game/presentation/goldens/setup_singlePlayer_phone.png) |

The expedition header, planning and review steps, cards in the map dropdown and fixed bottom button are back. Opening setup from the menu selects the corresponding mode. The new opponent options and pace selector remain. Further checks cover custom maps and validation in S03–S06, [review](reference-setup/phone_review.png), [lobby](reference-setup/phone_lobby.png) and [quick play](reference-setup/phone_quickplay.png).

**Settings to preserve.** Keep the profile, system language and six translations, text scale, contrast, reduced motion, window settings, illustrated and tile maps, grid, elevation, resources, city sites, growth direction, camera controls and sensitivity, animations, turn automation, research notifications, three audio channels, AI battery saving, FPS and zoom, gamepad bindings and conflict detection, keyboard shortcuts and reset to defaults. Test changes in the menu, during play, after a restart and after a reset. Include the [accessibility](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_accessibility.png), [camera](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_camera.png) and [gamepad](../../clients/aonw_flutter/test/features/settings/presentation/goldens/settings_phone_gamepad.png) screens in the checks.

## 2. Map, HUD and controls

| Reference with no selection | Worker dialog reference |
|---|---|
| ![Archived map HUD](reference-map/phone_map.png) | ![Archived improvement selection](reference-map/phone_worker.png) |

Both images come from the archive. Capture the full scene in the new client for comparison. The [soldier toolbar test](../../clients/aonw_flutter/test/features/map/presentation/widgets/goldens/selection_toolbar_soldier_phone_pl_100.png) and [replay test](../../clients/aonw_flutter/test/features/replay/presentation/goldens/replay_phone.png) cover different cases.

| Element | What to restore or keep | Verification |
|---|---|---|
| Map menu | The [Menu button and return dialog](../../clients/aonw_flutter/lib/features/map/presentation/widgets/map_screen_menu.dart) are available during play. The gear still opens settings. | [Tests](../../clients/aonw_flutter/test/app/navigation/aonw_router_map_exit.dart) cover cancellation, saving, retry after failure and online play without a local save. |
| Top and side bars | Resources, science, stability, supplies, turn, victory, player, avatars and sidebar counters. | Clicking and using a shortcut open the same panel. Expanding a balance leads to the correct city, resource or contact. Closing the panel preserves selection. |
| Bottom bar | Keep the restored [orders](active-unit-orders.md), [route preview](route-presentation.md), Cancel and Confirm buttons, thumbnail, counter and previous/next action controls. | Compare no selection, a hex, a stack, friendly and foreign units, a settler, a worker, a merchant, a commander and a city. A long press opens the description even without a pointer. |
| Controls | Tap, long press, right-click, drag, pinch and scroll wheel. Enter selects a target, M starts movement, I inspects, R changes the map mode, square brackets navigate, Space triggers an action, Esc goes back and Tab moves focus. | Inspection preserves the acting unit. Selecting the target again sends no order. The gamepad respects custom bindings and handles connection and disconnection. Holding a button does not confirm the next dialog. |
| Handoff and outcome | [Privacy screen](reference-map/phone_handoff.png), [outcome](reference-map/phone_outcome.png) and reconnection status. | Keyboard, gamepad and screen reader users cannot read or activate the previous view behind the privacy screen. Only permitted actions remain available after the outcome. |

## 3. Production and details

| Archive | Current client |
|---|---|
| ![Warsaw building a workshop](reference-production/phone_production.png) | ![Catalog with search and sorting](../../clients/aonw_flutter/test/features/production/presentation/goldens/production_catalog_phone.png) |
| ![Workshop details over the catalog](reference-production/phone_building_details.png) | ![Workshop details in Flutter](../../clients/aonw_flutter/test/features/production/presentation/goldens/production_details_building_phone.png) |

Restore the compact city header, active job bar, cost, progress, treasury and rush action. At the default scale, a row should fit artwork, name, cost, ETA, details and an action. Allow taller rows for large text. Keep search, eight building sort orders, resource variants and navigation to requirements. In portrait, details cover the entire dialog. In landscape, they cover the catalog. Returning takes the player back to the same item. The cost in the details must match the catalog, including with the accelerated profile.

Flutter's catalog once again asks players to [confirm a production change](m2-interface.md#changing-production) when they have invested production or reserved resources. Refreshing options or stock requires a new variant selection. Cancelling sends no command. Confirming twice sends one.

## 4. Research and objectives

| Archive | Current client |
|---|---|
| ![Technology tree with unlock descriptions](reference-map/phone_research_tree.png) | ![Current tree layout](../../clients/aonw_flutter/test/features/research/presentation/goldens/tree_390.png) |
| ![Development goals and priority](reference-map/phone_objectives.png) | ![Territorial objectives](../../clients/aonw_flutter/test/features/objectives/presentation/goldens/objectives_phone.png) |

Show adjacent tree columns, connectors, icons, stage, unlocks, cost, time and the action on each card again. Restore the blue research accent and [reasons for recommendations](reference-map/phone_research.png). Keep centering, dependency paths, unlock details, gamepad support and scroll position. Check all 54 technologies and the separate discovery event.

The bottom pair shows **two different features**. The archive suggests next steps for development. The new view shows control of map locations. Restore the short list with its active priority and keep location inspection and victory hints. The eight first-turn tutorial steps still explain the controls.

## 5. Empire, history and diplomacy

| Archive | Current client |
|---|---|
| ![Empire with a doughnut chart](reference-map/phone_empire.png) | ![Empire with readiness bars](../../clients/aonw_flutter/test/features/empire/goldens/empire_phone.png) |
| ![Activity log with a compact filter and dispatches](reference-map/phone_activityLog.png) | ![Activity log with a chart by turn](../../clients/aonw_flutter/test/features/activity/goldens/activity_phone.png) |
| ![Relations and comparison of nations](reference-map/phone_diplomacy.png) | ![History and proposal form](../../clients/aonw_flutter/test/features/diplomacy/presentation/goldens/diplomacy_phone.png) |

- Restore the empire's doughnut chart with its total, legend and compact summaries. Keep navigation to each object, comparative data and an accessible text equivalent.
- Restore compact tabs, dispatches, illustrations and inline combat results in the activity log. Keep the chart in an expandable section, pagination and navigation to events. Phone users should see the latest entries immediately.
- In diplomacy, restore the other party's header, treaty benefits, reasons for changes and comparisons of military strength, cities, expansion, artifacts and aggression. Use only information the engine discloses. Keep history, proposals and separate trade forms. Opponents' private data stays hidden.

## 6. Shared dialog behavior

The archived `hud_minimized_popups_provider.dart` grouped six dialog families under a question mark icon. The current [help menu](../../clients/aonw_flutter/lib/features/onboarding/presentation/map_hint_menu.dart) brings the tutorial, automation, map instructions, minimized research discoveries and diplomatic notices together. Each feature retains its own state and handles its own restore action. The [menu tests](../../clients/aonw_flutter/test/features/onboarding/presentation/map_hint_menu_test.dart) check dismissal, badge counts and reopening without sending a command.

| Trigger | Behavior and acceptance check |
|---|---|
| First unit or city selection | The guide points to controls currently on screen. Minimizing remembers the step. Resuming works after saving and resizing. |
| Entering selection mode | Show a banner for movement, attack targets, city tiles, worker tasks, merchants or armies. Minimizing preserves the mode. Esc backs out one level. |
| Technology discovery | Show artwork and unlocks once per event. Check AI turns, reconnection, muting and returning to the app. |
| Diplomatic message | Reply opens the correct conversation. Muting preserves history. |
| Diplomatic proposal | Resuming checks the current deadline and whether a reply is still possible. An expired offer sends no command. |
| Automation hint | Restoring the hint leads to the current option. Opening or closing it alone never ends the turn. |
| First contact, wonder, refund, combat, development or shortage | Base notifications on disclosed events. Focus only on known objects. Keep the history entry after the card disappears. |
| Order confirmation, production change, overwrite, deletion or exit | Ask for a separate confirmation that explains the consequence. Block map input behind the dialog. Cancelling restores the previous focus. |

A local dialog key should include the session, recipient, kind and event or target identity. The proposed priority order starts with the privacy screen, followed by loss of access or connection, outcome, current confirmation, a proposal requiring a response and informational messages. One dialog receives input. Recheck the others before restoring them. Test a simultaneous discovery, proposal and turn handoff. Also test seeking through a replay with details open.

## 7. Art, motion and rendering cost

| Area | Findings and actions |
|---|---|
| Art and audio | Both manifests contain the same 711 frame IDs. The atlas changed for 100 records as the atlas count grew from 29 to 64. The 19 audio files, four fonts, logo and animation adjustments are byte-identical. Keep the atlas split. Compare frame position, scale and timing. |
| Map textures | 16 of 22 JPEG pages match the archive. Six Myranth pages differ and the world height changed. The [M2 map checks](m2-interface.md#maps-and-markers) explain the corrected lower edge and preserved samples. Compare seams, edges, hex centers, pointer hit testing and the camera before making changes. Test the corrected geometry before replacing it. |
| City | The [city layer](../../clients/aonw_flutter/lib/game/map/city_map_layer.dart) draws artwork, an outline and a clickable name. Only the owner sees the population. Compare the capital star, HP, artifact marker and highlight with `city_marker.dart`. Omit undisclosed details. Clicking the label or the hex selects the same city. |
| Map objectives | The [layer](../../clients/aonw_flutter/lib/game/map/objective_map_layer.dart) draws static markers. Match them by ID to [player progress](../../clients/aonw_flutter/lib/features/map/read_model/player_victory_view.dart). Update control, contested status, holding progress and completion. Clear color and counter when information becomes unavailable. |
| Fog | In the archive, `shaders/fog_of_war.frag` adds animated noise. The [current layer](../../clients/aonw_flutter/lib/game/map/fog_map_layer.dart) uses blurred paths. Restore the effect when animations are on and keep the static fallback for reduced motion and unsupported devices. The effect must reveal no new coordinates. |
| Effects | Check the layers in the [inventory](rendering-and-input-inventory.md), including labels, palettes, borders, roads, eras, multi-turn routes, unit ghosts, clouds, marching, work, combat and damage numbers. Match sounds to actions without replaying them during resynchronization. |
| Memory | The [loader](../../clients/aonw_flutter/lib/features/map/infrastructure/map_reference_bundle_loader.dart) reads all pages and the [layer](../../clients/aonw_flutter/lib/game/map/static_map_layers.dart) decodes them. At four bytes per pixel, Dravonia's images alone require about 61.35 MiB according to the manifest. The current full HUD test uses an empty page list. Measure a real map before considering decoding near the camera, a memory limit and releasing images on exit. |

### How to verify parity

1. Reproduce the same scenario, language, size, scale, safe area, camera position and animation time for each screen. Use the [templates](../../tool/reference/) on a working copy of the archive. Start with the 10×8 map featuring Warsaw, workshop production and the worker preview. Add a real M1 match.
2. Capture the full screen with dialogs and map. Compare English at 100% text scale at 390×844, 1024×768 and 1440×900 with pixel ratio 1. Verify the size Flutter actually sees. Separately test six languages, 200% text, a short landscape viewport, contrast and reduced motion.
3. Investigate layout, visibility and navigation differences first. Where the data matches, compare pixels by region and record justified exceptions. Historical diff images in `test/game/failures` cover eras, marching, work and combat. Reproduce these four tests before updating the goldens. The files alone do not establish the current test results.
4. Record movement, turn changes, combat, scrolling, map view changes and device handoff. Check a physical phone, tablet and computer with a gamepad. Also measure cold start, rapid zoom, repeated map openings and memory after closing the map.
