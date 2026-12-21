use aonw_domain::{CityProductionTarget, DiplomaticRelationStatus, TroopKind, UnitKind};
use aonw_local_runtime::{PlayerUnitView, PlayerViewSnapshot};

use crate::{AiProfile, UtilityWeights};

pub(crate) mod culture;

const MAX_UTILITY: i64 = 1_000_000;

/// Bounded fixed-point utility used for deterministic comparisons.
#[derive(Clone, Copy, Debug, Default, Eq, Ord, PartialEq, PartialOrd)]
pub struct UtilityScore(i64);

impl UtilityScore {
    /// Creates a score clamped to the reviewed arithmetic envelope.
    #[must_use]
    pub const fn new(value: i64) -> Self {
        if value < -MAX_UTILITY {
            Self(-MAX_UTILITY)
        } else if value > MAX_UTILITY {
            Self(MAX_UTILITY)
        } else {
            Self(value)
        }
    }
    /// Returns the bounded raw comparison value.
    #[must_use]
    pub const fn get(self) -> i64 {
        self.0
    }
}

/// Coarse strategic posture selected from recipient-safe information.
#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub enum StrategicMode {
    /// Acquire the first cities and additional territory.
    Expand,
    /// Repair worker or military deficits around owned cities.
    Consolidate,
    /// Respond to visible or diplomatic military pressure.
    Military,
    /// Prefer research when the empire is otherwise stable.
    TechRush,
}

/// Stable goal vocabulary shared by strategic and tactical scoring.
#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub enum StrategicGoal {
    /// Preserve cities and counter hostile pressure.
    Defend,
    /// Found cities and reveal useful territory.
    Expand,
    /// Close worker and infrastructure deficits.
    DevelopEconomy,
    /// Improve the technology position.
    AdvanceScience,
}

/// One goal and its comparable bounded utility.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct GoalPriority {
    goal: StrategicGoal,
    utility: UtilityScore,
}

impl GoalPriority {
    /// Returns the goal identity.
    #[must_use]
    pub const fn goal(self) -> StrategicGoal {
        self.goal
    }
    /// Returns its bounded utility.
    #[must_use]
    pub const fn utility(self) -> UtilityScore {
        self.utility
    }
}

#[derive(Clone, Copy, Debug, Default, Eq, PartialEq)]
struct UnitCounts {
    workers: u32,
    founders: u32,
    military: u32,
    merchants: u32,
    scouts: u32,
}

impl UnitCounts {
    fn include(&mut self, kind: UnitKind) {
        match kind {
            UnitKind::Worker => self.workers += 1,
            UnitKind::Settler => self.founders += 1,
            UnitKind::Merchant => self.merchants += 1,
            UnitKind::Scout => self.scouts += 1,
            _ => self.military += 1,
        }
    }
}

/// Compact recipient-safe facts used by every policy family.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct EmpireAssessment {
    city_count: u32,
    population: i64,
    deployed: UnitCounts,
    visible_enemy_military_count: u32,
    hostile_relation_count: u32,
    worker_gap: u32,
    expansion_gap: u32,
    defense_gap: u32,
    needs_merchant: bool,
    needs_scout: bool,
}

impl EmpireAssessment {
    /// Returns the number of controlled cities.
    #[must_use]
    pub const fn city_count(self) -> u32 {
        self.city_count
    }
    /// Returns the known total controlled population.
    #[must_use]
    pub const fn population(self) -> i64 {
        self.population
    }
    /// Returns controlled workers, excluding queued recruits.
    #[must_use]
    pub const fn worker_count(self) -> u32 {
        self.deployed.workers
    }
    /// Returns controlled city founders, including commanders with settlers.
    #[must_use]
    pub const fn settler_count(self) -> u32 {
        self.deployed.founders
    }
    /// Returns controlled military units.
    #[must_use]
    pub const fn military_count(self) -> u32 {
        self.deployed.military
    }
    /// Returns currently visible foreign military units.
    #[must_use]
    pub const fn visible_enemy_military_count(self) -> u32 {
        self.visible_enemy_military_count
    }
    /// Returns hostile or war relations visible to the recipient.
    #[must_use]
    pub const fn hostile_relation_count(self) -> u32 {
        self.hostile_relation_count
    }
    /// Returns whether another founder improves the current expansion target.
    #[must_use]
    pub const fn needs_settler(self) -> bool {
        self.expansion_gap > 0
    }
    /// Returns whether the city-scaled target still requires more workers.
    #[must_use]
    pub const fn needs_worker(self) -> bool {
        self.worker_gap > 0
    }
    /// Returns whether more recruits are needed to meet the threat-adjusted target.
    #[must_use]
    pub const fn needs_military(self) -> bool {
        self.defense_gap > 0
    }

