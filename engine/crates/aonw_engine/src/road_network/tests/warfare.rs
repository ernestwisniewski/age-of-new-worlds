use std::collections::BTreeSet;

use aonw_domain::{
    CityConquestAction, CombatState, FieldImprovement, FieldImprovementKind, InfrastructureState,
    IntendedAttack, InteractionState, UnitBuilder, UnitPosture,
};

use super::{army_supply::terrain, *};
use crate::{
    ArmySupplyResolver, CommandRejectionCode as Code, EngineContext, GameEngine, PlayerCommand,
    UnitActionCommand, UnitActionOptionsQuery, movement,
};

#[path = "field_damage.rs"]
mod field_damage;
#[path = "impact.rs"]
mod impact;

fn actor() -> UnitId {
    UnitId::new("acting-unit").unwrap()
}

fn ready(player: PlayerId, kind: UnitKind, points: u32) -> UnitBuilder {
    Unit::builder(
        actor(),
        player,
        kind,
        "Unit",
        LINK,
        MovementUnits::new(points),
    )
}

fn soldier() -> Unit {
    ready(visitor(), UnitKind::Warrior, 1).build().unwrap()
}

fn worker() -> Unit {
    ready(owner(), UnitKind::Worker, 2)
        .with_worker_build_charges(3)
        .build()
        .unwrap()
}

fn infrastructure(condition: TransportCondition) -> InfrastructureState {
    let city = Some(CityId::new("west").unwrap());
    let farm = FieldImprovement::new(LINK, FieldImprovementKind::Farm, city.clone());
    let road = TransportSegment::road(LINK, condition, owner(), city);
    InfrastructureState::try_new([farm], TransportNetwork::try_new([road]).unwrap()).unwrap()
}

fn change(state: GameState, target: TransportCondition) -> GameState {
    let map = terrain(&[]);
    let actor = actor();
    let unit = state.unit(&actor).unwrap();
    let player = unit.owner_player_id().clone();
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
    let revision = state.revision().get();
    let query = UnitActionOptionsQuery::new(revision, &actor);
    let options = GameEngine::unit_action_options(&state, context, query).unwrap();
    let pillage = target == TransportCondition::Pillaged;
    assert_eq!(
        (options.can_pillage_road, options.can_repair_road),
        (pillage, !pillage)
    );
    let payload = UnitActionCommand::new(revision, &actor);
    let command = if pillage {
        PlayerCommand::PillageRoad(payload)
    } else {
        PlayerCommand::RepairRoad(payload)
    };
    assert_eq!(command.event_budget(&state).maximum(), 0);
    let before = state.clone();
    let transition = GameEngine::apply_player_owned(state, context, command).unwrap();
    assert!(transition.is_accepted(), "{:?}", transition.rejection());
    assert!(transition.events().is_empty());
    let next = transition.into_parts().state;
    assert_eq!(next.revision().get(), revision + 1);
    assert_eq!(next.infrastructure(), &infrastructure(target));
    assert_ne!(
        before.transport_network().routing_fingerprint(),
        next.transport_network().routing_fingerprint()
    );
    assert_eq!(before.economy(), next.economy());
    assert_eq!(before.diplomacy(), next.diplomacy());
    assert_eq!(before.fog_of_war(), next.fog_of_war());
    assert_eq!(before.interaction(), next.interaction());
    let updated = next.unit(&actor).unwrap();
    assert_eq!(updated.movement_units(), MovementUnits::ZERO);
    assert_eq!(
        updated.worker_build_charges(),
        before.unit(&actor).unwrap().worker_build_charges()
    );
    assert!(updated.road_action_spent());
    next
}

