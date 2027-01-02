mod route;
#[cfg(test)]
mod route_tests;
pub use route::OwnedRouteView;

use aonw_content::MapDefinition;
use aonw_domain::{
    ArmyTroop, ArtifactId, BypassStop, FogVisibility, GameState, HexCoord, MerchantTradeRoute,
    PlayerId, QueuedMovePath, SupplyReturnStop, Unit, UnitActivity, UnitId, UnitKind, UnitPosture,
};

/// Complete unit state disclosed only to the owning recipient.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct OwnedUnitDetailsView {
    army_supply: Option<bool>,
    supply_return_stop: Option<SupplyReturnStop>,
    bypass_stop: Option<BypassStop>,
    repair_stop: Option<BypassStop>,
    improvement_repair_stop: Option<BypassStop>,
    actions: aonw_engine::UnitActionAvailability,
    work: aonw_engine::UnitWorkState,
    army: Box<[ArmyTroop]>,
    queued_path: Option<Box<OwnedRouteView<QueuedMovePath>>>,
    merchant_trade_route: Option<Box<OwnedRouteView<MerchantTradeRoute>>>,
    activity: UnitActivity,
    worker_build_charges: u32,
    experience_points: u32,
}

impl OwnedUnitDetailsView {
    /// Whether this unit currently qualifies for supplied fortified recovery.
    #[must_use]
    pub const fn has_army_supply(&self) -> bool {
        matches!(self.army_supply, Some(true))
    }

    /// Whether this unit is eligible for army supply but has no delivery.
    #[must_use]
    pub const fn needs_army_supply(&self) -> bool {
        matches!(self.army_supply, Some(false))
    }

    /// Why an automatic return stopped while this unit still needs delivery.
    #[must_use]
    pub const fn supply_return_stop(&self) -> Option<SupplyReturnStop> {
        self.supply_return_stop
    }

    /// Last interrupted bypass, including its previously confirmed endpoint.
    #[must_use]
    pub const fn bypass_stop(&self) -> Option<BypassStop> {
        self.bypass_stop
    }

    /// Unresolved repair interruption, visible only to this worker's owner.
    #[must_use]
    pub const fn repair_stop(&self) -> Option<BypassStop> {
        self.repair_stop
    }

    /// Unresolved field improvement repair interruption, visible only to this worker's owner.
    #[must_use]
    pub const fn improvement_repair_stop(&self) -> Option<BypassStop> {
        self.improvement_repair_stop
    }

    /// Returns the same work classification used by pending turn actions.
    #[must_use]
    pub const fn work(&self) -> aonw_engine::UnitWorkState {
        self.work
    }

    /// Returns authoritative action affordances for this recipient.
    #[must_use]
    pub const fn actions(&self) -> aonw_engine::UnitActionAvailability {
        self.actions
    }

    /// Returns army troops in canonical order.
    #[must_use]
    pub const fn army(&self) -> &[ArmyTroop] {
        &self.army
    }
    /// Returns the persisted manual route.
    #[must_use]
    pub fn queued_path(&self) -> Option<&OwnedRouteView<QueuedMovePath>> {
        self.queued_path.as_deref()
    }
    /// Returns the persisted merchant route.
    #[must_use]
    pub fn merchant_trade_route(&self) -> Option<&OwnedRouteView<MerchantTradeRoute>> {
        self.merchant_trade_route.as_deref()
    }
    /// Returns all mutually exclusive and independent activity slots.
    #[must_use]
    pub const fn activity(&self) -> &UnitActivity {
        &self.activity
    }
    /// Returns remaining worker construction charges.
    #[must_use]
    pub const fn worker_build_charges(&self) -> u32 {
        self.worker_build_charges
    }
    /// Returns accumulated unit experience.
    #[must_use]
    pub const fn experience_points(&self) -> u32 {
        self.experience_points
    }
}

/// Recipient-safe unit view for presentation.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct PlayerUnitView {
    id: UnitId,
    owner_player_id: PlayerId,
    kind: UnitKind,
    name: Box<str>,
    col: i32,
    row: i32,
    movement_units: u32,
    posture: UnitPosture,
    hit_points: Option<u32>,
    maximum_hit_points: Option<u32>,
    carried_artifact_id: Option<ArtifactId>,
    threatened_hexes: Box<[HexCoord]>,
    owned_details: Option<OwnedUnitDetailsView>,
}