    pub(crate) const fn needs_unit(self, kind: UnitKind) -> bool {
        match kind {
            UnitKind::Settler => self.needs_settler(),
            UnitKind::Worker => self.needs_worker(),
            UnitKind::Merchant => self.needs_merchant,
            UnitKind::Scout => self.needs_scout,
            _ => self.needs_military(),
        }
    }
}

/// Hierarchical strategic result: empire facts, selected mode, and ordered goals.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct StrategicAssessment {
    empire: EmpireAssessment,
    mode: StrategicMode,
    goals: [GoalPriority; 4],
}

impl StrategicAssessment {
    /// Assesses one revision-bound recipient view with an explicit profile.
    #[must_use]
    pub fn from_snapshot(snapshot: &PlayerViewSnapshot, profile: AiProfile) -> Self {
        let actor = snapshot.recipient_player_id();
        let weights = profile.weights();
        let mut deployed = UnitCounts::default();
        let mut visible_enemy_military_count = 0;
        for unit in snapshot.units() {
            if unit.owner_player_id() != actor {
                visible_enemy_military_count += u32::from(is_military(unit.kind()));
                continue;
            }
            deployed.include(unit.kind());
            if unit.kind() == UnitKind::Commander && is_founder(unit) {
                deployed.founders += 1;
            }
        }

        // Other cities replan after each accepted order. A queued unit meets
        // demand immediately but does not yet contribute to deployed strength.
        let mut committed = deployed;
        let mut city_count = 0_u32;
        let mut population = 0;
        for city in snapshot
            .cities()
            .iter()
            .filter(|city| city.owner_player_id() == actor)
        {
            city_count += 1;
            if let Some(details) = city.owned_details() {
                population += details.population();
                if let Some(queue) = details.production_queue()
                    && let CityProductionTarget::Unit(kind) = queue.target()
                {
                    committed.include(kind);
                }
            }
        }
        let hostile_relation_count =
            count(snapshot.diplomacy().relations().iter().filter(|relation| {
                matches!(
                    relation.status(),
                    DiplomaticRelationStatus::Hostile | DiplomaticRelationStatus::War
                )
            }));
        let mut desired_city_count = desired_city_count(snapshot.turn(), weights);
        if city_count >= desired_city_count && culture::needs_store(snapshot, city_count) {
            desired_city_count = city_count.saturating_add(1);
        }
        let desired_military_count =
            desired_military_count(city_count, visible_enemy_military_count, weights);
        let empire = EmpireAssessment {
            city_count,
            population,
            deployed,
            visible_enemy_military_count,
            hostile_relation_count,
            worker_gap: city_count.saturating_sub(committed.workers),
            expansion_gap: desired_city_count
                .saturating_sub(city_count.saturating_add(committed.founders)),
            defense_gap: desired_military_count.saturating_sub(committed.military),
            // A cyclic route needs two owned cities. Budget one link per
            // additional city and share a single explorer across the empire.
            needs_merchant: committed.merchants < city_count.saturating_sub(1),
            needs_scout: snapshot.fog().enabled() && committed.scouts == 0,
        };
        let mut goals = score_goals(empire, weights);
        goals.sort_unstable_by(|left, right| {
            right
                .utility
                .cmp(&left.utility)
                .then_with(|| left.goal.cmp(&right.goal))
        });
        let mode = mode_for(goals[0].goal, weights);
        Self {
            empire,
            mode,
            goals,
        }
    }

    /// Returns the assessed empire facts.
    #[must_use]
    pub const fn empire(&self) -> EmpireAssessment {
        self.empire
    }
    /// Returns the selected strategic posture.
    #[must_use]
    pub const fn mode(&self) -> StrategicMode {
        self.mode
    }
    /// Returns all goals in descending utility order.
    #[must_use]
    pub const fn goals(&self) -> &[GoalPriority; 4] {
        &self.goals
    }
    /// Returns the highest-utility goal.
    #[must_use]
    pub const fn primary_goal(&self) -> GoalPriority {
        self.goals[0]
    }
}

pub(crate) fn is_founder(unit: &PlayerUnitView) -> bool {
    unit.kind() == UnitKind::Settler
        || (unit.kind() == UnitKind::Commander
            && unit.owned_details().is_some_and(|details| {
                details
                    .army()
                    .iter()
                    .any(|troop| troop.kind() == TroopKind::Settler)
            }))
}

