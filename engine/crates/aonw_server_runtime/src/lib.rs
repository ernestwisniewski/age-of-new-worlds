//! Stateless authoritative host operations for the multiplayer protocol.

#![forbid(unsafe_code)]

mod activity;
mod activity_query;

use std::sync::Arc;

use aonw_content::{MapDocument, RulesetDefinition, ScenarioDefinition};
use aonw_contract_mapping::{
    decode_client_player_command, decode_client_player_query, decode_game_state,
    decode_match_identity, encode_client_event, encode_client_evidence, encode_client_query_result,
    encode_client_stamp, encode_command_rejection, encode_game_state, encode_player_view_patch,
    encode_player_view_snapshot, encode_recipient_evidence,
};
use aonw_contracts::client::ClientErrorDto;
use aonw_contracts::server::{
    CreateServerMatchRequestDto, PlayerCommandServerRequestDto, PlayerQueryServerRequestDto,
    PrepareServerWorldRequestDto, ProjectServerStateRequestDto, SERVER_HOST_API_VERSION,
    ServerCommandResultDto, ServerCreatedMatchDto, ServerHostErrorCodeDto,
    ServerPlayerQueryOutcomeDto, ServerProjectionResultDto, ServerRecipientOutcomeDto,
    ServerRecipientSnapshotDto, SubmitTurnServerRequestDto,
};
use aonw_domain::{GameMode, GameState, PlayerId, TurnMode};
use aonw_engine::{GameEngine, start_match};
use aonw_projection::{ProjectedView, SessionStamp};

mod host;
mod model;
mod replay;
mod system;
mod timeout;
pub use timeout::prepare_turn_timeout_dto;

pub use replay::replay_server_batch_dto;

pub use host::{
    PlayerCommandRequest, PlayerQueryRequest, apply_player_command, apply_submit_turn,
    apply_system_command, query_player,
};
pub(crate) use model::validate_state;
pub use model::{
    PreparedServerWorld, RecipientOutcome, ServerCommandOutcome, ServerHostError,
    ServerPlayerQueryError, ServerPlayerQueryOutcome, SubmitTurnRequest, SystemCommandRequest,
};
pub use system::apply_system_command_dto;

/// Failure while validating or mapping the strict current server DTO boundary.
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum ServerBoundaryError {
    /// The independently deployed caller uses another API version.
    UnsupportedApiVersion {
        /// Version supplied by the caller.
        actual: u16,
    },
    /// The strict authored map document could not be decoded.
    InvalidMapDocument(String),
    /// The strict authored scenario document could not be decoded.
    InvalidScenarioDocument(String),
    /// Immutable match identity violated a current domain invariant.
    InvalidMatchIdentity(String),
    /// A server-created match selected a non-multiplayer mode.
    UnsupportedGameMode,
    /// Scenario state and immutable identity could not form a valid match.
    MatchStartFailed(String),
    /// The request selected an unreviewed immutable ruleset.
    UnsupportedRuleset(String),
    /// Match content hashes do not match the prepared immutable world.
    ContentIdentityMismatch,
    /// Stored behavior identity is absent or incompatible with this engine.
    BehaviorFingerprintMismatch,
    /// The canonical state DTO violated a domain invariant.
    InvalidCanonicalState(String),
    /// The authenticated actor identifier was invalid.
    InvalidAuthenticatedActor(String),
    /// One opaque identity inside the player command was invalid.
    InvalidPlayerCommand(String),
    /// One trusted lifecycle command value was invalid.
    InvalidSystemCommand(String),
    /// Replay checkpoint or recorded transition does not match execution.
    ReplayMismatch,
    /// A trusted auxiliary journal did not match the canonical checkpoint.
    Activity(aonw_contract_mapping::ActivityMappingError),
    /// Stateless authoritative execution failed before persistence.
    Host(ServerHostError),
}

