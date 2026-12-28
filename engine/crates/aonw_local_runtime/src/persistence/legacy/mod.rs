//! Reconstruct untagged behavior-5 command receipts for replay verification.
//!
//! Historical fields never enter a live snapshot, replay frame or command.
//! The serialized field order and the inclusion of each optional delta are
//! part of the digest, so both sides are compared using the original models.

mod economy;
mod improvements;
mod research;
mod victory;

use aonw_contract_mapping::{encode_player_victory, encode_turn_lifecycle};
use aonw_contracts::client::{
    CityFoundingDraftViewDto, ClientCommandOutcomeDto, ClientEventDto, ClientEvidenceDto,
    ClientSessionStampDto, PendingActionViewDto, PlayerArtifactViewDto, PlayerCityViewDto,
    PlayerDiplomacyViewDto, PlayerFogViewDto, PlayerTurnLifecycleViewDto, PlayerUnitViewDto,
    RoadViewDto,
};
use aonw_contracts::{CoordinateDto, GameOutcomeDto, TurnModeDto};
use aonw_projection::{PendingActionView, PlayerViewSnapshot};
use serde::Serialize;

use crate::CommandResult;
use crate::client_protocol::{encode_command_result, encoded_result_hash};
use crate::session::Session;

use self::improvements::Improvement;
use self::research::Research;
use self::victory::LegacyVictory;

pub(super) struct HistoricalView {
    snapshot: PlayerViewSnapshot,
    improvements: Vec<Improvement>,
    roads: Vec<RoadViewDto>,
}

impl HistoricalView {
    // Capture prior visibility before dispatch only for historical entries.
    pub(super) fn for_receipt(session: &Session, hash: &str) -> Option<Self> {
        (hash.len() == 64
            && hash
                .bytes()
                .all(|byte| matches!(byte, b'0'..=b'9' | b'a'..=b'f')))
        .then(|| Self::capture(session))
    }

    fn capture(session: &Session) -> Self {
        Self {
            snapshot: session.projection().snapshot(session.stamp()),
            improvements: improvements::project(session),
            roads: improvements::project_roads(session),
        }
    }

    fn victory(&self) -> LegacyVictory {
        victory::project(
            self.snapshot.recipient_player_id().as_str(),
            &encode_player_victory(self.snapshot.victory()),
        )
    }

    // Before the lifecycle split, the recorded value included the recipient's
    // pending selection. Only a reversible skip left that value unchanged.
    fn original_lifecycle(&self) -> PlayerTurnLifecycleViewDto {
        let mut turn = encode_turn_lifecycle(*self.snapshot.turn_lifecycle());
        if !matches!(
            self.snapshot.pending_action(),
            None | Some(PendingActionView::UnitTurnSkip { .. })
        ) {
            turn.can_end_turn = false;
        }
        turn
    }

    pub(super) fn receipt_hash(
        &self,
        session: &Session,
        result: &CommandResult,
        expected: &str,
    ) -> String {
        let after = Self::capture(session);
        let mut receipt = self.command(result, &after);
        let hash = encoded_result_hash(&receipt, "");
        if hash == expected {
            return hash;
        }
        let previous = self.original_lifecycle();
        let current = after.original_lifecycle();
        let original = (previous != current).then_some(current);
        if receipt.view_patch.turn_lifecycle == original {
            return hash;
        }
        receipt.view_patch.turn_lifecycle = original;
        encoded_result_hash(&receipt, "")
    }

    fn command(&self, result: &CommandResult, after: &Self) -> Command {
        let command = encode_command_result(result);
        let patch = command.view_patch;
        let research = research::project(after.snapshot.research());
        let victory = after.victory();
        let (upserted_field_improvements, removed_field_improvement_coordinates) =
            improvements::patch(&self.improvements, &after.improvements);
        let (upserted_roads, removed_road_coordinates) =
            improvements::road_patch(&self.roads, &after.roads);
        Command {
            stamp: command.stamp,
            outcome: command.outcome,
            events: command.events,
            evidence: legacy_evidence(command.evidence),
            view_patch: Patch {
                from_revision: patch.from_revision,
                to_revision: patch.to_revision,
                turn: patch.turn,
                turn_mode: patch.turn_mode,
                fog: patch.fog,
                economy: patch.economy.map(Into::into),
                research: (research::project(self.snapshot.research()) != research)
                    .then_some(research),
                victory: (self.victory() != victory).then_some(victory),
                turn_lifecycle: patch.turn_lifecycle,
                outcome: patch.outcome,
                upserted_units: patch.upserted_units,
                removed_unit_ids: patch.removed_unit_ids,
                upserted_cities: patch.upserted_cities,
                removed_city_ids: patch.removed_city_ids,
                upserted_artifacts: patch.upserted_artifacts,
                removed_artifact_ids: patch.removed_artifact_ids,
                upserted_field_improvements,
                removed_field_improvement_coordinates,
                upserted_roads,
                removed_road_coordinates,
                pending_action: patch.pending_action,
                city_founding_draft: patch.city_founding_draft,
                diplomacy: patch.diplomacy,
            },
        }
    }
}

// Untagged receipts recorded agreements after diplomacy. Restore that
// ordering only in the verification copy. Live evidence and playback frames
// describe the actual order used by the current turn kernel.
fn legacy_evidence(mut evidence: Option<ClientEvidenceDto>) -> Option<ClientEvidenceDto> {
    if let Some(ClientEvidenceDto::TurnKernel { processors, .. }) = &mut evidence
        && let Some(start) = processors.iter().position(|name| name == "agreements")
        && let Some(end) = processors.iter().position(|name| name == "diplomacy")
        && start < end
    {
        processors[start..=end].rotate_left(1);
    }
    evidence
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct Command {
    stamp: ClientSessionStampDto,
    outcome: ClientCommandOutcomeDto,
    events: Vec<ClientEventDto>,
    evidence: Option<ClientEvidenceDto>,
    view_patch: Patch,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct Patch {
    from_revision: u64,
    to_revision: u64,
    turn: u32,
    turn_mode: TurnModeDto,
    fog: Option<PlayerFogViewDto>,
    economy: Option<economy::Economy>,
    research: Option<Research>,
    victory: Option<LegacyVictory>,
    turn_lifecycle: Option<PlayerTurnLifecycleViewDto>,
    outcome: Option<GameOutcomeDto>,
    upserted_units: Vec<PlayerUnitViewDto>,
    removed_unit_ids: Vec<String>,
    upserted_cities: Vec<PlayerCityViewDto>,
    removed_city_ids: Vec<String>,
    upserted_artifacts: Vec<PlayerArtifactViewDto>,
    removed_artifact_ids: Vec<String>,
    upserted_field_improvements: Vec<Improvement>,
    removed_field_improvement_coordinates: Vec<CoordinateDto>,
    upserted_roads: Vec<RoadViewDto>,
    removed_road_coordinates: Vec<CoordinateDto>,
    pending_action: Option<PendingActionViewDto>,
    city_founding_draft: Option<CityFoundingDraftViewDto>,
    diplomacy: Option<PlayerDiplomacyViewDto>,
}
