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

The core entry point is the first stage. Client API transport and the illustrated
city panel are tracked separately in the parity plan.
