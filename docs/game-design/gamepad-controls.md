# Controls and display

[Input settings](../../clients/aonw_flutter/lib/features/settings/application/)
apply remapping, dead zones and sensitivity before input reaches the map.
[Keyboard shortcuts](../../clients/aonw_flutter/lib/features/map/presentation/input/map_keyboard_shortcuts.dart)
and [gamepad input](../../clients/aonw_flutter/lib/features/map/presentation/input/map_gamepad_input.dart)
use the same application actions as the on-screen controls.

## Default gamepad mapping

See [the bindings](../../clients/aonw_flutter/lib/features/settings/application/gamepad_bindings.dart)
for the full list. Keep the in-game help in sync with changes.

| Input | Action |
| --- | --- |
| D-pad / left stick | Move map cursor, menu focus, or the selected item in an open panel. |
| Right stick | Pan camera. |
| LT / RT | Zoom out / in. |
| A | Confirm the focused control or tap the selected hex. |
| B / Back | Close the topmost popup/panel or cancel the current interaction mode. |
| X | Toggle movement mode. In research, switch views. |
| Y | Inspect the selected hex or open focused details. |
| R3 | Enter bottom-toolbar focus. When active, move one HUD section right. |
| L3 | Move one HUD section left. |
| LB / RB | Previous / next pending action, or panel/HUD navigation where captured. |
| Start | Primary turn action, matching Space. |

## Focus and settings

An open dialog takes input before the map. Moving a selection in a panel
must leave the camera still. Require a fresh press after a [Hotseat
handoff](turn-flow-and-action-focus.md#turn-processing-and-hotseat).
Test with a physical controller as well as simulated input.

[Map preferences](../../clients/aonw_flutter/lib/features/settings/application/client_map_display_settings.dart)
control map style, grid, elevation walls, labels, icons and city planning.
Keep them separate from logical map files and saves. The engine still
determines which tiles and resources the player may see.

[Window settings](../../clients/aonw_flutter/lib/features/settings/application/window_settings_coordinator.dart)
coordinate fullscreen and windowed mode on supported platforms. Wait for
the native transition before persisting a change. Check resize, minimize
and restore with an unlocked desktop.

On a short screen, verify that side actions, confirmation buttons and
scrolling details remain reachable inside safe areas. Test both phone
orientations with large text, high contrast and reduced motion.
