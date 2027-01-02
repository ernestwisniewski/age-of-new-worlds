use serde::{Deserialize, Serialize};

use crate::{MovementStepDto, QueuedMovePathDto, UnitKindDto, UnitPostureDto};

mod artifact;
mod city;
mod combat;
mod diplomacy;
mod economy;
mod infrastructure;
mod interaction;
mod match_lifecycle;
mod objective;
mod outcome;
pub(crate) mod repair;
mod research;

pub use artifact::{WorldArtifactDto, WorldArtifactLocationDto, WorldArtifactTypeDto};
pub use city::{
    CityBuildingTypeDto, CityDto, CityProductionQueueDto, CityProductionTargetDto,
    CityProjectTypeDto, CitySpecializationTypeDto, WonderTypeDto,
};
pub use combat::{CityConquestActionDto, IntendedAttackDto};
pub use diplomacy::{
    DiplomacyStateDto, DiplomaticMessageCategoryDto, DiplomaticMessageDto,
    DiplomaticMessageResponseDto, DiplomaticMessageTopicDto, DiplomaticProposalDto,
    DiplomaticProposalKindDto, DiplomaticRelationChangeReasonDto, DiplomaticRelationDto,
    DiplomaticRelationStatusDto, DiplomaticScoreChangeReasonDto, DiplomaticScoreEntryDto,
    ResourceTradeAgreementDto,
};
pub use economy::{
    EconomyStateDto, InitialResourceDistributionDto, InitialResourcePlacementDto, ResourceTypeDto,
    StrategicResourceStockpileDto,
};
pub use infrastructure::{
    FieldImprovementDto, TransportConditionDto, TransportSegmentDto, TransportSegmentKindDto,
};
pub use interaction::{CityFoundingDraftDto, InteractionStateDto, PendingInteractionDto};
pub use match_lifecycle::{
    AiDifficultyDto, AiPersonaDto, AiPlayerDto, AiStrategyIdDto, GameLengthConfigDto,
    GameLengthKindDto, GameModeDto, MatchIdentityDto, MatchRulesDto, PaceProfileDto,
    ParticipantDto, PlayerCountryDto, PlayerKindDto, PlayerTurnStateDto, RuleValueDto,
    TurnLifecycleDto, TurnModeDto, VictoryRulesDto,
};
pub use objective::{
    CulturalVictoryHoldTurnsDto, DominationHoldTurnsDto, MapObjectiveHoldStateDto,
};
pub use outcome::{GameOutcomeConditionDto, GameOutcomeDto};
pub use research::{PlayerResearchStateDto, ResearchStateDto, TechnologyIdDto, WonderRegistryDto};

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct GameStateDto {
    pub revision: u64,
    pub turn: u32,
    pub match_identity: MatchIdentityDto,
    pub turn_lifecycle: TurnLifecycleDto,
    pub economy: EconomyStateDto,
    pub research: ResearchStateDto,
    pub wonder_registry: WonderRegistryDto,
    pub intended_attacks: Vec<IntendedAttackDto>,
    pub cols: u16,
    pub rows: u16,
    pub occupancy_policy: UnitOccupancyPolicyDto,
    pub units: Vec<UnitDto>,
    pub cities: Vec<CityDto>,
    /// Surviving cities in founding order. Legacy snapshots omit the sequence.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub city_founding_order: Option<Vec<String>>,
    pub artifacts: Vec<WorldArtifactDto>,
    pub field_improvements: Vec<FieldImprovementDto>,
    pub interaction: InteractionStateDto,
    pub fog_of_war: Vec<PlayerFogDto>,
    pub diplomacy: DiplomacyStateDto,
    pub resource_trade_agreements: Vec<ResourceTradeAgreementDto>,
    pub domination_hold_turns_by_player_id: DominationHoldTurnsDto,
    pub cultural_victory_hold_turns_by_player_id: CulturalVictoryHoldTurnsDto,
    pub map_objective_hold_states: Vec<MapObjectiveHoldStateDto>,
    pub outcome: GameOutcomeDto,
    pub transport_network: Vec<TransportSegmentDto>,
}

#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum UnitOccupancyPolicyDto {
    Exclusive,
    FriendlyStacking,
}