impl ServerBoundaryError {
    /// Returns the stable current host error code for this failure.
    #[must_use]
    pub const fn code(&self) -> ServerHostErrorCodeDto {
        match self {
            Self::UnsupportedApiVersion { .. } => ServerHostErrorCodeDto::UnsupportedApiVersion,
            Self::InvalidMapDocument(_) => ServerHostErrorCodeDto::InvalidMapDocument,
            Self::InvalidScenarioDocument(_) => ServerHostErrorCodeDto::InvalidScenarioDocument,
            Self::InvalidMatchIdentity(_) => ServerHostErrorCodeDto::InvalidMatchIdentity,
            Self::UnsupportedGameMode => ServerHostErrorCodeDto::UnsupportedGameMode,
            Self::MatchStartFailed(_) => ServerHostErrorCodeDto::MatchStartFailed,
            Self::UnsupportedRuleset(_) => ServerHostErrorCodeDto::UnsupportedRuleset,
            Self::ContentIdentityMismatch => ServerHostErrorCodeDto::ContentIdentityMismatch,
            Self::BehaviorFingerprintMismatch => {
                ServerHostErrorCodeDto::BehaviorFingerprintMismatch
            }
            Self::InvalidCanonicalState(_) => ServerHostErrorCodeDto::InvalidCanonicalState,
            Self::InvalidAuthenticatedActor(_) => ServerHostErrorCodeDto::InvalidAuthenticatedActor,
            Self::InvalidPlayerCommand(_) | Self::InvalidSystemCommand(_) => {
                ServerHostErrorCodeDto::InvalidRequest
            }
            Self::ReplayMismatch => ServerHostErrorCodeDto::ReplayMismatch,
            Self::Activity(_) => ServerHostErrorCodeDto::InvalidRequest,
            Self::Host(error) => match error {
                ServerHostError::EmptyParticipants => ServerHostErrorCodeDto::EmptyParticipants,
                ServerHostError::UnknownAuthenticatedActor(_) => {
                    ServerHostErrorCodeDto::UnknownAuthenticatedActor
                }
                ServerHostError::MapBoundsMismatch => ServerHostErrorCodeDto::MapBoundsMismatch,
                ServerHostError::OccupancyPolicyMismatch => {
                    ServerHostErrorCodeDto::OccupancyPolicyMismatch
                }
                ServerHostError::EventOffsetOverflow => ServerHostErrorCodeDto::EventOffsetOverflow,
                ServerHostError::EventBudgetExceeded { .. } => {
                    ServerHostErrorCodeDto::EventBudgetExceeded
                }
                ServerHostError::CompiledMovementMap(_)
                | ServerHostError::Projection(_)
                | ServerHostError::Engine(_)
                | ServerHostError::ActivityProjection(_) => ServerHostErrorCodeDto::EngineFailure,
            },
        }
    }
}

impl core::fmt::Display for ServerBoundaryError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        match self {
            Self::UnsupportedApiVersion { actual } => write!(
                formatter,
                "unsupported server host API version {actual}; expected {SERVER_HOST_API_VERSION}"
            ),
            Self::InvalidMapDocument(message) => {
                write!(formatter, "invalid map document: {message}")
            }
            Self::InvalidScenarioDocument(message) => {
                write!(formatter, "invalid scenario document: {message}")
            }
            Self::InvalidMatchIdentity(message) => {
                write!(formatter, "invalid match identity: {message}")
            }
            Self::UnsupportedGameMode => {
                formatter.write_str("server match identity must use multiplayer mode")
            }
            Self::MatchStartFailed(message) => {
                write!(formatter, "match start failed: {message}")
            }
            Self::UnsupportedRuleset(id) => write!(formatter, "unsupported ruleset `{id}`"),
            Self::ContentIdentityMismatch => {
                formatter.write_str("match content identity does not match prepared world")
            }
            Self::BehaviorFingerprintMismatch => {
                formatter.write_str("match behavior fingerprint does not match the current engine")
            }
            Self::InvalidCanonicalState(message) => {
                write!(formatter, "invalid canonical state: {message}")
            }
            Self::InvalidAuthenticatedActor(message) => {
                write!(formatter, "invalid authenticated actor: {message}")
            }
            Self::InvalidPlayerCommand(message) => {
                write!(formatter, "invalid player command: {message}")
            }
            Self::InvalidSystemCommand(message) => {
                write!(formatter, "invalid system command: {message}")
            }
            Self::ReplayMismatch => formatter.write_str("replay evidence does not match execution"),
            Self::Host(source) => source.fmt(formatter),
            Self::Activity(source) => source.fmt(formatter),
        }
    }
}

