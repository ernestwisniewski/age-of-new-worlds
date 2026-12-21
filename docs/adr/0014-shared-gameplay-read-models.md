# ADR 0014: Shared gameplay decisions and local turn continuation

- Status: Accepted, superseded by [ADR 0015](0015-unit-order-priority.md) for toolbar priority and [ADR 0016](0016-recipient-queries-and-ui-policy.md) for end-turn presentation
- Date: 2026-09-26
- Implementation: Implemented

## Context

Flutter reconstructed end-turn affordances and founding capabilities, repeated
resource and production policy in transport validators, and selected local
participants from its setup roster. Worker automation maintained a separate
yield table and mistook automatically worked population tiles for unworked land.
These choices made behavior depend on the client or on how a tile was selected.

## Decision

This implements ADR 0008 for Flutter and the Rust engine. Godot integration is
explicitly outside this change.

| Responsibility | Owner |
| --- | --- |
| Tile output, worker bonus and displaced passive output | `aonw_engine::economy::tile_output` |
| Strategic weights and deterministic tie breaking | Worker planner |
| End-turn presentation policy and owned-unit action affordances | Engine rules, published by recipient projection |
| Artifact excavation/storage preconditions | Artifact rules shared by commands and affordances |
| Next active local participant and AI recipient restoration | `aonw_local_runtime` |
| Frame playback, cancellation on navigation and private handoff curtain | Flutter application/presentation |
| Wire shape, references, nonnegative quantities, order and sum consistency | Client infrastructure/SDK |
| Resource extraction policy and production eligibility | Engine; never inferred by Flutter validators |
| City net output and effective territory capacity | Authoritative `CityEconomyDetails` query |

`canEndTurn` is an engine-owned presentation policy. It does not introduce a new
command rejection or make pending interactions part of end-turn command legality.
An undoable unit skip permits end turn. `canOfferCityFounding` describes the unit's
capability; the existing founding query still validates the site and territory.
Excavation and storage affordances reuse command preconditions without performing
mutations. Private affordances are absent from foreign units.

`nextLocalParticipant(afterPlayerId)` reads the canonical roster and current turn
lifecycle. It skips removed and finished/submitted participants and returns no
participant after the match ends. It does not switch the recipient. Flutter asks
again after each completed AI turn, retaining bounded command execution and the
existing effect playback. Explicit human handoff remains a separate operation so
the client can cover the map with its privacy curtain.

`advanceAiTurn` restores its original observing recipient on success, incomplete
execution, and driver failure. It preserves executed commands and replay history;
this is recipient cleanup, not a transaction rollback. A poisoned session can
still prevent restoration and must be reopened.

## Compatibility

Client API 34 requires the new affordance fields and local continuation operation.
Engine behavior 3 identifies the corrected worker scoring and the new recipient
projection hashes recorded in replays. Existing behavior-2 archives are rejected
by the existing persistence identity check. The save/replay JSON schema and
canonical command shapes are unchanged. Native Flutter artifacts
must be rebuilt with the matching SDK.

## Scope

UI selection correlation, localization, asset paths and map thumbnails remain
client concerns. Recipient cache integrity checks remain at the transport boundary.
This change does not add a general diplomacy quote API or a runtime scenario
catalog. Existing commands still provide final validation for those workflows.

## Verification

Regression coverage includes population selection parity in worker automation,
end-turn skip semantics, artifact command/affordance agreement, local participant
selection, recipient restoration on failed AI turns, strict protocol decoding,
Flutter action rendering, and deferred panel refresh during AI frame playback.
Architecture budgets are tightened where extraction removes existing debt.
