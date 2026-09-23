use core::cmp::Ordering;

use aonw_domain::{CityId, HexCoord, PlayerId, UnitId};
use aonw_engine::{
    CombatExecution, CombatTarget, DomainEvent, ExecutionEvidence, LogisticsExecution,
    UnitMovementExecution,
};

use crate::{PlayerCityView, PlayerFogView, PlayerUnitView, ProjectedView};

#[derive(Clone, Debug, Eq, PartialEq)]
/// Recipient-specific visibility policy for events and execution evidence.
pub struct RecipientDisclosure {
    actor: PlayerId,
    unit_ids: Box<[UnitId]>,
    owned_unit_ids: Box<[UnitId]>,
    city_ids: Box<[CityId]>,
    combats: Box<[(UnitId, CombatTarget)]>,
    observed_fog: Option<(PlayerFogView, PlayerFogView)>,
}

impl RecipientDisclosure {
    /// Captures visibility before one accepted transition.
    #[must_use]
    pub fn new(
        actor: PlayerId,
        visible_units: &[PlayerUnitView],
        visible_cities: &[PlayerCityView],
        evidence: Option<&ExecutionEvidence>,
    ) -> Self {
        debug_assert!(
            visible_units
                .windows(2)
                .all(|pair| pair[0].id() < pair[1].id())
        );
        debug_assert!(
            visible_cities
                .windows(2)
                .all(|pair| pair[0].id() < pair[1].id())
        );
        let owned_unit_ids = visible_units
            .iter()
            .filter(|unit| unit.owner_player_id() == &actor)
            .map(|unit| unit.id().clone())
            .collect();
        Self::from_ids(
            actor,
            visible_units.iter().map(|unit| unit.id().clone()).collect(),
            owned_unit_ids,
            visible_cities
                .iter()
                .map(|city| city.id().clone())
                .collect(),
            evidence,
        )
    }

    fn from_ids(
        actor: PlayerId,
        unit_ids: Box<[UnitId]>,
        owned_unit_ids: Box<[UnitId]>,
        city_ids: Box<[CityId]>,
        evidence: Option<&ExecutionEvidence>,
    ) -> Self {
        let mut combats = Vec::new();
        match evidence {
            Some(ExecutionEvidence::Combat(execution)) => {
                push_visible_combat(&mut combats, execution, &unit_ids, &city_ids);
            }
            Some(ExecutionEvidence::TurnKernel(execution)) => {
                for combat in execution.combat_executions() {
                    push_visible_combat(&mut combats, combat, &unit_ids, &city_ids);
                }
            }
            Some(
                ExecutionEvidence::UnitMovement(_)
                | ExecutionEvidence::Logistics(_)
                | ExecutionEvidence::WorkerAutomation(_),
            )
            | None => {}
        }
        combats.sort_unstable_by(compare_combat);
        combats.dedup();
        Self {
            actor,
            unit_ids,
            owned_unit_ids,
            city_ids,
            combats: combats.into_boxed_slice(),
            observed_fog: None,
        }
    }

    /// Captures a fixed viewer's disclosure across another actor's command.
    #[must_use]
    pub fn observed_transition(
        actor: PlayerId,
        before: &ProjectedView,
        after: &ProjectedView,
        evidence: Option<&ExecutionEvidence>,
    ) -> Self {
        let before = DisclosureSubjects::from_projected(before, &actor);
        let after = DisclosureSubjects::from_projected(after, &actor);
        Self::observed_subjects(actor, before, after, evidence)
    }

    pub(crate) fn observed_subjects(
        actor: PlayerId,
        before: DisclosureSubjects,
        after: DisclosureSubjects,
        evidence: Option<&ExecutionEvidence>,
    ) -> Self {
        let mut value = Self::from_ids(
            actor,
            before.unit_ids,
            before.owned_unit_ids,
            before.city_ids,
            evidence,
        );
        value.unit_ids = extend_ids(value.unit_ids, after.unit_ids.into_vec().into_iter());
        value.owned_unit_ids = extend_ids(
            value.owned_unit_ids,
            after.owned_unit_ids.into_vec().into_iter(),
        );
        value.city_ids = extend_ids(value.city_ids, after.city_ids.into_vec().into_iter());
        if before.fog.enabled() && after.fog.enabled() {
            value.observed_fog = Some((before.fog, after.fog));
        }
        value
    }

    /// Creates a disclosure that reveals no entity-specific details.
    #[must_use]
    pub fn empty(actor: PlayerId) -> Self {
        Self {
            actor,
            unit_ids: Box::new([]),
            owned_unit_ids: Box::new([]),
            city_ids: Box::new([]),
            combats: Box::new([]),
            observed_fog: None,
        }
    }

    /// Returns whether one unit is visible to the recipient.
    #[must_use]
    pub fn allows_unit(&self, unit_id: &UnitId) -> bool {
        self.unit_ids.binary_search(unit_id).is_ok()
    }