fn assert_link(state: &GameState, connected: bool) {
    let map = terrain(&[]);
    let rules = RulesetDefinition::standard();
    let network = RoadNetwork::for_player(state, &owner(), rules);
    assert_eq!(network.connected_count(), if connected { 2 } else { 0 });
    let local = Unit::builder(
        UnitId::new("guard").unwrap(),
        owner(),
        UnitKind::Warrior,
        "Guard",
        WEST,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let supplied = ArmySupplyResolver::new(state, &map, rules).supplied(&local);
    assert_eq!(supplied, connected);
}

#[test]
fn pillaging_cuts_an_unseen_owners_link_until_a_worker_repairs_it() {
    // The enemy cannot cause a passive blockade while hidden from the owner.
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(owner(), [WEST, LINK, EAST], [WEST, EAST]),
        PlayerFogState::new(visitor(), [LINK], [LINK]),
    ])
    .unwrap();
    let state = diplomatic_world([soldier()], DiplomaticRelationStatus::War)
        .with_infrastructure(infrastructure(TransportCondition::Operational))
        .with_fog_of_war(fog)
        .try_build()
        .unwrap();
    assert_link(&state, true);
    let broken = change(state, TransportCondition::Pillaged);
    assert_link(&broken, false);
    // Enemy gone, no war and no blockade. Damage alone still interrupts supply.
    let crew = diplomatic_world([worker()], DiplomaticRelationStatus::Hostile)
        .with_infrastructure(broken.infrastructure().clone())
        .try_build()
        .unwrap();
    assert_link(&crew, false);
    let step = |state: &GameState| {
        let map = terrain(&[]);
        let player = owner();
        let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard())
            .with_world(state);
        let id = actor();
        let query = movement::TerrainMovementQuery::new(state.revision().get(), &id, WEST);
        movement::plan_terrain_route(state, context, query)
            .unwrap()
            .total_cost()
    };
    assert_eq!(step(&crew), MovementUnits::new(2));
    let fixed = change(crew, TransportCondition::Operational);
    assert_link(&fixed, true);
    assert_eq!(step(&fixed), MovementUnits::new(1));
}

fn assert_unavailable(builder: GameStateBuilder, expected: Code) {
    let state = builder.try_build().unwrap();
    let map = terrain(&[]);
    let id = actor();
    let unit = state.unit(&id).unwrap();
    let context =
        EngineContext::canonical(unit.owner_player_id(), &map, RulesetDefinition::standard());
    let rev = state.revision().get();
    let options =
        GameEngine::unit_action_options(&state, context, UnitActionOptionsQuery::new(rev, &id))
            .unwrap();
    assert!(!options.can_pillage_road && !options.can_repair_road);
    assert_eq!(options.road_impact, None);
    let action = UnitActionCommand::new(rev, &id);
    for command in [
        PlayerCommand::PillageRoad(action),
        PlayerCommand::RepairRoad(action),
    ] {
        let result = GameEngine::apply_player_owned(state.clone(), context, command).unwrap();
        assert_eq!(result.rejection().unwrap().code(), expected);
        assert_eq!(result.state(), &state);
    }
}

#[test]
fn only_visible_working_enemy_roads_at_war_are_eligible_and_ownership_survives_damage() {
    let war = DiplomaticRelationStatus::War;
    let denied = Code::UnitUnavailable;
    let damaged = infrastructure(TransportCondition::Pillaged);
    for kind in [
        UnitKind::Warship,
        UnitKind::ReconPlane,
        UnitKind::Worker,
        UnitKind::Settler,
    ] {
        let unit = ready(visitor(), kind, 6).build().unwrap();
        assert_unavailable(diplomatic_world([unit], war), denied);
    }
    assert_unavailable(
        diplomatic_world([soldier()], DiplomaticRelationStatus::Hostile),
        denied,
    );
    assert_unavailable(
        diplomatic_world([soldier()], war).with_fog_of_war(fog(&[LINK])),
        denied,
    );
    assert_unavailable(
        diplomatic_world([soldier()], war).with_transport_network(TransportNetwork::default()),
        denied,
    );
    assert_unavailable(
        diplomatic_world([soldier()], war).with_infrastructure(damaged.clone()),
        denied,
    );
    let other_worker = ready(visitor(), UnitKind::Worker, 2).build().unwrap();
    assert_unavailable(
        diplomatic_world([other_worker], war).with_infrastructure(damaged.clone()),
        denied,
    );
    let guard = ready(owner(), UnitKind::Warrior, 6).build().unwrap();
    assert_unavailable(world([guard.clone()]), denied);
    assert_unavailable(world([guard]).with_infrastructure(damaged.clone()), denied);
    assert_unavailable(world([worker()]), denied);
    assert_unavailable(
        diplomatic_world([worker()], war)
            .with_infrastructure(damaged)
            .with_fog_of_war(fog(&[])),
        denied,
    );
}

