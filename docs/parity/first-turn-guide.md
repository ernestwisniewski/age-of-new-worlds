# First-turn guide

Reference: `flame_4x` first-turn coachmarks and their eight presentation steps:
selection, resources, menu, orders, research, city, next action and end turn.
The guide explains controls. Engine availability, movement, production, research
and victory policies remain authoritative. Reference copy with fixed victory
thresholds must be replaced by a link to the projected objective information.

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
architecture gate pass without increasing debt. The HUD overlay, localization,
input routing and accessibility verification are the next implementation stage.
