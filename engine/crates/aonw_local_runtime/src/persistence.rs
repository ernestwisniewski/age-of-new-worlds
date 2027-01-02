use std::sync::Arc;

use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_contract_mapping::{decode_game_state, encode_game_state};
use aonw_contracts::{
    CoordinateDto, MAX_REPLAY_ENTRY_COUNT, MAX_REPLAY_LOG_JSON_BYTES, MAX_REPLAY_SEGMENT_COUNT,
    PERSISTENCE_FORMAT_VERSION, ReplayContextDto, ReplayEntryDto, ReplayLogDto, ReplayRecordDto,
    ReplayResultDto, ReplaySegmentDto, ReplaySystemCommandDto, SaveGameDto,
};
use aonw_domain::{CityId, PlayerId, UnitId, UtcTimestamp};
use aonw_engine::GameEngine;

pub use crate::persistence_error::PersistenceError;
use crate::persistence_validation::validate_save_header;
use crate::session::Session;
use crate::{
    ArtifactCommandRequest, AttackHexRequest, AutoExploreUnitRequest,
    CancelResearchSelectionRequest, CommandResult, DetachTroopRequest, DiplomacyRequest,
    FinalizeTimedOutTurnRequest, FoundCityRequest, KickParticipantRequest, LocalRuntime,
    MerchantCityRequest, MoveUnitRequest, OpenSession, ProductionCommandRequest,
    ResignParticipantRequest, SelectCityExpansionHexRequest, SelectTechnologyRequest, SessionStamp,
    ToggleWorkedHexRequest, TurnCommandRequest, UnitActionRequest, WorkerImprovementRequest,
    WorkerUnitRequest,
};

mod evidence;
mod legacy;
mod player_decode;
mod recorded_size;
mod verification;

use evidence::{encode_event, encode_evidence};
use player_decode::decode_command;
use recorded_size::json_bytes;
pub(crate) use verification::{verify_entry, verify_replay};

pub(crate) use aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT;
const REPLAY_RECORDER_PAYLOAD_BYTES: usize = MAX_REPLAY_LOG_JSON_BYTES - 4 * 1024 * 1024;

/// Result of deterministic replay verification.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct ReplayVerification {
    /// Number of commands verified.
    pub entry_count: usize,
    /// Final authoritative session identity.
    pub final_stamp: SessionStamp,
    /// Final authoritative event offset.
    pub final_event_offset: u64,
}

#[derive(Clone, Debug)]
pub(crate) struct ReplayRecorder {
    completed_segments: Vec<Arc<RecordedSegment>>,
    current: RecordedSegment,
}

// Forked sessions append independently but share the immutable world at the
// start of the segment. Only an export needs a complete, owned segment DTO.
#[derive(Clone, Debug)]
struct RecordedSegment {
    checkpoint: Arc<ReplaySegmentDto>,
    entries: Vec<ReplayEntryDto>,
    bytes: usize,
}

impl RecordedSegment {
    fn new(mut checkpoint: ReplaySegmentDto) -> Self {
        let bytes = json_bytes(&checkpoint);
        let entries = core::mem::take(&mut checkpoint.entries);
        Self {
            checkpoint: Arc::new(checkpoint),
            entries,
            bytes,
        }
    }

    fn to_dto(&self) -> ReplaySegmentDto {
        ReplaySegmentDto {
            entries: self.entries.clone(),
            ..self.checkpoint.as_ref().clone()
        }
    }
}

impl ReplayRecorder {
    pub(crate) fn new(
        state: &aonw_domain::GameState,
        digest: aonw_engine::StateDigest,
        event_offset: u64,
    ) -> Self {
        let current_segment = Self::checkpoint(state, digest, event_offset, Vec::new());
        Self::with_checkpoint(current_segment)
    }

    pub(crate) fn with_checkpoint(current_segment: ReplaySegmentDto) -> Self {
        Self {
            completed_segments: Vec::new(),
            current: RecordedSegment::new(current_segment),
        }
    }

    pub(crate) fn is_full(&self) -> bool {
        self.current_entry_count() >= MAX_REPLAY_ENTRY_COUNT
    }

    pub(crate) fn checkpoint(
        state: &aonw_domain::GameState,
        digest: aonw_engine::StateDigest,
        event_offset: u64,
        initial_activity_histories: Vec<aonw_contracts::activity::ActivityHistoryDto>,
    ) -> ReplaySegmentDto {
        ReplaySegmentDto {
            initial_state: encode_game_state(state),
            initial_activity_histories,
            initial_state_digest: digest.to_string(),
            initial_event_offset: event_offset,
            entries: Vec::new(),
        }
    }

