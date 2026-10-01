use aonw_domain::{GameOutcome, GameOutcomeCondition, UnitActivity};
use aonw_engine::{
    MerchantActionAvailability as Availability, UnitLogisticsOptions, stored_route_step_turns,
};

use super::*;

fn options(state: &GameState, map: &MapDefinition, actor: &PlayerId) -> UnitLogisticsOptions {
    let before = state.clone();
    let QueryResult::UnitLogisticsOptions(result) = GameEngine::query(
        state,
        EngineContext::canonical(actor, map, RulesetDefinition::standard()),
        GameQuery::UnitLogisticsOptions(UnitLogisticsOptionsQuery::new(
            state.revision().get(),
            &unit_id("merchant-1"),
        )),
    )
    .expect("options") else {
        panic!("logistics options")
    };
    assert_eq!(state, &before, "options cannot mutate canonical state");
    result
}

fn merchant(position: HexCoord, movement: u32) -> aonw_domain::UnitBuilder {
    Unit::builder(
        unit_id("merchant-1"),
        player("player-1"),
        UnitKind::Merchant,
        "merchant",
        position,
        MovementUnits::new(movement),
    )
}

#[test]
fn merchant_eta_matches_native_stored_route_timing_for_spent_current_turn() {
    let map = map(7, 3);
    let actor = player("player-1");
    for movement in [0, 1, 2, 6] {
        let source = merchant(HexCoord::new(0, 1), movement)
            .build()
            .expect("merchant");
        let state = state(
            &map,
            vec![source.clone()],
            vec![
                city("city-a", &actor, source.position()),
                city("city-b", &actor, HexCoord::new(6, 1)),
            ],
            FogOfWarState::default(),
        );
        let options = options(&state, &map, &actor);
        assert_eq!(options.movement_units_per_point(), MovementUnits::PER_POINT);
        assert_eq!(
            options.merchant_route_availability(),
            Availability::Available
        );
        assert_eq!(
            options.merchant_travel_availability(),
            Availability::Available
        );
        let candidate = &options.merchant_route_destinations()[0];
        assert_eq!(
            options.merchant_route_destinations(),
            options.merchant_travel_destinations()
        );
        let accepted = GameEngine::apply_player_owned(
            state,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            PlayerCommand::AssignMerchantTradeRoute(AssignMerchantTradeRouteCommand::new(
                9,
                source.id(),
                candidate.city_id(),
            )),
        )
        .expect("native route");
        assert!(accepted.is_accepted());
        let route = accepted
            .state()
            .unit(source.id())
            .expect("merchant")
            .merchant_trade_route()
            .expect("route");
        assert_eq!(
            candidate.total_cost_units(),
            route
                .steps()
                .last()
                .expect("destination")
                .cumulative_cost()
                .get()
        );
        assert_eq!(
            Some(candidate.estimated_turns()),
            stored_route_step_turns(&source, RulesetDefinition::standard(), route.steps())
                .expect("timing")
                .last()
        );
    }
}

#[test]
fn merchant_query_reports_working_fortified_and_route_conflict_from_command_validator() {
    let map = map(4, 3);
    let actor = player("player-1");
    let origin = HexCoord::new(0, 1);
    for (source, expected) in [
        (
            merchant(origin, 0).with_activity(UnitActivity::new(None, None, Some(origin), None)),
            Availability::Working,
        ),
        (
            merchant(origin, 0).with_posture(UnitPosture::Fortified),
            Availability::Fortified,
        ),
    ] {
        let state = state(
            &map,
            vec![source.build().expect("source")],
            vec![
                city("city-a", &actor, origin),
                city("city-b", &actor, HexCoord::new(3, 1)),
            ],
            FogOfWarState::default(),
        );
        let result = options(&state, &map, &actor);
        assert_eq!(result.merchant_route_availability(), expected);
        assert_eq!(result.merchant_travel_availability(), expected);
        assert!(result.merchant_route_destinations().is_empty());
        let rejected = GameEngine::apply_player_owned(
            state,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            PlayerCommand::MoveMerchantToCity(MoveMerchantToCityCommand::new(
                9,
                &unit_id("merchant-1"),
                &city_id("city-b"),
            )),
        )
        .expect("rejected");
        assert_eq!(
            rejected.rejection().expect("rejection").code(),
            CommandRejectionCode::UnitUnavailable
        );
    }
    let source = merchant(origin, 0)
        .with_merchant_trade_route(Some(MerchantTradeRoute::new(
            city_id("city-a"),
            city_id("city-b"),
            Vec::<MovementStep>::new(),
            "",
        )))
        .build()
        .expect("route merchant");
    let state = state(
        &map,
        vec![source],
        vec![
            city("city-a", &actor, origin),
            city("city-b", &actor, HexCoord::new(3, 1)),
        ],
        FogOfWarState::default(),
    );
    let result = options(&state, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::Available
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::RouteConflict
    );
}

