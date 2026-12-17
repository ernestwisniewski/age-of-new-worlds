//! Recipient-safe client protocol shared by native adapters.

mod codec;
mod map;
mod request;
mod response;

pub use crate::MapObjectiveTypeDto;
pub use codec::{ClientCodecError, MAX_CLIENT_REQUEST_JSON_BYTES, MAX_CLIENT_RESPONSE_JSON_BYTES};
pub use map::{
    MapGridLayoutDto, MapObjectiveViewDto, MapResourceDto, MapTerrainDto, MapTileViewDto,
    MapViewDto,
};
pub use request::{
    ClientAiRuntimeProfileDto, ClientCommandDto, ClientFogModeDto, ClientQueryDto,
    ClientRequestBodyDto, ClientRequestDto,
};
pub use response::{
    ActiveUnitOrderDto, ActiveUnitOrderKindDto, ActivityTimelinePointDto, AutoExploreOptionDto,
    BuildingProductionDetailsDto, CityArchitectureProfileDto, CityExpansionCandidateDto,
    CityFoundingDraftViewDto, CityFoundingJobViewDto, CitySpecializationOptionDto,
    CityYieldContributionDto, CityYieldContributionKindDto, ClientCommandOutcomeDto,
    ClientCommandRejectionCodeDto, ClientCommandResultDto, ClientErrorDto, ClientEventDto,
    ClientEvidenceDto, ClientFeatureDto, ClientLogisticsEvidenceDto, ClientOutcomeDto,
    ClientParticipantControlDto, ClientQueryResultDto, ClientReplayVerificationDto,
    ClientResponseBodyDto, ClientResponseDto, ClientSessionStampDto, CulturalVictoryProgressDto,
    DetachmentOptionDto, DiplomacyHistoryPointDto, DominationThreatDto, DominationThreatLevelDto,
    DominationVictoryProgressDto, EconomyForecastDto, EmpireCitySummaryDto, EmpireStatisticsDto,
    EmpireUnitSummaryDto, FieldImprovementViewDto, GoldIncomeSourceDto, HexAssessmentKindDto,
    HexAssessmentScoreDto, HexAssessmentTagDto, HexImprovementAccessDto, HexImprovementOptionDto,
    HexInspectionDto, HexRecommendationDto, MapObjectiveProgressDto, MapObjectiveStatusDto,
    MerchantActionAvailabilityDto, MerchantDestinationOptionDto, MerchantRouteViewDto,
    MovementSearchMetricsDto, MovementStepViewDto, OwnedCityDetailsViewDto,
    OwnedUnitDetailsViewDto, PendingActionViewDto, PendingTurnActionDto,
    PlayerArtifactLocationViewDto, PlayerArtifactViewDto, PlayerCityViewDto,
    PlayerDiplomacyViewDto, PlayerDiplomaticMessageViewDto, PlayerDiplomaticProposalViewDto,
    PlayerDiplomaticRelationViewDto, PlayerEconomyViewDto, PlayerFogViewDto,
    PlayerParticipantViewDto, PlayerResearchViewDto, PlayerResourceTradeAgreementViewDto,
    PlayerTurnLifecycleViewDto, PlayerUnitViewDto, PlayerVictoryViewDto, PlayerViewPatchDto,
    PlayerViewSnapshotDto, ProductionAvailabilityDto, ProductionBuildingRankDto,
    ProductionCityOutputDto, ProductionForecastDto, ProductionOptionDto, ProductionRequirementDto,
    ProductionRequirementStatusDto, ProductionRushQuoteDto, ProductionTargetEffectsDto,
    QueuedRouteViewDto, QueuedUnitMoveDto, ReachableTileViewDto, ResearchOptionDto,
    ResearchRecommendationDto, ResearchRecommendationReasonDto, RoadViewDto,
    ScienceYieldBreakdownDto, ScienceYieldSourceDto, ScienceYieldSourceKindDto,
    StabilityBreakdownDto, StrategicResourceAllocationDto, StrategicResourceAmountDto,
    StrategicResourceBalanceDto, StrategicResourceDepositDto, StrategicResourceInventoryDto,
    StrategicResourceSourceDto, TechnologyAvailabilityDto, TechnologyEraDto, TechnologyUnlockDto,
    TreasuryWarningDto, UnitAttackOptionsDto, UnitAttackTargetDto, UnitMovementExecutionDto,
    UnitOrderCancelCommandDto, UnitProductionDetailsDto, UnitProductionOptionDto,
    UnitUpkeepBreakdownDto, UnitUpkeepSourceDto, UnitWorkStateDto, VictoryGoalDto,
    VictoryGuidanceDto, VictoryStatusDto, VictoryStatusKindDto, WonderProductionDetailsDto,
    WorkerAutomationActionDto, WorkerAutomationMetricsDto, WorkerAutomationOptionDto,
    WorkerImprovementOptionDto, WorkerJobCompletionDto, WorkerJobViewDto, YieldValueDto,
};
pub use response::{
    CityCohesionDetailsDto, CityEconomyDetailsDto, CityEconomyProjectDto, CityEconomySourceDto,
    CityEconomySourceKindDto, CityGrowthDetailsDto, CityScienceDetailsDto,
};

/// The only client protocol version accepted by this build.
pub const CLIENT_API_VERSION: u16 = 48;
pub use response::ResourceExchangeOfferDto;

/// Largest command series carried by one observed AI response.
pub const MAX_CLIENT_OBSERVED_COMMANDS: usize = 1_024;