impl std::error::Error for ServerBoundaryError {}

/// Validates strict immutable content and prepares reusable server world data.
///
/// # Errors
///
/// Returns an error for another API version, invalid current map content, an
/// unsupported ruleset, or immutable movement compilation failure.
pub fn prepare_server_world(
    request: PrepareServerWorldRequestDto,
) -> Result<PreparedServerWorld, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    let ruleset = RulesetDefinition::standard();
    if request.ruleset_id != ruleset.ruleset_id() {
        return Err(ServerBoundaryError::UnsupportedRuleset(request.ruleset_id));
    }
    let document = MapDocument::from_json(request.map_document.as_bytes())
        .map_err(|error| ServerBoundaryError::InvalidMapDocument(error.to_string()))?;
    PreparedServerWorld::try_new(document.map().clone(), ruleset.clone())
        .map_err(|error| ServerBoundaryError::Host(ServerHostError::CompiledMovementMap(error)))
}

/// Applies one strict current DTO request and maps the all-or-nothing result.
///
/// # Errors
///
/// Returns an error before persistence for invalid identity, canonical state,
/// authenticated ownership, offset capacity, or engine failure.
pub fn apply_submit_turn_dto(
    world: PreparedServerWorld,
    request: SubmitTurnServerRequestDto,
) -> Result<ServerCommandResultDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(&world, &request.map_hash, &request.ruleset_hash)?;
    require_behavior_fingerprint(request.behavior_fingerprint.as_deref())?;
    let actor = PlayerId::new(request.authenticated_actor_player_id)
        .map_err(|error| ServerBoundaryError::InvalidAuthenticatedActor(error.to_string()))?;
    let state = decode_game_state(request.state)
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    let activity = activity::ServerActivity::restore(request.activity_histories, &state, &world)?;
    let outcome = apply_submit_turn(SubmitTurnRequest {
        state,
        world,
        authenticated_actor: actor,
        expected_revision: request.expected_revision,
        initial_event_offset: request.initial_event_offset,
    })
    .map_err(ServerBoundaryError::Host)?;
    encode_server_command_result(&outcome, activity)
}

/// Applies one strict current player-command DTO and maps the transactional result.
///
/// # Errors
///
/// Returns an error before persistence for invalid identity, command values,
/// canonical state, authenticated ownership, offset capacity, or engine failure.
pub fn apply_player_command_dto(
    world: PreparedServerWorld,
    request: PlayerCommandServerRequestDto,
) -> Result<ServerCommandResultDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(&world, &request.map_hash, &request.ruleset_hash)?;
    require_behavior_fingerprint(request.behavior_fingerprint.as_deref())?;
    let actor = PlayerId::new(request.authenticated_actor_player_id)
        .map_err(|error| ServerBoundaryError::InvalidAuthenticatedActor(error.to_string()))?;
    let state = decode_game_state(request.state)
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    let activity = activity::ServerActivity::restore(request.activity_histories, &state, &world)?;
    let request_actor = actor.clone();
    let outcome = decode_client_player_command(request.command, &actor, move |command| {
        apply_player_command(PlayerCommandRequest {
            state,
            world,
            authenticated_actor: request_actor,
            command,
            initial_event_offset: request.initial_event_offset,
        })
    })
    .map_err(|error| ServerBoundaryError::InvalidPlayerCommand(error.to_string()))?
    .map_err(ServerBoundaryError::Host)?;
    encode_server_command_result(&outcome, activity)
}

