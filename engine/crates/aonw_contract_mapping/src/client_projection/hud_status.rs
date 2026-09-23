use aonw_contracts::client::{TreasuryWarningDto, VictoryStatusDto, VictoryStatusKindDto};
use aonw_engine::{TreasuryWarning, VictoryStatusKind};

pub(super) const fn treasury_warning(value: TreasuryWarning) -> TreasuryWarningDto {
    match value {
        TreasuryWarning::None => TreasuryWarningDto::None,
        TreasuryWarning::NegativeBalance => TreasuryWarningDto::NegativeBalance,
        TreasuryWarning::DeficitWithinThreeTurns => TreasuryWarningDto::DeficitWithinThreeTurns,
    }
}

pub(super) fn victory_status(value: &aonw_projection::PlayerVictoryView) -> VictoryStatusDto {
    VictoryStatusDto {
        kind: match value.status_kind() {
            VictoryStatusKind::None => VictoryStatusKindDto::None,
            VictoryStatusKind::Conquest => VictoryStatusKindDto::Conquest,
            VictoryStatusKind::Domination => VictoryStatusKindDto::Domination,
            VictoryStatusKind::Culture => VictoryStatusKindDto::Culture,
            VictoryStatusKind::Score => VictoryStatusKindDto::Score,
        },
        critical: value.status_critical(),
        leader_player_id: value
            .status_leader_player_id()
            .map(|player| player.as_str().to_owned()),
    }
}

pub(super) fn victory_guidance(
    value: &aonw_projection::PlayerVictoryGuidanceView,
) -> aonw_contracts::client::VictoryGuidanceDto {
    use aonw_contracts::client::{
        DominationThreatDto, DominationThreatLevelDto, VictoryGoalDto, VictoryGuidanceDto,
    };
    use aonw_engine::{DominationThreatLevel, VictoryGoal};
    VictoryGuidanceDto {
        goal: match value.goal() {
            VictoryGoal::None => VictoryGoalDto::None,
            VictoryGoal::Conquest => VictoryGoalDto::Conquest,
            VictoryGoal::ExpandTerritory => VictoryGoalDto::ExpandTerritory,
            VictoryGoal::HoldTerritory => VictoryGoalDto::HoldTerritory,
            VictoryGoal::CollectArtifacts => VictoryGoalDto::CollectArtifacts,
            VictoryGoal::HoldArtifacts => VictoryGoalDto::HoldArtifacts,
            VictoryGoal::AwaitScore => VictoryGoalDto::AwaitScore,
            VictoryGoal::Ready => VictoryGoalDto::Ready,
        },
        remaining: value.remaining(),
        threat: value.threat().map(|threat| DominationThreatDto {
            player_id: threat.player_id().as_str().to_owned(),
            level: match threat.level() {
                DominationThreatLevel::Approaching => DominationThreatLevelDto::Approaching,
                DominationThreatLevel::Holding => DominationThreatLevelDto::Holding,
                DominationThreatLevel::Imminent => DominationThreatLevelDto::Imminent,
            },
            missing_control_hexes: threat.missing_control_hexes(),
            remaining_hold_turns: threat.remaining_hold_turns(),
        }),
    }
}