impl PlayerUnitView {
    pub(crate) fn from_unit(
        state: &GameState,
        ruleset: &aonw_content::RulesetDefinition,
        unit: &Unit,
        disclose_worker: bool,
    ) -> Self {
        let maximum_hit_points = unit
            .hit_points()
            .and_then(|_| aonw_engine::unit_max_hit_points(state, ruleset, unit));
        Self {
            id: unit.id().clone(),
            owner_player_id: unit.owner_player_id().clone(),
            kind: unit.kind(),
            name: unit.name().into(),
            col: unit.position().col(),
            row: unit.position().row(),
            movement_units: unit.movement_units().get(),
            posture: unit.posture(),
            hit_points: unit.hit_points(),
            maximum_hit_points,
            carried_artifact_id: unit.carried_artifact_id().cloned(),
            threatened_hexes: Box::default(),
            owned_details: disclose_worker.then(|| OwnedUnitDetailsView {
                army_supply: None,
                supply_return_stop: None,
                bypass_stop: unit.bypass_stop(),
                repair_stop: unit.repair_stop(),
                improvement_repair_stop: unit.improvement_repair_stop(),
                actions: aonw_engine::UnitActionAvailability::default(),
                work: aonw_engine::unit_work_state(unit),
                army: unit.army().to_vec().into_boxed_slice(),
                queued_path: unit.queued_path().and_then(|route| {
                    OwnedRouteView::new(state, ruleset, unit, route.clone(), route.steps())
                }),
                merchant_trade_route: unit.merchant_trade_route().and_then(|route| {
                    OwnedRouteView::new(state, ruleset, unit, route.clone(), route.steps())
                }),
                activity: unit.activity().clone(),
                worker_build_charges: unit.worker_build_charges(),
                experience_points: unit.experience_points(),
            }),
        }
    }

    /// Returns the unit identifier.
    #[must_use]
    pub const fn id(&self) -> &UnitId {
        &self.id
    }
    /// Returns the visible owner identifier.
    #[must_use]
    pub const fn owner_player_id(&self) -> &PlayerId {
        &self.owner_player_id
    }
    /// Returns the visible unit kind.
    #[must_use]
    pub const fn kind(&self) -> UnitKind {
        self.kind
    }
    /// Returns the authored display name.
    #[must_use]
    pub fn name(&self) -> &str {
        &self.name
    }
    /// Returns the map column.
    #[must_use]
    pub const fn col(&self) -> i32 {
        self.col
    }
    /// Returns the map row.
    #[must_use]
    pub const fn row(&self) -> i32 {
        self.row
    }
    /// Returns current fixed-point movement units.
    #[must_use]
    pub const fn movement_units(&self) -> u32 {
        self.movement_units
    }
    /// Returns the persistent unit posture.
    #[must_use]
    pub const fn posture(&self) -> UnitPosture {
        self.posture
    }
    /// Returns public combat health when the unit type uses it.
    #[must_use]
    pub const fn hit_points(&self) -> Option<u32> {
        self.hit_points
    }
    /// Returns authoritative maximum combat health when explicit health is used.
    #[must_use]
    pub const fn maximum_hit_points(&self) -> Option<u32> {
        self.maximum_hit_points
    }
    /// Returns the publicly visible carried artifact.
    #[must_use]
    pub const fn carried_artifact_id(&self) -> Option<&ArtifactId> {
        self.carried_artifact_id.as_ref()
    }
    /// Returns exact recipient-inspectable coordinates threatened by this unit.
    #[must_use]
    pub const fn threatened_hexes(&self) -> &[HexCoord] {
        &self.threatened_hexes
    }
    /// Returns complete private state only for a recipient-owned unit.
    #[must_use]
    pub const fn owned_details(&self) -> Option<&OwnedUnitDetailsView> {
        self.owned_details.as_ref()
    }
}