    /// Returns whether private orders belong to the recipient.
    #[must_use]
    pub fn owns_unit(&self, unit_id: &UnitId) -> bool {
        self.owned_unit_ids.binary_search(unit_id).is_ok()
    }

    /// Returns whether an entire executed path is known to the recipient.
    #[must_use]
    pub fn allows_movement(&self, execution: &UnitMovementExecution) -> bool {
        self.allows_unit(execution.unit_id())
            && (self.owns_unit(execution.unit_id())
                || (self.allows_coordinate(execution.from())
                    && execution
                        .steps()
                        .iter()
                        .all(|step| self.allows_coordinate(step.coordinate()))))
    }

    /// Returns whether the recipient owns the orders described by logistics evidence.
    #[must_use]
    pub fn allows_logistics(&self, execution: &LogisticsExecution) -> bool {
        let unit_id = match execution {
            LogisticsExecution::AutoExplore { unit_id, .. }
            | LogisticsExecution::MerchantRouteAssigned { unit_id, .. }
            | LogisticsExecution::MerchantTravelQueued { unit_id, .. } => unit_id,
            LogisticsExecution::TroopDetached { source_unit_id, .. } => source_unit_id,
        };
        self.owns_unit(unit_id)
    }

    /// Returns whether all parties of one combat are visible.
    #[must_use]
    pub fn allows_combat(&self, execution: &CombatExecution) -> bool {
        self.allows(
            &execution.preview.attacker_unit_id,
            &execution.preview.target,
        ) && execution
            .outcome
            .defender_retreat
            .is_none_or(|coordinate| self.allows_coordinate(coordinate))
    }

    /// Returns whether one city is visible to the recipient.
    #[must_use]
    pub fn allows_city(&self, city_id: &CityId) -> bool {
        self.city_ids.binary_search(city_id).is_ok()
    }

    /// Returns whether one authoritative event is safe for the recipient.
    #[must_use]
    pub fn allows_event(&self, event: &DomainEvent) -> bool {
        match event {
            DomainEvent::ArtifactExcavationStarted(value) => {
                value.owner_player_id() == &self.actor
                    || (self.allows_unit(value.unit_id())
                        && self.allows_coordinate(value.coordinate()))
            }
            DomainEvent::ArtifactCarried(value) => {
                value.owner_player_id() == &self.actor
                    || (self.allows_unit(value.unit_id())
                        && self.allows_coordinate(value.coordinate()))
            }
            DomainEvent::ArtifactStored(value) => {
                value.owner_player_id() == &self.actor || self.allows_city(value.city_id())
            }
            DomainEvent::CityFounded(value) => {
                value.owner_player_id() == &self.actor || self.allows_city(value.city_id())
            }
            DomainEvent::CityBuiltBuilding(value) => self.allows_city(value.city_id()),
            DomainEvent::CityProducedUnit(value) => {
                self.allows_city(value.city_id()) || self.allows_unit(value.produced_unit_id())
            }
            DomainEvent::CityBuiltWonder(value) => {
                value.owner_player_id() == &self.actor || self.allows_city(value.city_id())
            }
            DomainEvent::WonderProductionRefunded(value) => {
                value.owner_player_id() == &self.actor || self.allows_city(value.city_id())
            }
            DomainEvent::TechnologyResearched(value) => value.player_id() == &self.actor,
            DomainEvent::ResearchPointsGained(value) => value.player_id() == &self.actor,
            DomainEvent::CityClaimedHex(value) => {
                self.allows_city(value.city_id()) && self.allows_coordinate(value.coordinate())
            }
            DomainEvent::StabilityBandChanged(value) => value.player_id() == &self.actor,
            DomainEvent::MapObjectiveSecured(value) => value.player_id() == &self.actor,
            DomainEvent::UnitAttacked(value)
            | DomainEvent::CityAttacked(value)
            | DomainEvent::CombatResolved(value)
            | DomainEvent::UnitGainedExperience(value)
            | DomainEvent::UnitKilled(value)
            | DomainEvent::UnitRetreated(value)
            | DomainEvent::CityCaptured(value)
            | DomainEvent::CityDestroyed(value) => {
                self.allows(value.attacker_unit_id(), value.target())
            }
            DomainEvent::DiplomaticScoreChanged(value) => {
                value.player_a_id() == &self.actor || value.player_b_id() == &self.actor
            }
            DomainEvent::DiplomaticProposalSent(value) => {
                value.from_player_id() == &self.actor || value.to_player_id() == &self.actor
            }
            DomainEvent::DiplomaticProposalResponded(value) => {
                value.from_player_id() == &self.actor || value.to_player_id() == &self.actor
            }
            DomainEvent::DiplomaticProposalExpired(value) => {
                value.from_player_id() == &self.actor || value.to_player_id() == &self.actor
            }
            DomainEvent::DiplomaticMessageSent(value) => {
                value.from_player_id() == &self.actor || value.to_player_id() == &self.actor
            }
            DomainEvent::DiplomaticMessageResponded(value) => {
                value.from_player_id() == &self.actor || value.to_player_id() == &self.actor
            }
            DomainEvent::DiplomaticPromiseBroken(value) => {
                value.player_a_id() == &self.actor || value.player_b_id() == &self.actor
            }
            DomainEvent::DiplomaticRelationChanged(value) => {
                value.player_a_id() == &self.actor || value.player_b_id() == &self.actor
            }
            DomainEvent::UnitMoved(value) => {
                self.owns_unit(value.unit_id())
                    || (self.allows_unit(value.unit_id())
                        && self.allows_coordinate(value.from())
                        && self.allows_coordinate(value.to()))
            }
            DomainEvent::AutoExplorePlanned(value) => self.owns_unit(value.unit_id()),
            DomainEvent::MerchantRouteAssigned(value) => self.owns_unit(value.unit_id()),
            DomainEvent::MerchantTravelQueued(value) => self.owns_unit(value.unit_id()),
            DomainEvent::TroopDetached(value) => self.owns_unit(value.source_unit_id()),
            DomainEvent::WorkerCompletedJob(value) => {
                self.owns_unit(value.unit_id())
                    || (self.allows_unit(value.unit_id()) && self.allows_coordinate(value.target()))
            }
            DomainEvent::MatchEnded(_)
            | DomainEvent::DominationThresholdReached(_)
            | DomainEvent::TurnEnded(_)
            | DomainEvent::AllPlayersSubmitted(_)
            | DomainEvent::PlayerTimedOut(_)
            | DomainEvent::PlayerKicked(_)
            | DomainEvent::PlayerResigned(_) => true,
        }
    }

