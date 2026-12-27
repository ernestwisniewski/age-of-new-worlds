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

## Notifications on the map

The inbox collects events while the turn number is visible. Cards appear
and their timers start when the number clears. Up to two cards share the
map. Captured or destroyed cities, defeated units and reaching the
domination threshold take priority and keep individual cards.

Routine events such as finished construction and worker jobs share one
card. It counts only new events seen since the player entered the session,
shows the two most recent event types and counts the rest together. When
both slots are busy, the group waits for a slot. Open the log for details
or dismiss the group. A single event can lead to its location, while a
group can span several locations.

## Previous turn summary

Select the turn counter to review the last completed turn. The
[summary](../../clients/aonw_flutter/lib/features/activity/application/completed_turn_summary.dart)
counts recorded events across the retained timeline. It shows up to two
recent highlights of different kinds from the loaded history page. If a
trimmed log or older save lacks coverage, the panel skips the summary
instead of reporting an empty turn.

The turn counter and the log share a single history and timeline read for
the same player and revision. Switching to a different resource closes the
history and discards late replies. Opening the timeline preserves pending
notifications. Closing it with a map tap consumes the tap so the selection
stays in place.

## Map controls

The in-game menu groups saving, diplomacy, map layers, settings and leaving
the match. Saving is available in local games. The turn counter opens the
timeline and links to strategic resources and victory progress. Gold, science
and stability each open their own breakdown.

An open panel receives taps over any shortcuts it covers. On short screens,
use left and right on the D-pad to move along the horizontal action bar.
In the turn panel, move down to reach resources and victory progress before
scrolling through the timeline.

On desktop and portrait phones, keep the bars 12 logical pixels inside the
safe area. The [resource bar](../../clients/aonw_flutter/lib/features/resources/presentation/resource_bar.dart)
is at most 488 pixels wide. Its background is 40 pixels tall at normal text
size and grows to 48 for large text. The menu and counters always have at
least 48 × 48 pixels each. Below 240 pixels of usable width, the menu stays
fixed while the counters scroll. Focus and selection have distinct outlines.

The [order card](../../clients/aonw_flutter/lib/features/map/presentation/widgets/map_bottom_dock.dart)
is at most 440 pixels wide. A warrior with four orders and a single-line
turn action uses 169 pixels of height at normal text size. The first move
hint appears above the card. On a 390-pixel phone, five city orders fit in
one row and seven worker orders fit in two. With enlarged text, page through
orders that do not fit. Keyboard and gamepad focus bring the selected order
into view. Keep the turn command reachable below the orders.

A settler can start founding directly and reveal secondary orders with **More**.
In short landscape windows, keep the turn control beside the selection
at normal text sizes. Give it a separate row when text exceeds 150%.
Leave the movement hint in Help if the enlarged card needs the space
below the selected unit.

While choosing city territory, hide the side controls and player portraits.
Keep cancel and confirm reachable while the optional list of tiles scrolls.
In short landscape windows, show the list toggle and selection count in
one row so the central tiles remain accessible.
Return to the normal map controls after confirmation or cancellation.

## Dialog controls

The [dialog header](../../clients/aonw_flutter/lib/design_system/widgets/aonw_dialog_header.dart)
keeps the title, optional context and close action together. Use the framed
version at the edge of a panel and the plain row inside a padded card.
Illustrated details reuse the same 48 × 48 close button. A pending order
can disable it without moving the title.

The [filter buttons](../../clients/aonw_flutter/lib/design_system/widgets/aonw_dialog_tab.dart)
in diplomacy, empire statistics and activity distinguish keyboard focus
from the selected filter. Switching research views leaves the current order
in place. In a trade, the preview shows the outgoing gold per turn beside
the limit supplied by the engine. A resource exchange has no gold field.

## Dialogs and hints

In the full map HUD, first contact and other informational diplomatic updates
start in Help. Requests that require a reply take priority. Activity cards
and research discoveries wait while a diplomatic dialog is open.