pub(crate) fn visible_units(
    state: &GameState,
    actor: &PlayerId,
    map: &MapDefinition,
    ruleset: &aonw_content::RulesetDefinition,
) -> Vec<PlayerUnitView> {
    let mut supply = aonw_engine::ArmySupplyResolver::new(state, map, ruleset);
    state
        .units()
        .iter()
        .filter(|unit| {
            unit.owner_player_id() == actor
                || state.fog_of_war().visibility(actor, unit.position()) == FogVisibility::Visible
        })
        .map(|unit| {
            let disclose_worker = unit.owner_player_id() == actor;
            let mut view = PlayerUnitView::from_unit(state, ruleset, unit, disclose_worker);
            if let Some(details) = &mut view.owned_details {
                details.army_supply = supply.delivery_status(unit);
                if details.needs_army_supply() {
                    details.supply_return_stop = unit.supply_return_stop();
                }
                details.actions = aonw_engine::unit_action_availability(
                    state,
                    aonw_engine::EngineContext::canonical(actor, map, ruleset),
                    unit,
                );
            }
            view.threatened_hexes =
                aonw_engine::unit_threatened_hexes(state, map, ruleset, unit, actor);
            view
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
    use aonw_domain::{
        FogOfWarState, GameState, HexCoord, HexGridBounds, MovementUnits, PlayerFogState, PlayerId,
        StateRevision, Unit, UnitId, UnitKind, UnitOccupancyPolicy,
    };

    use super::visible_units;

    #[test]
    fn only_the_owner_can_see_a_supply_return_stop_for_an_unsupplied_unit() {
        let owner = PlayerId::new("player-1").unwrap();
        let viewer = PlayerId::new("player-2").unwrap();
        let reason = aonw_domain::SupplyReturnStop::EnemyRange;
        let guard = Unit::builder(
            UnitId::new("guard").unwrap(),
            owner.clone(),
            UnitKind::Warrior,
            "Guard",
            HexCoord::new(1, 1),
            MovementUnits::new(10),
        )
        .with_supply_return_stop(Some(reason))
        .build()
        .unwrap();
        let state = GameState::try_new(
            StateRevision::INITIAL,
            1,
            HexGridBounds::new(3, 3).unwrap(),
            UnitOccupancyPolicy::Exclusive,
            [guard],
        )
        .unwrap();
        let map = map(3, 3);
        let rules = RulesetDefinition::standard();
        let private_view = visible_units(&state, &owner, &map, rules);
        let details = private_view[0].owned_details().unwrap();
        assert!(details.needs_army_supply());
        assert_eq!(details.supply_return_stop(), Some(reason));
        let foreign = visible_units(&state, &viewer, &map, rules);
        assert!(foreign[0].owned_details().is_none());
    }

    #[test]
    fn visible_units_have_stable_identifier_order() {
        let actor = PlayerId::new("player-1").expect("player id");
        let state = GameState::try_new(
            StateRevision::INITIAL,
            0,
            HexGridBounds::new(5, 5).expect("bounds"),
            UnitOccupancyPolicy::Exclusive,
            [
                unit("unit-z", &actor, HexCoord::new(1, 1)),
                unit("unit-a", &actor, HexCoord::new(2, 1)),
            ],
        )
        .expect("state");

        let map = map(5, 5);
        let identifiers = visible_units(&state, &actor, &map, RulesetDefinition::standard())
            .into_iter()
            .map(|unit| unit.id().as_str().to_owned())
            .collect::<Vec<_>>();
        assert_eq!(identifiers, ["unit-a", "unit-z"]);
    }

    #[test]
    fn visible_units_never_leak_foreign_units_through_fog() {
        let actor = PlayerId::new("player-1").expect("actor id");
        let foreign = PlayerId::new("player-2").expect("foreign id");
        let visible = HexCoord::new(2, 1);
        let discovered = HexCoord::new(3, 1);
        let owned_hidden = HexCoord::new(4, 1);
        let foreign_hidden = HexCoord::new(5, 1);
        let fog =
            FogOfWarState::try_new([PlayerFogState::new(actor.clone(), [discovered], [visible])])
                .expect("fog");
        let state = GameState::builder(
            StateRevision::INITIAL,
            0,
            HexGridBounds::new(6, 4).expect("bounds"),
            UnitOccupancyPolicy::Exclusive,
            [
                unit("owned-hidden", &actor, owned_hidden),
                unit("foreign-visible", &foreign, visible),
                unit("foreign-discovered", &foreign, discovered),
                unit("foreign-hidden", &foreign, foreign_hidden),
            ],
        )
        .with_fog_of_war(fog)
        .try_build()
        .expect("state");

        let map = map(6, 4);
        let views = visible_units(&state, &actor, &map, RulesetDefinition::standard());
        let identifiers = views
            .iter()
            .map(|unit| unit.id().as_str().to_owned())
            .collect::<Vec<_>>();
        assert_eq!(identifiers, ["foreign-visible", "owned-hidden"]);
        assert_eq!(
            views[0].threatened_hexes(),
            [HexCoord::new(2, 1), HexCoord::new(3, 1)]
        );
        assert!(views[1].threatened_hexes().is_empty());
    }

    #[test]
    fn multi_row_threats_follow_recipient_coordinate_order() {
        let actor = PlayerId::new("player-1").expect("actor id");
        let foreign = PlayerId::new("player-2").expect("foreign id");
        let state = GameState::try_new(
            StateRevision::INITIAL,
            0,
            HexGridBounds::new(4, 3).expect("bounds"),
            UnitOccupancyPolicy::Exclusive,
            [
                unit("owned", &actor, HexCoord::new(3, 2)),
                unit("foreign", &foreign, HexCoord::new(1, 1)),
            ],
        )
        .expect("state");
        let views = visible_units(&state, &actor, &map(4, 3), RulesetDefinition::standard());
        assert_eq!(
            views[0].threatened_hexes(),
            [
                HexCoord::new(0, 1),
                HexCoord::new(0, 2),
                HexCoord::new(1, 0),
                HexCoord::new(1, 1),
                HexCoord::new(1, 2),
                HexCoord::new(2, 1),
                HexCoord::new(2, 2),
            ]
        );
        assert!(views[1].threatened_hexes().is_empty());
    }

    #[test]
    fn visible_unit_health_includes_authoritative_maximum() {
        let actor = PlayerId::new("player-1").expect("actor id");
        let damaged = Unit::builder(
            UnitId::new("damaged").expect("unit id"),
            actor.clone(),
            UnitKind::Commander,
            "Commander",
            HexCoord::new(1, 1),
            MovementUnits::new(10),
        )
        .with_hit_points(Some(3))
        .build()
        .expect("unit");
        let state = GameState::try_new(
            StateRevision::INITIAL,
            0,
            HexGridBounds::new(3, 3).expect("bounds"),
            UnitOccupancyPolicy::Exclusive,
            [damaged],
        )
        .expect("state");

        let map = map(3, 3);
        let view = visible_units(&state, &actor, &map, RulesetDefinition::standard())
            .into_iter()
            .next()
            .expect("visible unit");
        assert_eq!(view.hit_points(), Some(3));
        assert_eq!(view.maximum_hit_points(), Some(8));
    }

    fn unit(id: &str, actor: &PlayerId, position: HexCoord) -> Unit {
        Unit::builder(
            UnitId::new(id).expect("unit id"),
            actor.clone(),
            UnitKind::Commander,
            "Commander",
            position,
            MovementUnits::new(10),
        )
        .build()
        .expect("unit")
    }

    fn map(cols: u16, rows: u16) -> MapDefinition {
        let tiles = (0..rows)
            .flat_map(|row| {
                (0..cols).map(move |col| {
                    TileDefinition::try_new_for_simulation(
                        HexCoord::new(i32::from(col), i32::from(row)),
                        vec![TerrainType::Plains],
                        Vec::new(),
                        0,
                    )
                    .expect("tile")
                })
            })
            .collect();
        MapDefinition::try_new(
            "test-map",
            GridLayout::OddQFlatTop,
            cols,
            rows,
            tiles,
            Vec::new(),
        )
        .expect("map")
    }
}
