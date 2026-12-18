use aonw_content::{MapDefinition, RulesetDefinition};
use aonw_domain::{
    City, GameState, InfrastructureState, KnowledgeState, PlayerId, PlayerResearchState,
    ResearchState, TechnologyId, UnitOccupancyPolicy, WonderRegistry,
};
use aonw_engine::{
    EngineContext, GameEngine, GameQuery, PlayerCommand, QueryResult, ResearchOptions,
    ResearchOptionsQuery, SelectTechnologyCommand, TechnologyAvailability,
};

#[test]
fn options_use_effective_boosted_cost_progress_and_capped_stored_science() {
    for (boosted, stored, active, progress, cost, turns) in [
        (false, 0, false, 1, 9, 4),
        (true, 0, false, 1, 8, 4),
        (true, 10, false, 1, 8, 2),
        (true, 10, true, 1, 8, 4),
        (true, 10, false, 9, 8, 1),
        (true, 0, true, 9, 8, 1),
    ] {
        let (map, state, actor) = fixture(boosted, stored, active, progress);
        let options = query(&map, &state, &actor);
        let storage = super::option(&options, TechnologyId::Storage);
        assert_eq!(options.science_yield().total(), 2);
        assert_eq!(storage.effective_cost(), cost);
        assert_eq!(
            storage.boost_discount_basis_points(),
            if boosted { 2500 } else { 0 }
        );
        assert_eq!(storage.turns_remaining(), Some(turns));
    }
}

#[test]
fn selection_preserves_the_forecast_and_does_not_double_apply_overflow() {
    let (map, state, actor) = fixture(true, 10, false, 1);
    let before = query(&map, &state, &actor);
    let selected = GameEngine::apply_player_owned(
        state,
        EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
        PlayerCommand::SelectTechnology(SelectTechnologyCommand::new(9, TechnologyId::Storage)),
    )
    .expect("selection");
    assert!(selected.is_accepted());
    let after = query(&map, selected.state(), &actor);
    let active = super::option(&after, TechnologyId::Storage);
    assert_eq!(active.availability(), TechnologyAvailability::Active);
    assert_eq!(active.progress(), 5);
    assert_eq!(after.science_overflow(), 0);
    assert_eq!(
        active.turns_remaining(),
        super::option(&before, TechnologyId::Storage).turns_remaining()
    );
    assert!(
        !after
            .recommendations()
            .iter()
            .any(|value| value.technology() == TechnologyId::Storage)
    );
}

#[test]
fn forecasts_match_scores_for_all_available_choices() {
    let (map, state, actor) = fixture(true, 10, false, 1);
    let before = state.clone();
    let options = query(&map, &state, &actor);
    let available = options
        .options()
        .iter()
        .filter(|value| value.availability() == TechnologyAvailability::Available)
        .collect::<Vec<_>>();
    assert!(available.len() > 3);
    assert_eq!(available.len(), options.recommendations().len());
    assert!(
        available
            .iter()
            .all(|value| value.turns_remaining().is_some())
    );
    for recommendation in options.recommendations() {
        assert_eq!(
            recommendation.turns_remaining(),
            super::option(&options, recommendation.technology()).turns_remaining()
        );
    }
    for unavailable in options
        .options()
        .iter()
        .filter(|value| value.availability() != TechnologyAvailability::Available)
    {
        assert_eq!(unavailable.turns_remaining(), None);
    }
    assert_eq!(state, before);
}

#[test]
fn zero_yield_recipient_has_no_forecasts_even_with_available_choices() {
    let (map, state, _) = fixture(true, 10, false, 1);
    let options = query(&map, &state, &PlayerId::new("outsider").expect("outsider"));
    assert_eq!(options.science_yield().total(), 0);
    assert!(
        options
            .options()
            .iter()
            .any(|value| value.availability() == TechnologyAvailability::Available)
    );
    assert!(
        options
            .options()
            .iter()
            .all(|value| value.turns_remaining().is_none())
    );
    assert!(
        options
            .recommendations()
            .iter()
            .all(|value| value.turns_remaining().is_none())
    );
}

fn query(map: &MapDefinition, state: &GameState, actor: &PlayerId) -> ResearchOptions {
    let QueryResult::ResearchOptions(options) = GameEngine::query(
        state,
        EngineContext::canonical(actor, map, RulesetDefinition::standard()),
        GameQuery::ResearchOptions(ResearchOptionsQuery::new(state.revision().get())),
    )
    .expect("research query") else {
        panic!("research options")
    };
    options
}

fn fixture(
    boosted: bool,
    stored: i64,
    active: bool,
    progress: i64,
) -> (MapDefinition, GameState, PlayerId) {
    let (map, original, actor) = super::fixture();
    let original_city = &original.cities()[0];
    let city = City::builder(
        original_city.id().clone(),
        actor.clone(),
        "Capital",
        original_city.center(),
    )
    .with_controlled_hexes(original_city.controlled_hexes().iter().copied())
    .build()
    .expect("city");
    let research = ResearchState::try_new([(
        actor.clone(),
        PlayerResearchState::try_new(
            [TechnologyId::Agriculture],
            active.then_some(TechnologyId::Storage),
            [(TechnologyId::Storage, progress)],
            stored,
        )
        .expect("research"),
    )])
    .expect("players");
    let state = GameState::builder(
        original.revision(),
        original.turn(),
        map.bounds(),
        UnitOccupancyPolicy::Exclusive,
        [],
    )
    .with_cities([city])
    .with_knowledge(KnowledgeState::new(research, WonderRegistry::default()))
    .with_infrastructure(if boosted {
        original.infrastructure().clone()
    } else {
        InfrastructureState::default()
    })
    .with_match_lifecycle(original.match_lifecycle().clone())
    .try_build()
    .expect("state");
    (map, state, actor)
}