#[test]
fn merchant_query_distinguishes_no_origin_and_no_destination_without_client_rules() {
    let map = map(4, 3);
    let actor = player("player-1");
    let source = merchant(HexCoord::new(0, 1), 0).build().expect("merchant");
    let outside = state(
        &map,
        vec![source.clone()],
        vec![city("city-b", &actor, HexCoord::new(3, 1))],
        FogOfWarState::default(),
    );
    let result = options(&outside, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::MerchantNotInCity
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::Available
    );
    let isolated = state(
        &map,
        vec![source],
        vec![city("city-a", &actor, HexCoord::new(0, 1))],
        FogOfWarState::default(),
    );
    let result = options(&isolated, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::NoDestination
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::NoDestination
    );
}

#[test]
fn existing_queued_merchant_travel_remains_replaceable_by_authoritative_engine() {
    let map = map(4, 3);
    let actor = player("player-1");
    let origin = HexCoord::new(0, 1);
    let old = QueuedMovePath::try_new(
        HexCoord::new(1, 1),
        vec![step(0, 1, 0, 0), step(1, 1, 2, 2)],
    )
    .expect("old path");
    let source = merchant(origin, 0)
        .with_queued_path(Some(old))
        .build()
        .expect("merchant");
    let state = state(
        &map,
        vec![source],
        vec![
            city("city-a", &actor, origin),
            city("city-b", &actor, HexCoord::new(3, 1)),
        ],
        FogOfWarState::default(),
    );
    assert_eq!(
        options(&state, &map, &actor).merchant_travel_availability(),
        Availability::Available
    );
    let accepted = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::MoveMerchantToCity(MoveMerchantToCityCommand::new(
            9,
            &unit_id("merchant-1"),
            &city_id("city-b"),
        )),
    )
    .expect("replace travel");
    assert!(accepted.is_accepted());
    assert_eq!(
        accepted
            .state()
            .unit(&unit_id("merchant-1"))
            .expect("merchant")
            .queued_path()
            .expect("replacement")
            .target(),
        HexCoord::new(3, 1)
    );
}

#[test]
fn finished_match_retains_readonly_city_disclosure_with_blocked_availability() {
    let map = map(4, 3);
    let actor = player("player-1");
    let source = merchant(HexCoord::new(0, 1), 0).build().expect("merchant");
    let started = state(
        &map,
        vec![source.clone()],
        vec![
            city("city-a", &actor, source.position()),
            city("city-b", &actor, HexCoord::new(3, 1)),
        ],
        FogOfWarState::default(),
    );
    let outcome = GameOutcome::try_new(
        started.match_lifecycle().identity(),
        GameOutcomeCondition::Draw,
        None,
        BTreeMap::new(),
    )
    .expect("terminal");
    let terminal = GameState::builder(
        started.revision(),
        started.turn(),
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [source],
    )
    .with_cities(started.cities().to_vec())
    .with_match_lifecycle(started.match_lifecycle().clone())
    .with_outcome(outcome)
    .try_build()
    .expect("terminal state");
    let result = options(&terminal, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::MatchFinished
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::MatchFinished
    );
    assert_eq!(result.merchant_route_destinations().len(), 1);
}