    fn allows(&self, attacker: &UnitId, target: &CombatTarget) -> bool {
        self.combats
            .binary_search_by(|candidate| compare_combat_parts(candidate, attacker, target))
            .is_ok()
    }

    fn allows_coordinate(&self, coordinate: HexCoord) -> bool {
        self.observed_fog.as_ref().is_none_or(|(before, after)| {
            before.visible_hexes().binary_search(&coordinate).is_ok()
                || after.visible_hexes().binary_search(&coordinate).is_ok()
        })
    }
}

fn extend_ids<T: Ord>(current: Box<[T]>, next: impl Iterator<Item = T>) -> Box<[T]> {
    let mut values = current.into_vec();
    values.extend(next);
    values.sort_unstable();
    values.dedup();
    values.into_boxed_slice()
}

fn push_visible_combat(
    output: &mut Vec<(UnitId, CombatTarget)>,
    execution: &CombatExecution,
    visible_units: &[UnitId],
    visible_cities: &[CityId],
) {
    let preview = &execution.preview;
    let attacker_visible = visible_units
        .binary_search(&preview.attacker_unit_id)
        .is_ok();
    let target_visible = match &preview.target {
        CombatTarget::Unit(id) => visible_units.binary_search(id).is_ok(),
        CombatTarget::City(id) => visible_cities.binary_search(id).is_ok(),
    };
    if attacker_visible && target_visible {
        output.push((preview.attacker_unit_id.clone(), preview.target.clone()));
    }
}

fn compare_combat(left: &(UnitId, CombatTarget), right: &(UnitId, CombatTarget)) -> Ordering {
    compare_combat_parts(left, &right.0, &right.1)
}

fn compare_combat_parts(
    left: &(UnitId, CombatTarget),
    right_attacker: &UnitId,
    right_target: &CombatTarget,
) -> Ordering {
    left.0
        .cmp(right_attacker)
        .then_with(|| compare_target(&left.1, right_target))
}

fn compare_target(left: &CombatTarget, right: &CombatTarget) -> Ordering {
    match (left, right) {
        (CombatTarget::Unit(left), CombatTarget::Unit(right)) => left.cmp(right),
        (CombatTarget::City(left), CombatTarget::City(right)) => left.cmp(right),
        (CombatTarget::Unit(_), CombatTarget::City(_)) => Ordering::Less,
        (CombatTarget::City(_), CombatTarget::Unit(_)) => Ordering::Greater,
    }
}

pub(crate) struct DisclosureSubjects {
    pub unit_ids: Box<[UnitId]>,
    pub owned_unit_ids: Box<[UnitId]>,
    pub city_ids: Box<[CityId]>,
    pub fog: PlayerFogView,
}

impl DisclosureSubjects {
    pub(crate) fn from_projected(view: &ProjectedView, actor: &PlayerId) -> Self {
        Self {
            unit_ids: view.units().iter().map(|unit| unit.id().clone()).collect(),
            owned_unit_ids: view
                .units()
                .iter()
                .filter(|unit| unit.owner_player_id() == actor)
                .map(|unit| unit.id().clone())
                .collect(),
            city_ids: view
                .cities()
                .iter()
                .filter(|city| {
                    view.fog()
                        .discloses_entity(actor, city.owner_player_id(), city.center())
                })
                .map(|city| city.id().clone())
                .collect(),
            fog: view.fog().clone(),
        }
    }
}