- Keep the title and close button in view when scrolling resource or player
  details. The player panel shows diplomatic status after contact and keeps
  individual submission details private.
- Show the city and both production orders before a switch. When only the
  resource allocation changes, show the current order once and the allocation
  changes that the engine reports.
- Show growth and production for the selected owned city. The output charts
  draw positive contributions and list deductions alongside the net totals.
  Drop the previous city's figures when the selection or ownership changes.
- On the unit toolbar, **Description** opens the selected unit and **Terrain**
  opens its discovered hex, even when several units share it. Both preserve
  the plotted route.
- During a move preview, a warning icon beside the travel time flags a
  withdrawal promise at risk. Show the first risky stop, the visible city
  and the turn the distance rule takes effect. Use the engine's turn
  boundaries and actual destination, which can differ from the selected
  tile. Crossing the area without stopping does not trigger a warning.
  Keep both **Confirm move** and **Cancel** available.
- Show visible terrain and damage ranges before an attack. After combat,
  use the engine's remaining hit points, retaliation and ordered events,
  including events for units that have left the map.
- Show a detachment's destination only while the commander's current
  logistics options allow that troop to leave the army.
- Let players compare merchant destinations by name, travel time and
  movement cost. Distinguish duplicate names by direction from the merchant
  and, when needed, a stable number. Sorting preserves each destination's
  label and leaves the merchant's orders unchanged.
- Artifact details show the storage bonus and, in cultural games, the
  player's collection and hold progress. Preview the recipient and any
  gold before a transfer. If contact is lost, require a new selection.
- In **Diplomacy**, open **Contacts** to browse known players. **Needs reply**
  lists contacts by the earliest deadline for an incoming proposal or message.
  **At war** and **Treaties** show opponents and partners respectively.
  Each player appears once per filter, even with multiple pending offers.
- Show how many turns remain and who pays gold on acceptance. Opening a
  contact from **Needs reply** puts pending decisions first. **Treaties**
  puts active agreements first. Keep a draft when resizing or browsing
  contacts and start a fresh draft when switching recipients.
- The [diplomatic inbox](../../clients/aonw_flutter/lib/features/diplomacy/application/diplomacy_notice_inbox.dart)
  opens the earliest deadline first. **Minimize** keeps the deadline in
  Help. **Later** closes the reminder and leaves the decision in **Diplomacy**.
  At the start of the displayed expiry turn, both actions and reminders
  for that request disappear.
- Show the likely effect beside each reply. A conciliatory reply about
  troops near cities, blocked routes or withdrawing scouts commits the
  player to keeping **all units** more than two tiles from the sender's
  cities. The [engine](../../engine/crates/aonw_engine/src/turn_kernel/diplomacy_phase.rs)
  checks the promise from its due turn onward. Report the actual score
  change and due turn after the engine processes the reply.
- In **Empire**, open **Commitments** to see active truces, trades and
  withdrawal promises grouped by partner. Count a reciprocal trade once
  and show both deliveries. Keep promises visible after their due turn
  while they are still in force.
- **Promise at risk** lists each affected unit once, even when several
  cities are nearby. Warnings cover visible cities only. Select a unit
  to locate it on the map, then return to the report without issuing
  orders. In a live game, select a partner to open **Diplomacy**.
- When no other decisions remain, **End turn** checks withdrawal promises
  already in force or due next turn. It lists units near visible cities
  and flags planned stops on queued moves and merchant routes. The engine
  may change a route before the unit moves.
  Select a unit to focus the map without changing orders, cancel to return
  to the map, or choose **End turn anyway** to proceed. After a dismissal,
  automatic turn ending waits while the risk persists for this player this
  turn. A manual attempt always checks again.
- **Declare war** requires a separate confirmation naming the opponent
  and explaining the effects on trade, correspondence and mutual contacts.
  Escape cancels the confirmation. A change of turn or recipient invalidates it.