    pub(crate) fn rollover(&mut self, checkpoint: ReplaySegmentDto) {
        let completed = core::mem::replace(&mut self.current, RecordedSegment::new(checkpoint));
        self.completed_segments.push(Arc::new(completed));
        self.trim_completed();
    }

    /// Returns false when the session must start a fresh post-command checkpoint.
    #[must_use]
    pub(crate) fn try_push(&mut self, entry: ReplayEntryDto) -> bool {
        // Keep the existing conservative comma allowance even for the first entry.
        let entry_bytes = json_bytes(&entry).saturating_add(1);
        let bytes = self.current.bytes.saturating_add(entry_bytes);
        if bytes > REPLAY_RECORDER_PAYLOAD_BYTES {
            return false;
        }
        self.current.entries.push(entry);
        self.current.bytes = bytes;
        self.trim_completed();
        true
    }

    pub(crate) fn current_entry_count(&self) -> usize {
        self.current.entries.len()
    }

    fn archive_bytes(&self) -> usize {
        self.completed_segments
            .iter()
            .map(|segment| segment.bytes)
            .fold(self.current.bytes, usize::saturating_add)
    }

    fn trim_completed(&mut self) {
        while (self.completed_segments.len() + 1 > MAX_REPLAY_SEGMENT_COUNT
            || self.archive_bytes() > REPLAY_RECORDER_PAYLOAD_BYTES)
            && !self.completed_segments.is_empty()
        {
            self.completed_segments.remove(0);
        }
    }

    fn to_dto(&self, session: &Session) -> ReplayLogDto {
        let mut segments = Vec::with_capacity(self.completed_segments.len() + 1);
        segments.extend(
            self.completed_segments
                .iter()
                .map(|segment| segment.to_dto()),
        );
        segments.push(self.current.to_dto());
        ReplayLogDto {
            format_version: PERSISTENCE_FORMAT_VERSION,
            behavior_fingerprint: ENGINE_BEHAVIOR_FINGERPRINT.to_owned(),
            map_id: session.map().map_id().to_owned(),
            map_hash: session.stamp().map_hash.to_string(),
            ruleset_id: session.ruleset().ruleset_id().to_owned(),
            ruleset_hash: session.stamp().ruleset_hash.to_string(),
            actor_player_id: session.actor().as_str().to_owned(),
            segments,
        }
    }
}

impl LocalRuntime {
    /// Serializes a complete canonical save document.
    ///
    /// # Errors
    ///
    /// Returns an error when no session is open or serialization fails.
    pub fn export_save_json(&self) -> Result<String, PersistenceError> {
        let session = self.session_ref().map_err(PersistenceError::Runtime)?;
        let dto = SaveGameDto {
            format_version: PERSISTENCE_FORMAT_VERSION,
            behavior_fingerprint: ENGINE_BEHAVIOR_FINGERPRINT.to_owned(),
            map_id: session.map().map_id().to_owned(),
            map_hash: session.stamp().map_hash.to_string(),
            ruleset_id: session.ruleset().ruleset_id().to_owned(),
            ruleset_hash: session.stamp().ruleset_hash.to_string(),
            actor_player_id: session.actor().as_str().to_owned(),
            event_offset: session.event_offset(),
            state_digest: session.stamp().state_digest.to_string(),
            state: encode_game_state(session.state()),
            activity_histories: session.activity_checkpoint(),
        };
        dto.to_json()
            .map_err(|error| PersistenceError::Serialize(error.to_string()))
    }

    /// Transactionally opens a strict canonical save against supplied content.
    ///
    /// # Errors
    ///
    /// Returns an error for incompatible content, behavior, state, or JSON.
    pub fn open_save_json(
        &mut self,
        map: MapDefinition,
        ruleset: RulesetDefinition,
        input: &str,
    ) -> Result<SessionStamp, PersistenceError> {
        let save = SaveGameDto::from_json(input).map_err(PersistenceError::Codec)?;
        validate_save_header(&save, &map, &ruleset)?;
        let state = decode_game_state(save.state).map_err(PersistenceError::State)?;
        if GameEngine::state_digest(&state).to_string() != save.state_digest {
            return Err(PersistenceError::StateDigestMismatch);
        }
        let actor = PlayerId::new(save.actor_player_id).map_err(PersistenceError::InvalidActor)?;
        let request = OpenSession::from_state(map, ruleset, state, actor)
            .with_event_offset(save.event_offset);
        let mut candidate = Self::default();
        let stamp = candidate.open(request).map_err(PersistenceError::Open)?;
        candidate.restore_activity_checkpoint(save.activity_histories)?;
        *self = candidate;
        Ok(stamp)
    }