/// Executes one strict current player-query DTO in recipient context.
///
/// Query validation and deterministic rule rejections are returned as a
/// client-facing failure value. Boundary, identity, and canonical-state errors
/// remain host failures.
///
/// # Errors
///
/// Returns an error for another API version, mismatched immutable content,
/// invalid canonical state, or an unauthenticated participant identity.
pub fn query_player_dto(
    world: PreparedServerWorld,
    request: PlayerQueryServerRequestDto,
) -> Result<ServerPlayerQueryOutcomeDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(&world, &request.map_hash, &request.ruleset_hash)?;
    require_behavior_fingerprint(request.behavior_fingerprint.as_deref())?;
    let actor = PlayerId::new(request.authenticated_actor_player_id)
        .map_err(|error| ServerBoundaryError::InvalidAuthenticatedActor(error.to_string()))?;
    let state = decode_game_state(request.state)
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    if let Some(query) = aonw_contract_mapping::decode_activity_query(&request.query) {
        return activity_query::execute(&world, &state, &actor, request.activity_history, query);
    }
    let request_actor = actor.clone();
    match decode_client_player_query(request.query, move |query| {
        query_player(PlayerQueryRequest {
            state,
            world,
            authenticated_actor: request_actor,
            query,
        })
    }) {
        Err(error) => Ok(query_failure(error.code(), error)),
        Ok(Err(ServerPlayerQueryError::Query(error))) => Ok(query_failure(error.code(), error)),
        Ok(Err(ServerPlayerQueryError::Host(error))) => Err(ServerBoundaryError::Host(error)),
        Ok(Ok(outcome)) => Ok(ServerPlayerQueryOutcomeDto::Success {
            result: Box::new(encode_client_query_result(outcome.stamp, &outcome.result)),
        }),
    }
}

/// Validates and projects a strict current canonical state for every participant.
///
/// This is used when a match is created so the database can store only
/// recipient-safe initial snapshots for reconnect and resynchronization.
///
/// # Errors
///
/// Returns an error for another API version, mismatched immutable identity, an
/// invalid canonical state, or state/content invariant mismatch.
pub fn project_server_state_dto(
    world: &PreparedServerWorld,
    request: ProjectServerStateRequestDto,
) -> Result<ServerProjectionResultDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(world, &request.map_hash, &request.ruleset_hash)?;
    require_behavior_fingerprint(request.behavior_fingerprint.as_deref())?;
    let state = decode_game_state(request.state)
        .map_err(|error| ServerBoundaryError::InvalidCanonicalState(error.to_string()))?;
    project_server_state(world, &state)
}

/// Constructs one new multiplayer match from authored content and immutable identity.
///
/// # Errors
///
/// Returns an error for invalid current content, another API version, a
/// non-multiplayer identity, or a state that cannot satisfy engine invariants.
pub fn create_server_match_dto(
    world: &PreparedServerWorld,
    request: CreateServerMatchRequestDto,
) -> Result<ServerCreatedMatchDto, ServerBoundaryError> {
    require_api_version(request.api_version)?;
    validate_content_identity(world, &request.map_hash, &request.ruleset_hash)?;
    let compiled = world.compiled();
    let scenario = ScenarioDefinition::from_json(
        request.scenario_document.as_bytes(),
        compiled.map(),
        compiled.ruleset(),
    )
    .map_err(|error| ServerBoundaryError::InvalidScenarioDocument(error.to_string()))?;
    let identity = decode_match_identity(request.match_identity)
        .map_err(|error| ServerBoundaryError::InvalidMatchIdentity(error.to_string()))?;
    if identity.game_mode() != GameMode::Multiplayer
        || identity.turn_mode() != TurnMode::Simultaneous
    {
        return Err(ServerBoundaryError::UnsupportedGameMode);
    }
    let seed = scenario
        .bootstrap_for_match(compiled.map(), compiled.ruleset(), &identity)
        .map_err(|error| ServerBoundaryError::InvalidScenarioDocument(error.to_string()))?;
    let state = start_match(seed, compiled.map(), identity, request.fog_enabled)
        .map_err(|error| ServerBoundaryError::MatchStartFailed(error.to_string()))?;
    let projection = project_server_state(world, &state)?;
    Ok(ServerCreatedMatchDto {
        behavior_fingerprint: aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT.to_owned(),
        state: encode_game_state(&state),
        projection,
    })
}

