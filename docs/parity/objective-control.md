# Authoritative objective control

Client API 35 supplies `unknown`, `neutral`, `contested`, `holding` or `completed`
with every map objective's recipient projection. Turn settlement and projection
share the same allocation-free occupancy classifier: cities controlling the site
and units on it count by distinct participant, regardless of diplomatic relation.
Settlement supplies its updated units; inspection reads the current state.

A visible site with one controller reports that participant immediately, including
zero settled turns after a change of control. It only retains a stored hold count
whose participant matches the current controller. Completion requires that count
to meet the authored threshold. Neutral and contested sites disclose neither a
controller nor a stale count. Neither read operation changes canonical state.

An undiscovered or discovered-but-invisible site always reports `unknown`, no
controller and zero turns. A previously recorded own hold does not justify
disclosing current hidden occupancy or contestation. Repeated occupancy by the
same participant does not cause a contest. Existing turn rewards, event timing
and canonical save schema remain unchanged.

The typed DTO and Dart parser require a status and reject contradictory disclosure.
The Flutter transport boundary also checks completion against the authored
threshold. Flutter localizes the supplied status and numbers. The
[map layer](../../clients/aonw_flutter/lib/game/map/objective_map_layer.dart)
omits hidden sites and draws only the site type for a remembered location.
It uses current progress and offsets the badge for an occupying unit only
while the site is visible. Flutter chooses the artwork, colors and pulse.
The global objective panel and city inspection share one card. The city associates authored
coordinates with its own disclosed center and territory; foreign city inspection
does not infer private territory or a controller from surrounding units.

City details use the common bounded inspection panel and remain available in
read-only sessions. Closing restores selection. Revision refresh updates progress;
loss of city inspection clears the panel. No game command or extra objective query
is sent by opening it.

Behavior identity advances to 4 because persisted replay evidence includes hashes
of recipient responses. A new objective status changes those hashes. The existing
compatibility gate rejects older behavior identities before replacing an active
session; it does not attempt to reinterpret previous evidence. Native Flutter and
server libraries must be rebuilt with API 35. Godot is outside this migration.

Coverage includes live ownership changes, neutral and contested sites, threshold
crossing, hidden own and foreign control, strict JSON, projection patches,
save/replay, six translations at 200% text and three screen sizes. Golden images
cover both the global panel and city inspection.