#[test]
fn owned_destinations_with_no_native_path_are_distinct_from_no_destination() {
    let map = MapDefinition::try_new(
        "isolated-cities",
        GridLayout::OddQFlatTop,
        3,
        1,
        [TerrainType::Plains, TerrainType::Ocean, TerrainType::Plains]
            .into_iter()
            .enumerate()
            .map(|(col, terrain)| {
                TileDefinition::try_new_for_simulation(
                    HexCoord::new(i32::try_from(col).expect("col"), 0),
                    vec![terrain],
                    Vec::new(),
                    0,
                )
                .expect("tile")
            })
            .collect(),
        Vec::new(),
    )
    .expect("map");
    let actor = player("player-1");
    let source = merchant(HexCoord::new(0, 0), 0).build().expect("merchant");
    let state = state(
        &map,
        vec![source],
        vec![
            city("city-a", &actor, HexCoord::new(0, 0)),
            city("city-b", &actor, HexCoord::new(2, 0)),
        ],
        FogOfWarState::default(),
    );
    let result = options(&state, &map, &actor);
    assert_eq!(result.merchant_route_availability(), Availability::NoPath);
    assert_eq!(result.merchant_travel_availability(), Availability::NoPath);
    assert!(result.merchant_route_destinations().is_empty());
}

#[test]
fn non_merchant_and_revision_overflow_have_authoritative_blocked_reasons() {
    let map = map(4, 3);
    let actor = player("player-1");
    let ordinary = unit("merchant-1", &actor, UnitKind::Warrior, HexCoord::new(0, 1));
    let non_merchant = state(&map, vec![ordinary], Vec::new(), FogOfWarState::default());
    let result = options(&non_merchant, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::NotMerchant
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::NotMerchant
    );
    let source = merchant(HexCoord::new(0, 1), 0).build().expect("merchant");
    let overflow = GameState::builder(
        StateRevision::new(u64::MAX),
        4,
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [source],
    )
    .with_cities([
        city("city-a", &actor, HexCoord::new(0, 1)),
        city("city-b", &actor, HexCoord::new(3, 1)),
    ])
    .try_build()
    .expect("overflow");
    let result = options(&overflow, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::StateRevisionOverflow
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::StateRevisionOverflow
    );
}

#[test]
fn submitted_actor_can_inspect_paths_but_availability_matches_mutation_lifecycle_gate() {
    let map = map(4, 3);
    let actor = player("player-1");
    let source = merchant(HexCoord::new(0, 1), 0).build().expect("merchant");
    let active = state(
        &map,
        vec![source.clone()],
        vec![
            city("city-a", &actor, source.position()),
            city("city-b", &actor, HexCoord::new(3, 1)),
        ],
        FogOfWarState::default(),
    );
    let identity = active.match_lifecycle().identity().clone();
    let turn = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([(actor.clone(), PlayerTurnState::Finished)]),
        [actor.clone()],
        [actor.clone()],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("finished turn");
    let submitted = GameState::builder(
        active.revision(),
        active.turn(),
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [source],
    )
    .with_cities(active.cities().to_vec())
    .with_match_lifecycle(MatchLifecycle::new(identity, turn))
    .try_build()
    .expect("submitted");
    let result = options(&submitted, &map, &actor);
    assert_eq!(
        result.merchant_route_availability(),
        Availability::TurnPlayerNotActive
    );
    assert_eq!(
        result.merchant_travel_availability(),
        Availability::TurnPlayerNotActive
    );
    assert_eq!(result.merchant_route_destinations().len(), 1);
    let rejected = GameEngine::apply_player_owned(
        submitted,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::MoveMerchantToCity(MoveMerchantToCityCommand::new(
            9,
            &unit_id("merchant-1"),
            &city_id("city-b"),
        )),
    )
    .expect("lifecycle rejection");
    assert_eq!(
        rejected.rejection().expect("rejected").code(),
        CommandRejectionCode::TurnPlayerNotActive
    );
}
