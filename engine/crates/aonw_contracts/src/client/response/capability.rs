use serde::{Deserialize, Serialize};

/// Stable client-visible feature identifiers.
#[derive(Clone, Copy, Debug, Eq, Ord, PartialEq, PartialOrd, Deserialize, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum ClientFeatureDto {
    /// Recipient-owned durable history and per-turn activity counts.
    ActivityHistory,
    /// Recipient-safe resource purchases and reciprocal exchanges.
    ResourceTradeOffers,
    /// Recipient-owned paginated relationship history.
    DiplomacyHistory,
    /// Recipient-owned empire census and city comparison.
    EmpireOverview,
    /// Discovered city-site and growth markings.
    CityPlanning,
    /// Artifact excavation, storage, trade, and recipient-safe projection.
    Artifacts,
    /// City founding, worked territory, expansion, and city projections.
    Cities,
    /// Combat preview and authoritative visible attacks.
    Combat,
    /// Stateless strict map inspection.
    InspectMap,
    /// Actor-filtered hex assessment and improvement context.
    HexInspection,
    /// Ordered actor-owned manual turn work.
    PendingTurnActions,
    /// Atomic participant, lifecycle, and fog initialization.
    MatchStart,
    /// Local hot-seat recipient handoff.
    ActorHandoff,
    /// Bounded AI turn execution through an injected planner.
    AiTurns,
    /// Complete player snapshot.
    Snapshot,
    /// Reachable movement overlay.
    Reachable,
    /// Route planning.
    RoutePlan,
    /// Manual movement command.
    MoveUnit,
    /// Cancel, skip, and fortify commands.
    UnitActions,
    /// Capability-gated `EndTurn` and `SubmitTurn` kernel commands.
    TurnKernel,
    /// Save export and restore.
    SaveGame,
    /// Replay export and verification.
    ReplayVerification,
    /// Recipient-safe replay open and random access playback.
    ReplayPlayback,
    /// Auto-exploration, merchant routing, and troop detachment.
    MovementLogistics,
    /// Worker improvements, assignments, roads, automation, and progression.
    Workers,
    /// City production queries and queue commands.
    Production,
    /// Research selection and complete technology options.
    Research,
    /// Bilateral friendship and truce proposal commands.
    Diplomacy,
}
