# ADR 0017 · Recipient facts and versioned replay receipts

| Status | Date | Implementation |
| --- | --- | --- |
| Accepted | 2026-12-18 | Implemented |

This decision extends [ADR 0016](0016-recipient-queries-and-ui-policy.md) to
snapshots, deltas and saved command results. The engine is authoritative for
gameplay, including disclosure, economic effects and victory resolution. A
client can change its artwork, ordering or warnings without sending a command.

## Live data

| Data from Rust | Decision in Flutter |
| --- | --- |
| The current recipient's completed technology IDs, their authored catalog columns and the dominant era | Weight city styles and break ties using the [city style groups](../../clients/aonw_flutter/lib/features/map/read_model/research_map_appearance.dart). Choose city art and improvement sprites locally. |
| Visible or owned improvements, ownership relative to the recipient, visible or self-built roads | Use a neutral sprite for foreign improvements. Re-evaluate owned sprites after a research-only update. |
| Treasury, net income, stability, resource availability | Choose a negative-balance or three-turn warning in the [resource strip](../game-design/strategic-resource-economy.md#hud-warnings). |
| Victory thresholds, hold times, public scores, recipient-only cultural progress, exact missing territory and progress toward each threshold | Choose the [goal, leader and threat](../../clients/aonw_flutter/lib/features/map/application/victory_summary.dart). |
| City outputs and building scores | Sort [city comparisons](../game-design/cities-and-production.md#city-comparisons), choose the [building sort mode](../../clients/aonw_flutter/lib/features/production/presentation/production_building_sort.dart) and apply localized tie breaks. |

Previously discovering a tile does not entitle a player to updates about
foreign construction after losing sight. Both the player projection and hex
inspection enforce this. Private research and rival artifact collections stay
private. Only an accepted gameplay action changes the world.

## Receipt compatibility

A local replay checks the serialized recipient command result as well as the
canonical state. Changing the fields in a patch can therefore change the
receipt even if gameplay is identical.

- New receipts use `projection-2:` followed by the lowercase SHA-256 digest.
- A historical untagged digest selects the [verification-only encoder](../../engine/crates/aonw_local_runtime/src/persistence/legacy/mod.rs).
  It reconstructs the original field order and patch membership, including the
  earlier end-turn treatment of imported selections. The verifier still checks
  the complete result and rejects tampering. Playback displays current facts.
- Behavior 5 and canonical save schema 3 stay unchanged. Older clients cannot
  verify the new receipt format. Preserve the previous binaries and a copy of
  old archives before rollout.

## Online compatibility

Deploy client API 51 and host API 15 together. The server recognizes earlier
stored snapshots and command outcomes at the [response boundary](../../server/lib/src/game/service/stored_recipient_projection.dart).
It can refresh a live recipient from Rust only when the stored offset and
complete state identity agree. A duplicate command returns the original
recipient's historical result. No action is executed again. Stored database
rows and replay evidence remain untouched. Unsupported or mixed historical
shapes fail closed.

A historical row without verifiable ownership or technology details uses
neutral artwork and omits unseen infrastructure. It cannot safely recover
unknown unlocks from a later world state.
