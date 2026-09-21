# Authoritative city economy inspection

`GameEngine::city_economy_details` inspects one controlled city at a requested
revision. It shares the checked arithmetic used by economy, research, production
and stability settlement. It neither clones nor changes canonical game state.

The ordered source rows reconcile to the returned net food, production, gold and
defense. Coordinate-level tile evidence remains available separately. Gold
includes the selected wealth project's conversion; research conversion appears
in science. Gross yields exclude percentage adjustments and population upkeep.
Food surplus and deposited food are separate: building multipliers, stability
food bonuses and growth suppression affect storage after population upkeep.

Science retains each rounding boundary for diminishing building returns and
reports the pre-artifact/wonder cap as a signed adjustment. The current standard
ruleset disables this cap. Cohesion uses the same core selection, founding-owner
fallback, hex distance and disconnected-territory charge as empire settlement.
Territory capacity includes persistent technology effects.

Growth ETA is conditional on the current deposit and growth threshold. It is at
least one settlement, including a city already above the growth threshold, and
absent when this rate cannot reach the threshold. It does not predict changes to
stability, ownership, worked fields, buildings, technology or turn-phase order.
All displayed values describe the inspected revision; a building completed before
research settlement can change science during the next actual turn.

Validation covers source reconciliation for eight stability/project combinations,
foreign/missing/stale requests, disconnected territory, captured-city core
selection, building-science rounding, stored artifacts and wonders. Integrated
turn tests compare reported food storage, production, gold and research against
settlement. The existing 246-workload performance check retains its budgets.

Client API 33 carries this inspection through the local and server adapters and
strict Dart models. Flutter displays its ordered source rows, gross/net yields,
all growth and science values, project conversion and cohesion without deriving
rates, caps, growth costs, connectivity or charges. The selected core city's name
is resolved from the same recipient projection.

The read-only economy view replaces city selection controls while open. It stays
inside the selection widget tree rather than retaining a separate route snapshot;
selection changes or invalidated inspection remove its private values. Refreshes
render the new read model. Closing restores selection, including in replay, and
never submits a gameplay command. The panel owns gamepad scrolling and B/Escape.

Presentation validation covers three viewport sizes in all six locales at 200%
text, signed corrections, distinct food surplus/deposit, halted and absent growth
estimates, missing projects, read-only access and inspection invalidation. Three
reviewed goldens cover sources, growth/science and project output. The illustrated
selection summary and completed-item inspection are described in
`city-field-map.md`; the remaining M7 panels remain separate parity work.