fn project_server_state(
    world: &PreparedServerWorld,
    state: &GameState,
) -> Result<ServerProjectionResultDto, ServerBoundaryError> {
    validate_state(state, world).map_err(ServerBoundaryError::Host)?;
    let stamp = SessionStamp {
        revision: state.revision(),
        state_digest: GameEngine::state_digest(state),
        map_hash: world.map_hash(),
        ruleset_hash: world.ruleset_hash(),
    };
    let recipients = state
        .match_lifecycle()
        .identity()
        .participants()
        .iter()
        .map(|participant| {
            let recipient = participant.id().clone();
            let snapshot = ProjectedView::try_for_recipient(
                state,
                Arc::new(recipient.clone()),
                world.compiled().map(),
                world.compiled().ruleset(),
            )
            .map_err(ServerHostError::Projection)?
            .snapshot(stamp);
            Ok(ServerRecipientSnapshotDto {
                recipient_player_id: recipient.as_str().to_owned(),
                snapshot: encode_player_view_snapshot(&snapshot),
            })
        })
        .collect::<Result<Vec<_>, ServerHostError>>()
        .map_err(ServerBoundaryError::Host)?;
    Ok(ServerProjectionResultDto {
        stamp: encode_client_stamp(stamp),
        recipients,
    })
}

fn require_api_version(actual: u16) -> Result<(), ServerBoundaryError> {
    if actual == SERVER_HOST_API_VERSION {
        Ok(())
    } else {
        Err(ServerBoundaryError::UnsupportedApiVersion { actual })
    }
}

fn require_behavior_fingerprint(actual: Option<&str>) -> Result<(), ServerBoundaryError> {
    if actual == Some(aonw_engine::ENGINE_BEHAVIOR_FINGERPRINT) {
        Ok(())
    } else {
        Err(ServerBoundaryError::BehaviorFingerprintMismatch)
    }
}

fn validate_content_identity(
    world: &PreparedServerWorld,
    map_hash: &str,
    ruleset_hash: &str,
) -> Result<(), ServerBoundaryError> {
    if map_hash == world.map_hash().to_string() && ruleset_hash == world.ruleset_hash().to_string()
    {
        Ok(())
    } else {
        Err(ServerBoundaryError::ContentIdentityMismatch)
    }
}

fn encode_server_command_result(
    outcome: &ServerCommandOutcome,
    activity: activity::ServerActivity,
) -> Result<ServerCommandResultDto, ServerBoundaryError> {
    let mut histories = activity.advance(outcome)?;
    Ok(ServerCommandResultDto {
        state: encode_game_state(&outcome.state),
        rejection: outcome.rejection.map(encode_command_rejection),
        events: outcome.events.iter().map(encode_client_event).collect(),
        evidence: outcome.evidence.as_ref().map(encode_client_evidence),
        stamp: encode_client_stamp(outcome.stamp),
        initial_event_offset: outcome.initial_event_offset,
        final_event_offset: outcome.final_event_offset,
        recipients: outcome
            .recipients
            .iter()
            .map(|recipient| ServerRecipientOutcomeDto {
                activity_history: histories
                    .remove(&recipient.recipient_player_id)
                    .expect("validated recipient set"),
                recipient_player_id: recipient.recipient_player_id.as_str().to_owned(),
                snapshot: encode_player_view_snapshot(&recipient.snapshot),
                patch: encode_player_view_patch(&recipient.patch),
                events: recipient.events.iter().map(encode_client_event).collect(),
                evidence: outcome.evidence.as_ref().and_then(|evidence| {
                    encode_recipient_evidence(evidence, &recipient.disclosure)
                }),
            })
            .collect(),
    })
}

fn query_failure(code: &str, error: impl core::fmt::Display) -> ServerPlayerQueryOutcomeDto {
    ServerPlayerQueryOutcomeDto::Failure {
        error: ClientErrorDto {
            code: code.to_owned(),
            message: error.to_string(),
        },
    }
}
