# First-turn guide

Reference: `flame_4x` first-turn coachmarks and their eight presentation steps:
selection, resources, menu, orders, research, city, next action and end turn.
The guide explains controls. Engine availability, movement, production, research
and victory policies remain authoritative. Reference copy with fixed victory
thresholds is replaced by directions to the projected objective information.

Presentation progress is separate from canonical saves and replay. A client
session has one stable instance across revisions, hotseat handoffs and network
reconnect. A new match gets a new instance. Local resume reads the selected save
key; online resume uses its match key. Successful manual and automatic saves add
archive keys to the same instance. A rejected resume or superseded save cannot
replace this identity.

The guide retains independent steps and active/minimized/completed/disabled
status per recipient. Minimization resumes its step; explicit reopening after
completion or disabling restarts the guide. The workflow belongs to the map
presentation controller so route replacement does not lose its unsaved state.
Preference reads ignore late completions after session replacement or disposal;
a save created during loading receives the loaded progress. Writes serialize,
snapshot their values and recover after failures without changing gameplay.

The platform adapter keeps at most 64 recently written sessions in a versioned,
size-bounded preference document, validates IDs and enum values and leaves
unrelated preferences intact. This data never enters the engine or its digest.

Foundation validation: 30 focused tests cover persistence, recipient/session
separation, rejected resume, manual/autosave linkage, reconnect, supersession,
corrupt documents and queued-write failure recovery. Flutter analysis and the
architecture gate pass without increasing debt. The following UI stage completes
the guide while full-screen/device acceptance remains in the overall QA plan.

The HUD now presents all eight steps in PL/EN/FR/DE/ES/NL. A first-turn owned
unit/city selection opens the guide; later turns offer explicit help. Completed,
disabled and minimized guides remain reopenable. The interface explains where
to inspect authoritative goals and previews without copying victory thresholds
or recommending orders from client-side rules.

Highlight rectangles are measured from the mounted selection, resource strip,
menu, research and turn controls. They follow resizing and safe areas and vanish
when a target is absent. Measurement runs after layout changes, without a timer
or idle ticker. The callout scrolls at increased text sizes and gives keyboard
and gamepad input to its popup region; Escape/B minimizes it. Other HUD panels,
private handoff, AI processing, network blocking, movement, turn submission,
terminal games and replay suppress the guide.

UI validation: 56 focused tests including the localization suite cover eight
steps, no command dispatch, keyboard/gamepad cancellation, private Hotseat
recipient changes, replay, route replacement, first-turn ownership and new
sessions. All steps fit six locales at 200% text in 390×844, 844×390 and 1024×768;
labeled tap targets, safe areas, resize/removal and idle scheduling pass. Three
widget goldens (PL phone, DE tablet, EN desktop) were visually inspected. They
show the resource bar and guide in isolation, not native whole-map/device QA.

Full package validation: 1845 Flutter tests pass; Flutter analysis, Dart/Rust
architecture and client dependency gates pass with unchanged complexity debt.
Client API 41 and engine behavior 4 are unchanged by this presentation stage.