    /// Serializes the bounded deterministic replay segment for the open session.
    ///
    /// # Errors
    ///
    /// Returns an error when no session is open or serialization fails.
    pub fn export_replay_json(&self) -> Result<String, PersistenceError> {
        let session = self.session_ref().map_err(PersistenceError::Runtime)?;
        session
            .replay()
            .to_dto(session)
            .to_json()
            .map_err(|error| PersistenceError::Serialize(error.to_string()))
    }

    /// Replays and verifies every command against exact recorded outcomes.
    ///
    /// # Errors
    ///
    /// Returns an error for incompatible content, state, context, or output.
    pub fn verify_replay_json(
        map: MapDefinition,
        ruleset: RulesetDefinition,
        input: &str,
    ) -> Result<ReplayVerification, PersistenceError> {
        verify_replay(map, ruleset, input)
    }
}

pub(crate) fn replay_entry(
    session: &Session,
    record: ReplayRecordDto,
    before: ReplayContextDto,
    result: &CommandResult,
) -> ReplayEntryDto {
    ReplayEntryDto {
        index: u64::try_from(session.replay().current_entry_count())
            .expect("bounded replay entry count fits u64"),
        context: before,
        record,
        result: replay_result(result, session),
    }
}

pub(crate) fn replay_context(session: &Session, actor: Option<&PlayerId>) -> ReplayContextDto {
    let stamp = session.stamp();
    ReplayContextDto {
        actor_player_id: actor.map(|player| player.as_str().to_owned()),
        map_hash: stamp.map_hash.to_string(),
        ruleset_hash: stamp.ruleset_hash.to_string(),
        state_digest: stamp.state_digest.to_string(),
        event_offset: session.event_offset(),
    }
}

fn replay_result(result: &CommandResult, session: &Session) -> ReplayResultDto {
    ReplayResultDto {
        accepted: result.is_accepted(),
        rejection: result.rejection.map(|code| code.as_str().to_owned()),
        revision: result.stamp.revision.get(),
        state_digest: result.stamp.state_digest.to_string(),
        events: result.events.iter().map(encode_event).collect(),
        evidence: result.evidence.as_ref().map(encode_evidence),
        event_offset: session.event_offset(),
        recipient_result_hash: crate::client_protocol::recipient_result_hash(result),
    }
}

enum ReplayRuntimeCommand {
    CancelResearchSelection(CancelResearchSelectionRequest),
    SelectTechnology(SelectTechnologyRequest),
    Diplomacy(DiplomacyRequest),
    Artifact(ArtifactCommandRequest),
    FoundCity(FoundCityRequest),
    ToggleWorkedHex(ToggleWorkedHexRequest),
    SelectCityExpansionHex(SelectCityExpansionHexRequest),
    Production(ProductionCommandRequest),
    SelectWorkerImprovement(WorkerImprovementRequest),
    ConfirmWorkerImprovement(WorkerImprovementRequest),
    CancelWorkerJob(WorkerUnitRequest),
    AssignWorkerToHex(WorkerUnitRequest),
    CancelWorkerAssignment(WorkerUnitRequest),
    BuildRoad(
        WorkerUnitRequest,
        Option<crate::command_dispatch::RoadDestination>,
    ),
    PlanImprovementRepair(WorkerUnitRequest, aonw_domain::HexCoord),
    AutomateWorker(WorkerUnitRequest),
    Attack(AttackHexRequest),
    Move(MoveUnitRequest),
    ReturnToSupply(MoveUnitRequest, bool),
    AutoExplore(AutoExploreUnitRequest),
    AssignMerchantRoute(MerchantCityRequest),
    MoveMerchantToCity(MerchantCityRequest),
    DetachTroop(DetachTroopRequest),
    Cancel(UnitActionRequest),
    Skip(UnitActionRequest),
    Fortify(UnitActionRequest),
    PillageRoad(UnitActionRequest),
    RepairRoad(UnitActionRequest),
    PillageImprovement(UnitActionRequest),
    RepairImprovement(UnitActionRequest),
    EndTurn(TurnCommandRequest),
    SubmitTurn(TurnCommandRequest),
    FinalizeTimedOutTurn(FinalizeTimedOutTurnRequest),
    KickParticipant(KickParticipantRequest),
    ResignParticipant(ResignParticipantRequest),
}

fn decode_record(record: &ReplayRecordDto) -> Result<ReplayRuntimeCommand, PersistenceError> {
    match record {
        ReplayRecordDto::Player { command } => decode_command(command),
        ReplayRecordDto::System { command } => decode_system_command(command),
    }
}