pub(crate) const fn is_military(kind: UnitKind) -> bool {
    !matches!(
        kind,
        UnitKind::Settler | UnitKind::Worker | UnitKind::Merchant | UnitKind::Scout
    )
}

fn score_goals(empire: EmpireAssessment, weights: UtilityWeights) -> [GoalPriority; 4] {
    [
        priority(
            StrategicGoal::Defend,
            weights.aggression(),
            empire
                .defense_gap
                .saturating_add(empire.hostile_relation_count),
        ),
        priority(
            StrategicGoal::Expand,
            weights.expansion(),
            empire.expansion_gap,
        ),
        priority(
            StrategicGoal::DevelopEconomy,
            weights.economy(),
            empire.worker_gap,
        ),
        priority(StrategicGoal::AdvanceScience, weights.science(), 0),
    ]
}

fn priority(goal: StrategicGoal, weight: u32, deficit: u32) -> GoalPriority {
    GoalPriority {
        goal,
        utility: UtilityScore::new(i64::from(weight) + i64::from(deficit) * 20_000),
    }
}

fn mode_for(goal: StrategicGoal, weights: UtilityWeights) -> StrategicMode {
    match goal {
        StrategicGoal::Defend => StrategicMode::Military,
        StrategicGoal::Expand => StrategicMode::Expand,
        StrategicGoal::AdvanceScience if weights.science() >= 12_000 => StrategicMode::TechRush,
        StrategicGoal::DevelopEconomy | StrategicGoal::AdvanceScience => StrategicMode::Consolidate,
    }
}

fn desired_military_count(cities: u32, visible: u32, weights: UtilityWeights) -> u32 {
    if cities == 0 {
        return 1;
    }
    // A small empire needs a spare defender on contact. After that, cover
    // a numerical shortfall instead of adding each rival to the garrisons.
    let reserve = u32::from(cities <= 2 && visible > 0);
    let garrisons = cities.saturating_add(reserve);
    let weighted = (u64::from(cities) * u64::from(weights.aggression())).div_ceil(10_000);
    let pressure = visible.saturating_sub(cities.max(2));
    garrisons
        .max(u32::try_from(weighted).unwrap_or(u32::MAX))
        .max(pressure)
}

fn desired_city_count(turn: u32, weights: UtilityWeights) -> u32 {
    let persona = u32::from(weights.expansion() >= 12_000);
    2_u32
        .saturating_add(turn / 25)
        .saturating_add(persona)
        .min(6)
}

fn count<'a, T: 'a>(values: impl Iterator<Item = &'a T>) -> u32 {
    u32::try_from(values.count()).unwrap_or(u32::MAX)
}

#[cfg(test)]
mod tests {
    use super::{
        StrategicGoal, UtilityScore, desired_city_count, desired_military_count, mode_for, priority,
    };
    use crate::{AiDifficulty, AiPersona, AiProfile, StrategicMode};

    #[test]
    fn garrisons_scale_with_territory_and_aggression() {
        let neutral = AiProfile::default().weights();
        let aggressive = AiProfile::new(AiDifficulty::VeryHard, AiPersona::Aggressive).weights();
        assert_eq!(desired_military_count(0, 0, neutral), 1);
        assert_eq!(desired_military_count(1, 1, neutral), 2);
        assert_eq!(desired_military_count(4, 4, neutral), 4);
        assert_eq!(desired_military_count(4, 4, aggressive), 6);
        assert_eq!(desired_military_count(4, 12, aggressive), 8);
    }

    #[test]
    fn utility_is_bounded_and_goal_modes_are_explicit() {
        assert_eq!(UtilityScore::new(i64::MAX).get(), 1_000_000);
        assert_eq!(UtilityScore::new(i64::MIN).get(), -1_000_000);
        let weights = AiProfile::new(AiDifficulty::VeryHard, AiPersona::Scientific).weights();
        assert_eq!(
            mode_for(StrategicGoal::AdvanceScience, weights),
            StrategicMode::TechRush
        );
        assert_eq!(
            mode_for(StrategicGoal::Defend, weights),
            StrategicMode::Military
        );
        assert_eq!(
            mode_for(StrategicGoal::Expand, weights),
            StrategicMode::Expand
        );
        assert_eq!(
            mode_for(StrategicGoal::DevelopEconomy, weights),
            StrategicMode::Consolidate
        );
        assert_eq!(
            priority(StrategicGoal::Defend, 10_000, 2).utility().get(),
            50_000
        );
        assert_eq!(desired_city_count(50, weights), 4);
    }
}