- Open **Empire** to review [priorities for the current turn](../../clients/aonw_flutter/lib/features/empire/presentation/empire_priorities.dart).
  The report shows up to four groups first. Visible threats, promises at risk,
  a required research choice, treasury warnings and a strained or unrest
  forecast take precedence. Expand the list to see any remaining groups, including
  idle cities, orders with zero production, resource shortages, ready units
  and cities with no food deposits. Full food storage can also stop deposits.
  The report refreshes with the player's view and never advances the turn.
- **In enemy range** lists owned cities and units on visible hexes within
  the [reported attack range](../../clients/aonw_flutter/lib/features/empire/presentation/empire_exposure.dart)
  of visible hostile or warring units. A city and its garrison have separate
  map targets. Overlapping ranges count each target once. The warning
  describes exposure and makes no prediction about the opponent's orders.
- In the empire overview, browse all owned cities or filter for empty
  production queues, zero food deposits or ready units. Sorting cities
  updates the comparison and list together. Selecting a row focuses the
  map. **Choose production** checks the city's current pending action and
  opens the catalog without issuing an order. Viewers can focus a city or
  unit on the map without changing orders.
- Use **Return to empire** in the production, research or diplomacy header
  to go back to the row you were reviewing. On the map, the Empire button
  becomes a back arrow while the city or unit stays selected. Close and
  Escape keep their usual behavior.
  The report refreshes on return and restores the search, filters, sort
  order, expanded groups and scroll position. If the last city in a filtered
  list starts production, the report shows all cities. Selecting another
  target, closing the report or passing the turn clears the saved view.
- Search the unit list by displayed name or localized type. Status filters
  use the engine's classification. Automated units can still have movement
  left, and a fortified unit can be ready again next turn. Selecting a unit
  in a stack focuses its own marker. Reopening the same unit after panning
  preserves the current order preview.
- Open **Economy** to compare gold income with unit upkeep on the same
  scale. Use the player's forecast for the treasury warning. Expand the
  breakdown to see city income, Wealth projects and paid units by type.
  Selecting an income source focuses its city on the map.
- Open **Stability** to compare the largest costs and sources on a common
  scale. The [empire report](../../clients/aonw_flutter/lib/features/empire/presentation/empire_stability.dart)
  and the HUD share the same signed contributions. Relative standing adjusts
  the balance separately. Explain the largest pressure and any remaining war
  weariness. Suggest a truce only during war. The idle cities shortcut opens
  a filtered list and leaves orders unchanged.
- From **Stability**, select a technology to inspect its requirements or
  a city to see which buildings can improve order there. Choose an opponent
  at war to review an existing proposal or prepare a truce with zero gold.
  The player confirms each action in the destination panel. Spectators
  can read the advice without seeing these shortcuts.
- Compare worker improvements by their effects and time to build. A star
  identifies the recommended improvement for the current tile. A separate
  marker shows the automation target until the player previews another
  action. Neither recommendation issues an order.
- Show the final turn and the engine's victory condition in the result.
  Equal scores share a place in the table. Use the reported winner even
  when someone else leads on points.
- Keep input in the active dialog. Block map taps, camera movement and
  shortcuts behind it. Restore focus when it closes.
- A discovery or contact can point to disclosed information. Opening a
  help card or dismissing it sends no gameplay command.
- On the first turn, show a short movement hint beside the orders when a
  unit can move and there is room. Selecting a destination hides the hint.
  Seeing the hint leaves tutorial progress unchanged.
- Open the [guide](../../clients/aonw_flutter/lib/features/onboarding/application/first_turn_guide_workflow.dart)
  from Help. Save progress separately for each player and session.
  Minimizing keeps the current step. Restoring a saved game should restore
  that player's progress.
- Restore minimized discoveries and diplomatic notices from the hints menu.
  Keep individual restore buttons available when that menu is unavailable.
- Check keyboard, touch and [controller input](gamepad-controls.md). Try a
  short landscape viewport with large text. Keep confirmation and close
  actions reachable when details scroll.