fn decode_found_city(
    expected_revision: u64,
    founder_unit_id: &str,
    controlled_hexes: &[CoordinateDto],
) -> Result<FoundCityRequest, PersistenceError> {
    Ok(FoundCityRequest {
        expected_revision,
        founder_unit_id: UnitId::new(founder_unit_id.to_owned())
            .map_err(PersistenceError::InvalidUnit)?,
        controlled_hexes: controlled_hexes
            .iter()
            .map(|coordinate| aonw_domain::HexCoord::new(coordinate.col, coordinate.row))
            .collect(),
    })
}

fn decode_toggle_worked_hex(
    expected_revision: u64,
    city_id: &str,
    target: CoordinateDto,
) -> Result<ToggleWorkedHexRequest, PersistenceError> {
    Ok(ToggleWorkedHexRequest {
        expected_revision,
        city_id: CityId::new(city_id.to_owned()).map_err(PersistenceError::InvalidCity)?,
        target: aonw_domain::HexCoord::new(target.col, target.row),
    })
}

fn decode_select_city_expansion_hex(
    expected_revision: u64,
    city_id: &str,
    target: CoordinateDto,
) -> Result<SelectCityExpansionHexRequest, PersistenceError> {
    Ok(SelectCityExpansionHexRequest {
        expected_revision,
        city_id: CityId::new(city_id.to_owned()).map_err(PersistenceError::InvalidCity)?,
        target: aonw_domain::HexCoord::new(target.col, target.row),
    })
}

fn decode_system_command(
    command: &ReplaySystemCommandDto,
) -> Result<ReplayRuntimeCommand, PersistenceError> {
    match command {
        ReplaySystemCommandDto::FinalizeTimedOutTurn {
            expected_revision,
            player_ids,
            skipped_player_ids,
            next_turn_started_at,
        } => Ok(ReplayRuntimeCommand::FinalizeTimedOutTurn(
            FinalizeTimedOutTurnRequest {
                expected_revision: *expected_revision,
                player_ids: decode_player_ids(player_ids)?.into_boxed_slice(),
                skipped_player_ids: decode_player_ids(skipped_player_ids)?.into_boxed_slice(),
                next_turn_started_at: next_turn_started_at
                    .as_ref()
                    .map(|value| UtcTimestamp::new(value.clone()))
                    .transpose()
                    .map_err(|error| PersistenceError::InvalidTurnTime(error.into()))?,
            },
        )),
        ReplaySystemCommandDto::KickParticipant {
            expected_revision,
            player_id,
            reason,
            timeout_streak,
        } => Ok(ReplayRuntimeCommand::KickParticipant(
            KickParticipantRequest {
                expected_revision: *expected_revision,
                player_id: PlayerId::new(player_id.clone())
                    .map_err(PersistenceError::InvalidActor)?,
                reason: reason.clone().into_boxed_str(),
                timeout_streak: *timeout_streak,
            },
        )),
        ReplaySystemCommandDto::ResignParticipant {
            expected_revision,
            player_id,
        } => Ok(ReplayRuntimeCommand::ResignParticipant(
            ResignParticipantRequest {
                expected_revision: *expected_revision,
                player_id: PlayerId::new(player_id.clone())
                    .map_err(PersistenceError::InvalidActor)?,
            },
        )),
    }
}

fn decode_player_ids(values: &[String]) -> Result<Vec<PlayerId>, PersistenceError> {
    values
        .iter()
        .cloned()
        .map(PlayerId::new)
        .map(|result| result.map_err(PersistenceError::InvalidActor))
        .collect()
}

fn decode_unit_action(
    expected_revision: u64,
    unit_id: &str,
) -> Result<UnitActionRequest, PersistenceError> {
    Ok(UnitActionRequest {
        expected_revision,
        unit_id: UnitId::new(unit_id.to_owned()).map_err(PersistenceError::InvalidUnit)?,
    })
}

fn decode_worker_unit(
    expected_revision: u64,
    unit_id: &str,
) -> Result<WorkerUnitRequest, PersistenceError> {
    Ok(WorkerUnitRequest {
        expected_revision,
        unit_id: UnitId::new(unit_id.to_owned()).map_err(PersistenceError::InvalidUnit)?,
    })
}

fn decode_merchant_city(
    expected_revision: u64,
    unit_id: &str,
    destination_city_id: &str,
) -> Result<MerchantCityRequest, PersistenceError> {
    Ok(MerchantCityRequest {
        expected_revision,
        unit_id: UnitId::new(unit_id.to_owned()).map_err(PersistenceError::InvalidUnit)?,
        destination_city_id: CityId::new(destination_city_id.to_owned())
            .map_err(PersistenceError::InvalidCity)?,
    })
}
