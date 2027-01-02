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
    CityFoundingPreviewDto, ClientAiRuntimeProfileDto, ClientCommandDto, ClientFogModeDto,
    ClientQueryDto, ClientRequestBodyDto, ClientRequestDto,
};
pub use response::{
    ActivityTimelinePointDto, ArmySupplyDto, ArmySupplyMapDto, ArmySupplyRecoveryDto,
    ArmySupplyStatusDto, AutoExploreOptionDto, BlockedWorkerImprovementDto,
    BuildingProductionDetailsDto, BypassReviewDto, BypassReviewReasonDto,
    CityExpansionCandidateDto, CityFoundingDraftViewDto, CityFoundingJobViewDto, CityOriginViewDto,
    CitySpecializationOptionDto, CityYieldContributionDto, CityYieldContributionKindDto,
    ClientCommandOutcomeDto, ClientCommandRejectionCodeDto, ClientCommandResultDto, ClientErrorDto,
    ClientEventDto, ClientEvidenceDto, ClientFeatureDto, ClientLogisticsEvidenceDto,
    ClientOutcomeDto, ClientParticipantControlDto, ClientQueryResultDto,
    ClientReplayVerificationDto, ClientResponseBodyDto, ClientResponseDto, ClientSessionStampDto,
    CompletedTechnologyDto, CulturalVictoryProgressDto, DetachmentOptionDto,
    DiplomacyHistoryPointDto, DominationVictoryProgressDto, EconomyForecastDto,
    EmpireCitySummaryDto, EmpireStatisticsDto, EmpireUnitSummaryDto, FieldImprovementViewDto,
    GoldIncomeSourceDto, HexAssessmentKindDto, HexAssessmentScoreDto, HexAssessmentTagDto,
    HexImprovementAccessDto, HexImprovementOptionDto, HexInspectionDto, HexRecommendationDto,
    ImprovementActionDto, ImprovementImpactDto, ImprovementRepairPlanDto, MapObjectiveProgressDto,
    MapObjectiveStatusDto, MerchantActionAvailabilityDto, MerchantDestinationOptionDto,
    MerchantRouteViewDto, MovementSearchMetricsDto, MovementStepViewDto, OwnedCityDetailsViewDto,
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
    ResearchRecommendationDto, ResearchRecommendationReasonDto, RoadConnectionDto, RoadImpactDto,
    RoadNetworkStatusDto, RoadPlanDto, RoadRepairPlanDto, RoadViewDto, ScienceYieldBreakdownDto,
    ScienceYieldSourceDto, ScienceYieldSourceKindDto, StabilityBreakdownDto,
    StrategicResourceAllocationDto, StrategicResourceAmountDto, StrategicResourceBalanceDto,
    StrategicResourceDepositDto, StrategicResourceInventoryDto, StrategicResourceSourceDto,
    StrategicResourceUpkeepDto, TechnologyAvailabilityDto, TechnologyBoostConditionDto,
    TechnologyBoostDto, TechnologyEffectDto, TechnologyEraDto, TechnologyUnlockDto,
    UnitAttackOptionsDto, UnitAttackTargetDto, UnitMovementExecutionDto, UnitProductionDetailsDto,
    UnitProductionOptionDto, UnitUpkeepBreakdownDto, UnitUpkeepSourceDto, UnitWorkStateDto,
    WonderProductionDetailsDto, WorkerAutomationActionDto, WorkerAutomationMetricsDto,
    WorkerAutomationOptionDto, WorkerImprovementBlockerDto, WorkerImprovementOptionDto,
    WorkerJobCompletionDto, WorkerJobViewDto, YieldValueDto,
};
pub use response::{
    CityCohesionDetailsDto, CityEconomyDetailsDto, CityEconomyProjectDto, CityEconomySourceDto,
    CityEconomySourceKindDto, CityGrowthDetailsDto, CityScienceDetailsDto,
};

/// The only client protocol version accepted by this build.
pub const CLIENT_API_VERSION: u16 = 73;
pub use response::ResourceExchangeOfferDto;

/// Largest command series carried by one observed AI response.
pub const MAX_CLIENT_OBSERVED_COMMANDS: usize = 1_024;
