# Activity, notifications and popups

## From event to history

[Rust](../../engine/crates/aonw_projection/src/activity.rs) records only
milestones disclosed to the player. Use the names and positions visible
when the event occurred. For a destroyed unit, the last visible position
can be the only available context. Looking up the unit on today's map
can lose that information or reveal something the player did not know.

Each [history](../../engine/crates/aonw_projection/src/activity/history.rs)
retains up to 2,048 milestones per player. Read up to 64 per page with the
exclusive cursor. The timeline counts the full retained range. Show when
earlier entries are missing. A filter change or player handoff invalidates
outstanding reads.

History travels with [saves and replay checkpoints](../engine-persistence.md).
The [notification inbox](../../clients/aonw_flutter/lib/features/activity/application/activity_notification_inbox.dart)
manages temporary cards. Closing a card leaves the recorded event intact.
A move can have an animation without appearing in history.

While the turn number is visible, the inbox can collect events. Cards appear
and their timers start when the number clears. The turn counter and the log
share a single history and timeline read for the same player and revision.
Switching to a different resource closes the history and discards late replies.

## Dialogs and hints

- Keep the title and close button in view when scrolling resource or player
  details. The player panel shows diplomatic status after contact and keeps
  individual submission details private.
- Show the city and both production orders before a switch. When only the
  resource allocation changes, show the current order once and the allocation
  changes that the engine reports.
- Keep input in the active dialog. Block map taps, camera movement and
  shortcuts behind it. Restore focus when it closes.
- A discovery or contact can point to disclosed information. Opening a
  help card or dismissing it sends no gameplay command.
- [First-turn hints](../../clients/aonw_flutter/lib/features/onboarding/application/first_turn_guide_workflow.dart)
  keep progress separately for each player and session. Minimizing keeps the
  current step. Restoring a saved game should restore that player's progress.
- Restore minimized discoveries and diplomatic notices from the hints menu.
  Keep individual restore buttons available when that menu is unavailable.
- Check keyboard, touch and [controller input](gamepad-controls.md). Try a
  short landscape viewport with large text. Keep confirmation and close
  actions reachable when details scroll.