#[test]
fn standing_orders_and_spent_movement_prevent_road_actions() {
    let war = DiplomaticRelationStatus::War;
    for posture in [UnitPosture::Fortified, UnitPosture::AutoExploring] {
        let unit = ready(visitor(), UnitKind::Warrior, 4)
            .with_posture(posture)
            .build()
            .unwrap();
        assert_unavailable(diplomatic_world([unit], war), Code::UnitBusy);
    }
    assert_unavailable(
        diplomatic_world([soldier().after_skip_turn()], war),
        Code::UnitExhausted,
    );
    let skip = InteractionState::default().after_skip(&soldier());
    assert_unavailable(
        diplomatic_world([soldier().after_skip_turn()], war).with_interaction(skip),
        Code::UnitBusy,
    );
    let intended = IntendedAttack::new(
        actor(),
        WEST,
        StateRevision::INITIAL,
        visitor(),
        CityConquestAction::Capture,
    );
    assert_unavailable(
        diplomatic_world([soldier()], war).with_combat(CombatState::try_new([intended]).unwrap()),
        Code::UnitBusy,
    );
    let assigned = worker().after_worker_assigned(LINK);
    assert_unavailable(
        world([assigned]).with_infrastructure(infrastructure(TransportCondition::Pillaged)),
        Code::UnitBusy,
    );
}

#[test]
fn stale_foreign_and_out_of_turn_commands_do_not_touch_roads() {
    let state = diplomatic_world([soldier()], DiplomaticRelationStatus::War)
        .try_build()
        .unwrap();
    let map = terrain(&[]);
    let id = actor();
    let rev = state.revision().get();
    for (actor, version, can_act, expected) in [
        (visitor(), rev + 1, true, Code::StaleRevision),
        (owner(), rev, true, Code::UnitNotControlled),
        (visitor(), rev, false, Code::TurnPlayerNotActive),
    ] {
        let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard())
            .with_action_permission(can_act);
        let query = UnitActionOptionsQuery::new(version, &id);
        let options = GameEngine::unit_action_options(&state, context, query);
        if can_act {
            assert_eq!(options.unwrap_err(), expected);
        } else {
            assert!(!options.unwrap().can_pillage_road);
        }
        let action = UnitActionCommand::new(version, &id);
        for command in [
            PlayerCommand::PillageRoad(action),
            PlayerCommand::RepairRoad(action),
        ] {
            let result = GameEngine::apply_player_owned(state.clone(), context, command).unwrap();
            assert_eq!(result.rejection().unwrap().code(), expected);
            assert_eq!(result.state(), &state);
        }
    }
}

#[test]
fn no_refund_from_skip_cancel_fortification_or_manual_movement_until_owner_reset() {
    let map = terrain(&[]);
    let player = visitor();
    let rules = RulesetDefinition::standard();
    let context = EngineContext::canonical(&player, &map, rules);
    let state = diplomatic_world([soldier()], DiplomaticRelationStatus::War)
        .with_infrastructure(infrastructure(TransportCondition::Operational))
        .try_build()
        .unwrap();
    let mut spent = change(state, TransportCondition::Pillaged);
    let id = actor();
    let unmarked = spent
        .clone()
        .into_after_unit_action(
            spent.revision(),
            soldier().after_skip_turn(),
            InteractionState::default(),
            None,
        )
        .unwrap();
    assert_ne!(
        GameEngine::state_digest(&spent),
        GameEngine::state_digest(&unmarked)
    );
    for action in [
        PlayerCommand::CancelUnitAction,
        PlayerCommand::SkipUnitTurn,
        PlayerCommand::CancelUnitAction,
        PlayerCommand::FortifyUnit,
        PlayerCommand::CancelUnitAction,
    ] {
        let payload = UnitActionCommand::new(spent.revision().get(), &id);
        let next = GameEngine::apply_player_owned(spent, context, action(payload)).unwrap();
        assert!(next.is_accepted());
        spent = next.into_parts().state;
        let unit = spent.unit(&id).unwrap();
        assert_eq!(unit.movement_units(), MovementUnits::ZERO);
        assert!(unit.road_action_spent());
        let query = movement::TerrainMovementQuery::new(spent.revision().get(), &id, BYPASS);
        let plan = movement::plan_terrain_route(&spent, context.with_world(&spent), query).unwrap();
        assert!(!plan.target_reachable_this_turn());
        assert_eq!(plan.available_movement(), MovementUnits::ZERO);
    }
    for scope in [owner(), visitor()] {
        let progress = movement::advance_turn_movement(
            &spent,
            &map,
            rules,
            std::slice::from_ref(&scope),
            spent.diplomacy().clone(),
            &BTreeSet::new(),
        )
        .unwrap();
        let unit = progress.units.iter().find(|unit| unit.id() == &id).unwrap();
        assert_eq!(unit.road_action_spent(), scope != player);
        assert_eq!(unit.movement_units().is_positive(), scope == player);
    }
}
