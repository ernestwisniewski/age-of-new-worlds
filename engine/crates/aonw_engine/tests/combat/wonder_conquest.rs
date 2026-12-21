use super::*;
use aonw_contract_mapping::{decode_game_state, encode_game_state};
use aonw_domain::{
    KnowledgeState, PlayerResearchState, ProductionStateUpdate, ResearchState, TechnologyId,
    WonderRegistry, WonderType,
};
use aonw_engine::{
    CityEconomySourceKind, CityYieldQuery, EconomyForecastQuery, StartWonderCommand, YieldValue,
};

const WONDERS: [WonderType; 3] = [
    WonderType::GreatLibrary,
    WonderType::HangingGardens,
    WonderType::GrandExposition,
];

// Hanging Gardens food, Grand Exposition gold, Great Library science and Exposition stability.
const INACTIVE: (YieldValue, i64, i64) = (YieldValue::new(0, 0, 0, 0), 0, 0);
const EMPIRE: (YieldValue, i64, i64) = (YieldValue::new(1, 0, 2, 0), 1, 2);
const HOST: (YieldValue, i64, i64) = (YieldValue::new(3, 0, 2, 0), 1, 2);

#[test]
fn capture_moves_host_and_empire_effects_to_the_conqueror() {
    let state = conquer(CityConquestAction::Capture);
    assert_effects(&state, "player_2", "old-capital", INACTIVE);
    assert_effects(&state, "player_1", "capital", EMPIRE);
    assert_effects(&state, "player_1", "host", HOST);
}

#[test]
fn captured_city_without_an_explicit_founder_still_costs_stability_after_restore() {
    let state = conquer(CityConquestAction::Capture);
    let actor = player("player_1");
    let map = map();
    let QueryResult::EconomyForecast(forecast) = GameEngine::query(
        &state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        GameQuery::EconomyForecast(EconomyForecastQuery::new(state.revision().get())),
    )
    .expect("conqueror forecast") else {
        panic!("economy forecast")
    };
    assert_eq!(forecast.stability().conquered_city_cost(), 3);
}

#[test]
fn destruction_ends_effects_but_does_not_reopen_construction() {
    let state = conquer(CityConquestAction::Destroy);
    assert!(state.city(&city_id("host")).is_none());
    assert_effects(&state, "player_2", "old-capital", INACTIVE);
    assert_effects(&state, "player_1", "capital", INACTIVE);
    let actor = player("player_1");
    let map = map();
    let result = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::StartWonder(StartWonderCommand::new(
            12,
            &city_id("capital"),
            WonderType::GreatLibrary,
        )),
    )
    .expect("try to rebuild");
    assert_eq!(
        result.rejection().expect("completed wonder").code(),
        CommandRejectionCode::WonderNotAvailable
    );
}

fn conquer(action: CityConquestAction) -> GameState {
    let actor = player("player_1");
    let defender = player("player_2");
    let target = HexCoord::new(1, 0);
    let map = map();
    let base = state(
        vec![unit(
            "tank",
            &actor,
            UnitKind::Tank,
            HexCoord::new(0, 0),
            None,
        )],
        vec![
            city("capital", &actor, HexCoord::new(0, 2), None),
            city("old-capital", &defender, HexCoord::new(3, 2), None),
        ],
        FogOfWarState::default(),
        DiplomacyState::default(),
    );
    let mut cities = base.cities().to_vec();
    cities.push(
        City::builder(city_id("host"), defender.clone(), "Host", target)
            .with_hit_points(Some(1))
            .with_wonders(WONDERS)
            .build()
            .expect("host"),
    );
    let completed = WonderRegistry::try_new(WONDERS.map(|wonder| (wonder, defender.clone())))
        .expect("registry");
    let research = ResearchState::try_new([(
        actor.clone(),
        PlayerResearchState::try_new([TechnologyId::Writing], None, [], 0).expect("writing"),
    )])
    .expect("research");
    let update = ProductionStateUpdate {
        revision: base.revision(),
        units: base.units().to_vec(),
        cities,
        economy: base.economy().clone(),
        knowledge: KnowledgeState::new(research, completed.clone()),
        fog_of_war: base.fog_of_war().clone(),
        diplomacy: base.diplomacy().clone(),
    };
    let initial = base
        .into_after_production(update)
        .expect("completed wonders");
    assert_effects(&initial, "player_2", "old-capital", EMPIRE);
    let result = GameEngine::apply_player_owned(
        initial,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::AttackHex(
            AttackHexCommand::new(11, &unit_id("tank"), target).with_city_conquest_action(action),
        ),
    )
    .expect("attack");
    assert!(result.is_accepted());
    assert_eq!(result.state().wonder_registry(), &completed);
    let restored = decode_game_state(encode_game_state(result.state())).expect("restore conquest");
    assert_eq!(&restored, result.state());
    restored
}

fn assert_effects(state: &GameState, owner: &str, city: &str, expected: (YieldValue, i64, i64)) {
    let actor = player(owner);
    let map = map();
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let revision = state.revision().get();
    let details = GameEngine::city_economy_details(
        state,
        context,
        CityYieldQuery::new(revision, &city_id(city)),
    )
    .expect("city details");
    let yields = details
        .sources
        .iter()
        .find(|row| row.kind == CityEconomySourceKind::Wonders)
        .expect("wonder yields");
    let QueryResult::EconomyForecast(forecast) = GameEngine::query(
        state,
        context,
        GameQuery::EconomyForecast(EconomyForecastQuery::new(revision)),
    )
    .expect("forecast") else {
        panic!("economy forecast")
    };
    assert_eq!(
        (
            yields.value,
            details.science.wonders,
            forecast.stability().wonder_sources()
        ),
        expected,
        "wonder bonuses for {city} owned by {owner}",
    );
}
