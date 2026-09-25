# Renderer and input closure audit

This audit closes implementation accounting for M6/M7. Device qualification and
reference capture limitations remain explicit in the reference catalog. It does
not substitute normalized controller events for a physical controller trial.

## Rendering work and lifetime

All 23 source factory layers, base map rendering and the animation controller
are mapped in [the renderer inventory](rendering-and-input-inventory.md). The
final review covers the remaining small or transient layers as follows.

| Layers | Work bound, invalidation and lifetime | Regression evidence under `test/game` |
| --- | --- | --- |
| Terrain, reference pages, grid, elevation, roads and fog | Regional geometry/batches; clipped pages; no camera-driven scene rebuild | `map_terrain_culling_test`, `static_map_layers_test`, `worker_infrastructure_layer_test`, `map_cinematic_culling_test` |
| Territory and era tint | Regional paths, bounded glow cache, recipient invalidation | `map_territory_culling_test`, `map_era_tint_culling_test` |
| Units, cities, improvements, artifacts and objectives | Stable components, visual bounds include badges/glow, nearby atlas ownership | `map_marker_culling_test`, `unit_map_layer_test`, `gameplay_map_layers_test` |
| Terrain/resource details and labels | Cached placements and clip checks | `map_tile_details_layer_test` |
| Founding and management overlays | Per-hex culling, cached geometry/paragraphs and disposal | `city_context_overlay_culling_test`, `city_founding_preview_layer_test`, `city_management_overlay_layer_test` |
| City planning and threat | Recipient query; cached bounds/path and viewport checks | `city_planning_layer_test`, `map_interaction_layers_test` |
| Explicit/stored route and unit ghost | One selected route; per-segment bounds before dash extraction; animation stops outside viewport or under reduced motion | `map_interaction_layers_test`, `map_unit_work_test` |
| Selection and hover | At most two hex markers; geometry updates on selection/cursor change, no full-map scan or continuous ticker | `map_interaction_layers_test`, `map_input_wakeup_test` |
| Action and hex-selection palettes | One contextual palette each; finite available choices; no scene-wide work | `map_action_palette_layer_test`, `map_hex_selection_palette_layer_test` |
| Combat alerts, trajectories and particles | Four retained combat slots; accepted execution sequence; released on finish/seek | `map_combat_layers_test`, `map_event_feedback_layer_test` |
| Event particles and floating text | Fixed active pools and bounded pending queues; text images released; no updates when empty | `map_event_feedback_layer_test`, `map_floating_text_layer_test` |
| Clouds and city-production hints | Bounded effects, camera/zoom/decision gating, wake only for scheduled emissions | `map_cloud_layer_test`, `map_city_production_layer_test` |
| Camera focus/follow/perspective | Disclosed coordinates; manual interruption; conservative perspective clip; preferences and reduced motion | `map_selection_camera_test`, `map_movement_camera_test`, `map_cinematic_camera_test` |

Small selection/palette/active-effect layers use a bounded amount of draw work
and the camera's final clip. They do not require a second spatial index. Route
markers outside the clip cannot expand into a whole-scene traversal. Existing
pixel comparisons, camera return/resize tests and atlas ownership tests protect
edge glow, retained identity and release of removed or invisible content.

## Input ownership

| Context | Verified behavior and test families |
| --- | --- |
| Pointer/touch | Tap, drag, long press, multitouch/pinch cancellation and suppression: `flame_map_pointer_input_test`, `map_input_test`, `map_input_corpus_test` |
| Wheel/keyboard | Anchored zoom, coalesced pan, shortcut edge/repeat, nested cancel and pending actions: `flame_map_camera_input_test`, `map_cancel_input_test`, `map_turn_navigation_input_test` |
| Gamepad map | Cursor, deadzone, pan/zoom, X/Y, LB/RB/Start and recipient priming: `map_gamepad_input_test`, `map_gamepad_cursor_test`, `map_gamepad_cursor_screen_test`, `flame_map_gamepad_camera_test` |
| HUD section routing | L3/R3, focus recovery, held-button isolation and paused camera: `map_hud_gamepad_test` |
| Resource/player inspection | Nested regions, B/Escape, no cancellation of required research: `resource_hud_test`, `strategic_resource_navigation_test`, `player_hud_test` |
| City and production | Modal/detail ownership, scrolling, pending guard and return to selected city: city-inspection and production presentation tests |
| Research | Recommendations/catalog/tree/details, discovery minimize/restore, required selection preserved: research presentation tests |
| Diplomacy | Incoming requests, passive notices, nested contact panels, pending response and read-only replay: diplomacy presentation tests |
| Empire, activity and guide | Close preserves selection; camera focus uses disclosed subjects; guide blocks underlying input: `map_hud_gamepad_test`, activity/empire/guide presentation tests |
| Handoff/outcome/reconnect | Opaque privacy and focus/semantics barriers, no command leakage: `map_handoff_gamepad_test`, outcome and network overlay tests |
| Settings and menu | Enable/deadzone/sensitivity/invert, bindings/conflicts/reset and picker routing: `settings_gamepad_test`, `settings_gamepad_bindings_test`, `aonw_app_gamepad_bindings_test` |

The six-language 200% panel suites, phone/tablet/desktop goldens and short
landscape HUD tests cover responsive composition. See
[short viewports](hud-short-viewports.md) for the shared screen's scroll and
button reachability. Map, replay and all session kinds share these components.

No gameplay policy was moved into a widget to complete these surfaces. The
[authority map](ui-authority-map.md) identifies every field family and the
small set of client-owned presentation decisions.
