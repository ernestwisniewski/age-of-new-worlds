use serde::{Deserialize, Serialize};

use crate::{CombatTargetDto, CoordinateDto};

use super::ClientCommandRejectionCodeDto;

/// Current attack targeting affordance and disclosed legal target hexes.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct UnitAttackOptionsDto {
    /// Current offensive capability, independent of lifecycle and exhaustion.
    pub supports_attack: bool,
    /// Whether the controlled attacker may start choosing a target.
    pub can_start_targeting: bool,
    /// Explicit nullable canonical attacker or lifecycle blocker.
    #[serde(deserialize_with = "Option::deserialize")]
    pub rejection_code: Option<ClientCommandRejectionCodeDto>,
    /// Unique legal targets in canonical coordinate order.
    pub targets: Vec<UnitAttackTargetDto>,
}

/// Exact visible defender chosen by the canonical combat validator.
#[derive(Clone, Debug, Eq, PartialEq, Deserialize, Serialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct UnitAttackTargetDto {
    /// Hex accepted by combat preview and attack.
    pub coordinate: CoordinateDto,
    /// The defender selected at that hex.
    pub target: CombatTargetDto,
}
