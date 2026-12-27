# Gameplay and UI

![A route crosses a hex map from a mounted unit to a walled city.](../images/hexes.jpg)

Start with the behavior you want to change. Each guide links to the Rust
rules or Flutter code that implements it.

| Topic | What to look for |
| --- | --- |
| [Maps and starting a game](../../content/README.md) | Terrain, scenarios, starting units, seeds and pace |
| [Turns and orders](turn-flow-and-action-focus.md) | Pending actions, cancellations, automation and Hotseat |
| [Movement](movement-and-route-preview.md) | Costs, paths, roads, merchants and animation |
| [Road networks](road-network.md) | Connecting cities, earning gold, increasing supply and finding blockades |
| [Combat](combat-preview.md) | Targets, damage estimates, results and healing |
| [Cities and production](cities-and-production.md) | Founding, yields, supply, projects and wonders |
| [Resources and diplomacy](strategic-resource-economy.md) | Inventory, shortages, trade and contact history |
| [Research](research.md) | Scoring, recommendations, costs and unlocks |
| [Objectives and victory](scoring-and-outcomes.md) | Map control, warnings, scores and results |
| [Activity and notifications](event-notifications-and-popups.md) | Event visibility, history, popups and first-turn hints |
| [Controls and display](gamepad-controls.md) | Input routing, shortcuts and settings |
| [Sprites and icons](asset-icon-rendering.md) | Frame selection, packing and visual tests |

A preview can show the player what would happen. Only a command accepted
by Rust changes the game. Keep costs and balance values in the
[ruleset](../../engine/crates/aonw_content/src/ruleset/) and check
[client responsibilities](../adr/0016-recipient-queries-and-ui-policy.md)
when adding a new field.

## Flutter UI milestones

Prioritize gameplay features shared by single-player, Hotseat and online
matches. Each player sees only the information in their own view of the game.

- [x] **5. Dialog consistency** (`feature/ux-dialog-consistency`). Share
  [dialog controls](event-notifications-and-popups.md#dialog-controls)
  across diplomacy, trade, research and statistics.
- [x] **Desktop and mobile map controls** (`feature/ux-map-hud`). Keep the
  [resource bar and selection cards](event-notifications-and-popups.md#map-controls)
  compact for units, cities and tiles. Preserve touch targets, visible focus,
  tooltips and gamepad navigation at normal and enlarged text sizes.
- [x] **4. Turn flow** (`feature/ux-turn-flow`). [Prioritize orders](turn-flow-and-action-focus.md#finding-the-next-action)
  and advance to the next unit. [Group routine notifications](event-notifications-and-popups.md#notifications-on-the-map)
  and summarize the completed turn in the turn panel.
