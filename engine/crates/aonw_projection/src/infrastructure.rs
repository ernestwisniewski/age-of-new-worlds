use aonw_domain::{
    FieldImprovementKind, FogVisibility, GameState, HexCoord, PlayerId, TransportCondition,
};
use aonw_engine::road_network::{RoadNetwork, RoadStatus};

/// Recipient-safe current field improvement.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct PlayerFieldImprovementView {
    coordinate: HexCoord,
    improvement: FieldImprovementKind,
    owned_by_recipient: bool,
    pillaged: bool,
}

impl PlayerFieldImprovementView {
    /// Returns the improved coordinate.
    #[must_use]
    pub const fn coordinate(self) -> HexCoord {
        self.coordinate
    }

    /// Returns the improvement identity.
    #[must_use]
    pub const fn improvement(self) -> FieldImprovementKind {
        self.improvement
    }

    /// Whether the improvement is out of service until repaired.
    #[must_use]
    pub const fn is_pillaged(self) -> bool {
        self.pillaged
    }

    /// Whether this improvement belongs to the recipient through its builder or territory.
    #[must_use]
    pub const fn owned_by_recipient(self) -> bool {
        self.owned_by_recipient
    }
}

/// Recipient-safe dynamic road segment.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct PlayerRoadView {
    coordinate: HexCoord,
    condition: TransportCondition,
    network: Option<RoadStatus>,
    owned_damage: bool,
}

impl PlayerRoadView {
    /// Returns the road coordinate.
    #[must_use]
    pub const fn coordinate(self) -> HexCoord {
        self.coordinate
    }

    /// Only the builder sees the road's role in their own supply network.
    #[must_use]
    pub const fn network(self) -> Option<RoadStatus> {
        self.network
    }

    /// Returns current road condition.
    #[must_use]
    pub const fn condition(self) -> TransportCondition {
        self.condition
    }

    /// Marks a damaged segment for its builder without identifying a foreign owner.
    #[must_use]
    pub const fn owned_damage(self) -> bool {
        self.owned_damage
    }
}

pub(crate) fn visible_infrastructure(
    state: &GameState,
    actor: &PlayerId,
    network: &RoadNetwork,
) -> (Vec<PlayerFieldImprovementView>, Vec<PlayerRoadView>) {
    let improvements = state
        .field_improvements()
        .iter()
        .filter_map(|improvement| {
            let coordinate = improvement.coordinate();
            let owned_by_recipient = state.field_improvement_owner(improvement) == Some(actor);
            // Current vision is required to disclose foreign construction.
            (owned_by_recipient
                || state.fog_of_war().visibility(actor, coordinate) == FogVisibility::Visible)
                .then_some(PlayerFieldImprovementView {
                    coordinate,
                    improvement: improvement.kind(),
                    pillaged: improvement.is_pillaged(),
                    owned_by_recipient,
                })
        })
        .collect::<Vec<_>>();

    let roads = state
        .transport_network()
        .segments()
        .iter()
        .filter(|segment| {
            segment.built_by_player_id() == actor
                || state.fog_of_war().visibility(actor, segment.coordinate())
                    == FogVisibility::Visible
        })
        .map(|segment| PlayerRoadView {
            coordinate: segment.coordinate(),
            condition: segment.condition(),
            network: network.status(segment.coordinate()),
            owned_damage: segment.condition() == TransportCondition::Pillaged
                && segment.built_by_player_id() == actor,
        })
        .collect::<Vec<_>>();
    (improvements, roads)
}

#[cfg(test)]
mod tests;
