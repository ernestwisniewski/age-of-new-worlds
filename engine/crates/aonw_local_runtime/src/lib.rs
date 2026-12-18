//! Lifecycle boundary for one deterministic local game session.

#![forbid(unsafe_code)]

mod client_protocol;
mod command_dispatch;
mod persistence;
mod persistence_error;
mod persistence_file;
mod persistence_validation;
mod prepared_world;
mod query_cache;
mod query_dispatch;
mod session;
mod turn_dispatch;

pub use aonw_contract_mapping::{CityFoundingOptionsRequest, CityFoundingPreview};
pub use aonw_projection::{
    CityFoundingDraftView, OwnedCityDetailsView, OwnedUnitDetailsView, PendingActionView,
    PlayerArtifactLocationView, PlayerArtifactView, PlayerCityView, PlayerDiplomacyView,
    PlayerDiplomaticMessageView, PlayerDiplomaticProposalView, PlayerDiplomaticRelationView,
    PlayerFieldImprovementView, PlayerResourceTradeAgreementView, PlayerRoadView,
    PlayerTurnLifecycleView, PlayerUnitView, PlayerViewSnapshot,
};
pub use client_protocol::ClientProtocol;
pub use command_dispatch::{
    ArtifactCommandRequest, AttackHexRequest, AutoExploreUnitRequest,
    CancelResearchSelectionRequest, CommandResult, DetachTroopRequest, DiplomacyRequest,
    FoundCityRequest, MerchantCityRequest, MoveUnitRequest, PlayerViewPatch,
    ProductionCommandRequest, SelectCityExpansionHexRequest, SelectTechnologyRequest,
    ToggleWorkedHexRequest, UnitActionRequest, WorkerImprovementRequest, WorkerUnitRequest,
};
pub use persistence::{PersistenceError, ReplayVerification};
pub use persistence_file::{PersistenceFileError, PersistenceFileStore, PersistenceRestoreSource};
pub use query_cache::QueryCacheStats;
pub use query_dispatch::{
    AutoExploreOptionView, CityExpansionOptionsRequest, CityPlanningRequest,
    CityWorkedHexOptionsRequest, CityYieldRequest, CombatPreviewRequest, DetachmentOptionView,
    DiplomacyHistoryRequest, EmpireOverviewRequest, HexInspectionRequest, MerchantDestinationView,
    MovementStepView, PendingTurnActionsRequest, ProductionDetailsRequest,
    ProductionOptionsRequest, ReachableRequest, ReachableResult, ReachableTileView,
    ResearchOptionsRequest, ResourceTradeOffersRequest, RoutePlanRequest, RoutePlanResult,
    RuntimeQuery, RuntimeQueryResult, StrategicResourceProjectionRequest, UnitActionOptionsRequest,
    UnitLogisticsOptionsRequest, UnitLogisticsOptionsResult, WorkerOptionsRequest,
};
pub use session::{
    ActorHandoffError, AiRuntimeProfile, AiTurnDriver, AiTurnError, AiTurnExecution, LocalRuntime,
    MAX_AI_TURN_COMMAND_BUDGET, ObservedAiTurn, OpenSession, OpenSessionError, ReplayFrame,
    RuntimeCapabilities, RuntimeError, SessionStamp,
};
pub use turn_dispatch::{
    FinalizeTimedOutTurnRequest, KickParticipantRequest, ResignParticipantRequest,
    TurnCommandRequest,
};