/// A private stop refers to the previously confirmed endpoint, never to
/// the location or identity of an obstacle.
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct BypassStopDto {
    /// Owner-visible reason recorded when construction actually stopped.
    #[serde(deserialize_with = "BypassStopReasonDto::read")]
    pub reason: BypassStopReasonDto,
    /// Last construction site of the former order.
    #[serde(deserialize_with = "CoordinateDto::read_road_site")]
    pub endpoint: CoordinateDto,
}

impl BypassStopDto {
    pub(crate) fn repair_when_present<'de, D: serde::Deserializer<'de>>(
        input: D,
    ) -> Result<Option<Self>, D::Error> {
        let stop: Self = deserialize_object(input, "an interrupted repair object")?;
        if stop.reason == BypassStopReasonDto::AnchorLost {
            return Err(serde::de::Error::custom("repairs have no city anchor"));
        }
        Ok(Some(stop))
    }

    pub(crate) fn when_present<'de, D: serde::Deserializer<'de>>(
        input: D,
    ) -> Result<Option<Self>, D::Error> {
        deserialize_object(input, "an interrupted road bypass object").map(Some)
    }
}

/// Reason for an interrupted worker bypass.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum BypassStopReasonDto {
    LostSight,
    Occupied,
    Blockade,
    EnemyRange,
    AnchorLost,
    RouteUnavailable,
    Displaced,
}

impl BypassStopReasonDto {
    fn read<'de, D: serde::Deserializer<'de>>(input: D) -> Result<Self, D::Error> {
        let reason = String::deserialize(input)?;
        Self::deserialize(serde::de::value::StrDeserializer::new(&reason))
    }
}

/// Why the last automatic return stopped. Never identifies other units or hexes.
#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum SupplyReturnStopDto {
    LostSight,
    Occupied,
    Blockade,
    ThreatenedRoad,
    EnemyRange,
    SupplyLost,
    RouteUnavailable,
}

impl SupplyReturnStopDto {
    pub(crate) fn when_present<'de, D: serde::Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Self>, D::Error> {
        // Only a string is valid. Serde also accepts tagged maps for unit variants.
        let reason = String::deserialize(deserializer)?;
        Self::deserialize(serde::de::value::StrDeserializer::new(&reason)).map(Some)
    }
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct UnitDto {
    pub id: String,
    pub owner_player_id: String,
    pub kind: UnitKindDto,
    pub name: String,
    pub col: i32,
    pub row: i32,
    pub movement_units: u32,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub fuel_limited: bool,
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub road_action_spent: bool,
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "SupplyReturnStopDto::when_present"
    )]
    pub supply_return_stop: Option<SupplyReturnStopDto>,
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::when_present"
    )]
    pub bypass_stop: Option<BypassStopDto>,
    /// Interrupted road repair, disclosed only to the worker's owner.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::repair_when_present"
    )]
    pub repair_stop: Option<BypassStopDto>,
    /// Interrupted field improvement repair, disclosed only to the worker's owner.
    #[serde(
        default,
        skip_serializing_if = "Option::is_none",
        deserialize_with = "BypassStopDto::repair_when_present"
    )]
    pub improvement_repair_stop: Option<BypassStopDto>,
    pub army: Vec<ArmyTroopDto>,
    pub queued_path: Option<QueuedMovePathDto>,
    pub merchant_trade_route: Option<MerchantTradeRouteDto>,
    pub activity: UnitActivityDto,
    pub worker_build_charges: u32,
    pub hit_points: Option<u32>,
    pub experience_points: u32,
    pub posture: UnitPostureDto,
    pub carried_artifact_id: Option<String>,
}

#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ArmyTroopDto {
    pub kind: TroopKindDto,
    pub count: u32,
}

