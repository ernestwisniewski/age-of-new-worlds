# Game clients

![Two scouts survey a river valley and a distant settlement at sunrise.](../docs/images/expedition.jpg)

| Client | Use it for | Check |
| --- | --- | --- |
| [Flutter and Flame](aonw_flutter/README.md) | Native play, browser play and the multiplayer UI | `make flutter-client-check` |
| [Godot and Terrain3D](aonw_godot/README.md) | Map authoring today and 3D gameplay once the client API matches Rust | `make godot-check` |

## What belongs in a client?

The client handles input, focus, layout, accessibility, translation, camera
and animation. Rust decides which actions are legal and which information
each player can see.

For example, the client can sort research cards or hide a panel. Only a
confirmed choice sends a research command. Refresh the view from the result.
Discard responses for a previous player, session or revision.

See [gameplay and UI](../docs/game-design/README.md) for examples and
[the engine guide](../engine/README.md) for the corresponding Rust crates.
