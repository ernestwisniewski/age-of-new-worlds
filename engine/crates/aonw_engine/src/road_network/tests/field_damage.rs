use super::*;
use aonw_domain::FieldImprovementKind as Kind;

const WAR: DiplomaticRelationStatus = DiplomaticRelationStatus::War;

fn site(kind: Kind, damaged: bool) -> InfrastructureState {
    let city = Some(CityId::new("west").unwrap());
    let field = FieldImprovement::new(LINK, kind, city).with_pillaged(damaged);
    InfrastructureState::try_new([field], roads(&[LINK])).unwrap()
}

fn manipulate(state: &GameState, pillage: bool) -> GameState {
    let map = terrain(&[]);
    let id = actor();
    let unit = state.unit(&id).unwrap();
    let player = unit.owner_player_id().clone();
    let context = EngineContext::canonical(&player, &map, RulesetDefinition::standard());
    let revision = state.revision().get();
    let digest = GameEngine::state_digest(state);
    let options =
        GameEngine::unit_action_options(state, context, UnitActionOptionsQuery::new(revision, &id))
            .unwrap();
    assert_eq!(GameEngine::state_digest(state), digest);
    assert_eq!(
        (
            options.can_pillage_improvement,
            options.can_repair_improvement
        ),
        (pillage, !pillage)
    );
    let impact = options.improvement_impact.unwrap();
    let field = &state.field_improvements()[0];
    assert_eq!(impact.kind, field.kind());
    assert_eq!((impact.resource, impact.amount_per_turn), (None, 0));
    let delta = context
        .ruleset()
        .worker()
        .improvement(field.kind())
        .unwrap()
        .yield_delta();
    assert_eq!(
        (impact.food, impact.production, impact.gold, impact.defense),
        (
            delta.food().unsigned_abs(),
            delta.production().unsigned_abs(),
            delta.gold().unsigned_abs(),
            delta.defense().unsigned_abs()
        )
    );
    assert_eq!(options.can_pillage_road, pillage);
    let payload = UnitActionCommand::new(revision, &id);
    let cmd = if pillage {
        PlayerCommand::PillageImprovement(payload)
    } else {
        PlayerCommand::RepairImprovement(payload)
    };
    assert_eq!(cmd.event_budget(state).maximum(), 0);
    let transition = GameEngine::apply_player_owned(state.clone(), context, cmd).unwrap();
    assert!(transition.is_accepted(), "{:?}", transition.rejection());
    let next = transition.into_parts().state;
    assert_eq!(next.revision().get(), revision + 1);
    let changed = next.unit(&id).unwrap();
    assert_eq!(changed.movement_units(), MovementUnits::ZERO);
    assert!(changed.road_action_spent());
    assert_eq!(changed.worker_build_charges(), unit.worker_build_charges());
    assert_eq!(
        &field.clone().with_pillaged(pillage),
        &next.field_improvements()[0]
    );
    assert_eq!(next.transport_network(), state.transport_network());
    assert_eq!(next.diplomacy(), state.diplomacy());
    assert_eq!(next.economy(), state.economy());
    let spent = GameEngine::unit_action_options(
        &next,
        context,
        UnitActionOptionsQuery::new(revision + 1, &id),
    )
    .unwrap();
    assert!(
        !spent.can_pillage_road && !spent.can_repair_road && spent.improvement_impact.is_none()
    );
    next
}

#[test]
fn pillaging_and_repairing_preserve_road_and_spend_shared_movement_only() {
    for kind in [
        Kind::Farm,
        Kind::RiverFarm,
        Kind::Mine,
        Kind::CoalShaft,
        Kind::BauxiteMine,
        Kind::UraniumMine,
        Kind::OilWell,
    ] {
        let world = |damaged| {
            diplomatic_world([soldier()], WAR)
                .with_infrastructure(site(kind, damaged))
                .try_build()
                .unwrap()
        };
        let initial = world(false);
        assert_ne!(
            GameEngine::state_digest(&initial),
            GameEngine::state_digest(&world(true))
        );
        let broken = manipulate(&initial, true);
        let crew = diplomatic_world([worker()], DiplomaticRelationStatus::Hostile)
            .with_infrastructure(broken.infrastructure().clone())
            .try_build()
            .unwrap();
        let restored = manipulate(&crew, false);
        assert_eq!(restored.infrastructure(), &site(kind, false));
    }
}

fn denied(builder: GameStateBuilder, reason: Code) {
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
    assert!(!options.can_pillage_improvement && !options.can_repair_improvement);
    assert!(options.improvement_impact.is_none());
    let action = UnitActionCommand::new(rev, &id);
    for cmd in [
        PlayerCommand::PillageImprovement(action),
        PlayerCommand::RepairImprovement(action),
    ] {
        let result = GameEngine::apply_player_owned(state.clone(), context, cmd).unwrap();
        assert_eq!(result.rejection().unwrap().code(), reason);
        assert_eq!(result.state(), &state);
    }
}

#[test]
fn pillage_requires_a_visible_intact_enemy_site_at_war() {
    let at = |unit| diplomatic_world([unit], WAR).with_infrastructure(site(Kind::Farm, false));
    let unavailable = Code::UnitUnavailable;
    for kind in [
        UnitKind::Worker,
        UnitKind::Settler,
        UnitKind::Warship,
        UnitKind::ReconPlane,
    ] {
        denied(at(ready(visitor(), kind, 2).build().unwrap()), unavailable);
    }
    denied(at(soldier()).with_fog_of_war(fog(&[LINK])), unavailable);
    denied(at(worker()), unavailable);
    denied(at(soldier().after_skip_turn()), Code::UnitExhausted);
    denied(at(soldier().after_fortify()), Code::UnitBusy);
    denied(
        diplomatic_world([soldier()], DiplomaticRelationStatus::Hostile)
            .with_infrastructure(site(Kind::Mine, false)),
        unavailable,
    );
    denied(
        at(soldier()).with_infrastructure(site(Kind::Mine, true)),
        unavailable,
    );
    denied(
        at(soldier()).with_infrastructure(site(Kind::FishingBoats, false)),
        unavailable,
    );
    denied(
        at(soldier()).with_infrastructure(InfrastructureState::default()),
        unavailable,
    );
    let foreign = ready(visitor(), UnitKind::Worker, 2).build().unwrap();
    denied(
        at(foreign).with_infrastructure(site(Kind::Farm, true)),
        unavailable,
    );
}

#[test]
fn stale_and_obscured_orders_are_rejected_without_affecting_the_site() {
    let id = actor();
    let raider = visitor();
    let state = diplomatic_world([soldier()], WAR)
        .with_infrastructure(site(Kind::Mine, false))
        .try_build()
        .unwrap();
    let map = terrain(&[]);
    let water = terrain(&[LINK]);
    let rev = state.revision().get();
    for (tiles, expected, code) in [
        (&map, rev + 1, Code::StaleRevision),
        (&water, rev, Code::UnitUnavailable),
    ] {
        let ctx = EngineContext::canonical(&raider, tiles, RulesetDefinition::standard());
        let cmd = PlayerCommand::PillageImprovement(UnitActionCommand::new(expected, &id));
        let result = GameEngine::apply_player_owned(state.clone(), ctx, cmd).unwrap();
        assert_eq!(result.rejection().unwrap().code(), code);
        assert_eq!(result.state(), &state);
    }
}