#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum TroopKindDto {
    Warrior,
    Archer,
    Settler,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct MerchantTradeRouteDto {
    pub origin_city_id: String,
    pub destination_city_id: String,
    pub steps: Vec<MovementStepDto>,
    pub transport_network_fingerprint: String,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Default, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct UnitActivityDto {
    pub worker_job: Option<WorkerJobDto>,
    pub city_founding_job: Option<CityFoundingJobDto>,
    pub worker_assignment: Option<CoordinateDto>,
    pub excavating_artifact_id: Option<String>,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(
    tag = "kind",
    rename_all = "camelCase",
    rename_all_fields = "camelCase",
    deny_unknown_fields
)]
pub enum WorkerJobDto {
    FieldImprovement {
        target: CoordinateDto,
        improvement: FieldImprovementKindDto,
        remaining_turns: u32,
        total_turns: u32,
    },
    RoadPlan {
        target: CoordinateDto,
        destination: String,
        #[serde(
            default,
            skip_serializing_if = "Option::is_none",
            deserialize_with = "CoordinateDto::road_site_when_present"
        )]
        bypass: Option<CoordinateDto>,
        #[serde(
            default,
            skip_serializing_if = "std::ops::Not::not",
            deserialize_with = "crate::supplied"
        )]
        report_stop: bool,
        path: Vec<CoordinateDto>,
        remaining_turns: u32,
        total_turns: u32,
    },
    /// The approved route suffix to the owner's damaged field improvement.
    #[serde(deserialize_with = "crate::canonical::repair::read_job")]
    ImprovementRepair {
        /// Worker's current site.
        target: CoordinateDto,
        /// Approved route suffix ending on the damaged improvement.
        path: Vec<CoordinateDto>,
        /// Turns until the repair settles.
        remaining_turns: u32,
        /// Original turn estimate.
        total_turns: u32,
        /// Original improvement to repair at the destination.
        improvement: FieldImprovementKindDto,
    },
    /// The remaining route to an owned damaged road, including the current hex.
    RoadRepair {
        /// Worker's current site.
        target: CoordinateDto,
        /// Approved route suffix ending on the damaged road.
        path: Vec<CoordinateDto>,
        /// Turns until the repair settles.
        remaining_turns: u32,
        /// Original turn estimate.
        total_turns: u32,
    },
    RoadConstruction {
        target: CoordinateDto,
        remaining_turns: u32,
        total_turns: u32,
    },
}

#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum FieldImprovementKindDto {
    Farm,
    RiverFarm,
    Mine,
    LumberMill,
    Pasture,
    Camp,
    Quarry,
    FishingBoats,
    Orchard,
    Plantation,
    Vineyard,
    TradingPost,
    ProspectorCamp,
    HorseRanch,
    PearlDivers,
    CoalShaft,
    OilWell,
    BauxiteMine,
    UraniumMine,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CityFoundingJobDto {
    pub center: CoordinateDto,
    pub controlled_hexes: Vec<CoordinateDto>,
    pub remaining_turns: u32,
    pub total_turns: u32,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct PlayerFogDto {
    pub player_id: String,
    pub discovered_hexes: Vec<CoordinateDto>,
    pub visible_hexes: Vec<CoordinateDto>,
}

#[allow(missing_docs)]
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct PlayerPairDto {
    pub first_player_id: String,
    pub second_player_id: String,
}

#[allow(missing_docs)]
#[derive(Clone, Copy, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct CoordinateDto {
    pub col: i32,
    pub row: i32,
}

// The default struct visitor would also accept positional arrays. Road
// selectors and forecasts are objects on every client and authoritative host.
pub(crate) fn deserialize_object<'de, T: Deserialize<'de>, D: serde::Deserializer<'de>>(
    input: D,
    expected: &'static str,
) -> Result<T, D::Error> {
    struct Object<T>(&'static str, core::marker::PhantomData<T>);

    impl<'de, T: Deserialize<'de>> serde::de::Visitor<'de> for Object<T> {
        type Value = T;

        fn expecting(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
            formatter.write_str(self.0)
        }

        fn visit_map<A: serde::de::MapAccess<'de>>(self, map: A) -> Result<Self::Value, A::Error> {
            T::deserialize(serde::de::value::MapAccessDeserializer::new(map))
        }
    }

    input.deserialize_map(Object(expected, core::marker::PhantomData))
}

impl CoordinateDto {
    pub(crate) fn road_site_when_present<'de, D: serde::Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Option<Self>, D::Error> {
        // A missing selector means a different order. Do not silently downgrade null.
        Self::read_road_site(deserializer).map(Some)
    }

    pub(crate) fn read_road_site<'de, D: serde::Deserializer<'de>>(
        deserializer: D,
    ) -> Result<Self, D::Error> {
        let coordinate: Self = deserialize_object(deserializer, "a road coordinate object")?;
        if coordinate.col < 0 || coordinate.row < 0 {
            return Err(serde::de::Error::custom("negative road coordinate"));
        }
        Ok(coordinate)
    }
}

/// Strict canonical state codec error.
#[derive(Debug)]
pub enum GameStateCodecError {
    /// Input exceeds the byte boundary.
    TooLarge {
        /// Actual input bytes.
        actual: usize,
        /// Maximum accepted bytes.
        maximum: usize,
    },
    /// JSON violates the strict DTO contract.
    Json(serde_json::Error),
}

impl core::fmt::Display for GameStateCodecError {
    fn fmt(&self, formatter: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        match self {
            Self::TooLarge { actual, maximum } => write!(
                formatter,
                "game state is {actual} bytes; maximum is {maximum}"
            ),
            Self::Json(source) => source.fmt(formatter),
        }
    }
}

impl std::error::Error for GameStateCodecError {}

impl GameStateDto {
    /// Parses strict JSON after enforcing the byte limit.
    ///
    /// # Errors
    ///
    /// Returns an error for oversized or structurally invalid input.
    pub fn from_json(input: &str, maximum_bytes: usize) -> Result<Self, GameStateCodecError> {
        if input.len() > maximum_bytes {
            return Err(GameStateCodecError::TooLarge {
                actual: input.len(),
                maximum: maximum_bytes,
            });
        }
        serde_json::from_str(input).map_err(GameStateCodecError::Json)
    }

    /// Serializes compact contract JSON.
    ///
    /// # Errors
    ///
    /// Returns an error if serialization fails.
    pub fn to_json(&self) -> Result<String, serde_json::Error> {
        serde_json::to_string(self)
    }
}

#[cfg(test)]
mod tests {
    use super::GameStateDto;

    #[test]
    fn strict_codec_rejects_missing_unknown_and_duplicate_fields() {
        let unknown = r#"{"revision":0,"turn":0,"matchIdentity":{"matchRules":{"gameLength":{"kind":"unlimited","targetMinutes":null,"turnLimit":null,"paceProfile":"unlimited","scoreFallbackEnabled":false},"victory":{"conquestEnabled":true,"dominationEnabled":true,"dominationControlPercent":60,"dominationHoldTurns":5,"scoreFallbackEnabled":false,"turnLimit":null,"hardTimeLimitMinutes":null,"culturalEnabled":true,"culturalRequiredArtifacts":6,"culturalHoldTurns":5},"balance":{}},"participants":[],"gameMode":"hotSeat"},"turnLifecycle":{"turnStatesByPlayerId":{},"requiredSubmissionPlayerIds":[],"submittedPlayerIds":[],"timeoutStreaksByPlayerId":{},"afkPlayerIds":[],"kickedPlayerIds":[],"turnStartedAt":null},"economy":{"playerGold":{},"playerWarWeariness":{},"playerStabilityNet":{},"strategicResources":{},"initialResourceDistribution":{"seed":0,"placements":[]}},"research":{"players":{}},"wonderRegistry":{},"intendedAttacks":[],"cols":1,"rows":1,"occupancyPolicy":"exclusive","units":[],"cities":[],"artifacts":[],"fieldImprovements":[],"interaction":{"cityFoundingDraft":null,"pending":null},"fogOfWar":[],"diplomacy":{"contacts":[],"relations":[],"pendingProposals":[],"messages":[],"scoreHistory":[]},"resourceTradeAgreements":[],"dominationHoldTurnsByPlayerId":{},"culturalVictoryHoldTurnsByPlayerId":{},"mapObjectiveHoldStates":[],"outcome":{"condition":"ongoing","winnerPlayerId":null,"scoreByPlayerId":{}},"transportNetwork":[],"extra":true}"#;
        assert!(GameStateDto::from_json(unknown, 4096).is_err());
        let duplicate = unknown.replace(",\"extra\":true", "").replacen(
            "\"revision\":0",
            "\"revision\":0,\"revision\":0",
            1,
        );
        assert!(GameStateDto::from_json(&duplicate, 4096).is_err());
        let missing = unknown
            .replace(",\"extra\":true", "")
            .replace("\"submittedPlayerIds\":[],", "");
        assert!(GameStateDto::from_json(&missing, 4096).is_err());
    }
}
