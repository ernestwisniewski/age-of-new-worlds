//! Research protocol, runtime, and replay coverage.

#[path = "research_runtime/cancellation.rs"]
mod cancellation;

#[path = "support/historical_receipts.rs"]
mod historical_receipts;

use std::collections::BTreeMap;

use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_contracts::TechnologyIdDto;
use aonw_contracts::client::{
    CLIENT_API_VERSION, ClientCommandDto, ClientCommandOutcomeDto, ClientEventDto,
    ClientFeatureDto, ClientOutcomeDto, ClientQueryDto, ClientQueryResultDto, ClientRequestBodyDto,
    ClientRequestDto, ClientResponseBodyDto, ClientResponseDto, TechnologyAvailabilityDto,
};
use aonw_domain::{
    City, CityId, GameMode, GameState, HexCoord, MatchIdentity, MatchLifecycle, MatchRules,
    Participant, PlayerCountry, PlayerId, PlayerKind, PlayerTurnState, StateRevision,
    TurnLifecycle,
};
use aonw_local_runtime::{ClientProtocol, LocalRuntime, OpenSession};

#[test]
fn research_protocol_is_complete_and_replayable() {
    let (map, ruleset, state, actor) = fixture();
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(
            map.clone(),
            ruleset.clone(),
            state,
            actor,
        ))
        .expect("open");

    assert_initial_research(&runtime);

    assert_research_discovery(&mut runtime);
    let selected_forecast = select_agriculture(&mut runtime);
    let progressed_forecast = advance_research_turn(&mut runtime);
    assert_eq!(progressed_forecast, selected_forecast - 1);

    let expected = runtime.snapshot().expect("research snapshot");
    assert_eq!(expected.research().active_progress(), Some(2));
    let save = runtime.export_save_json().expect("research save");
    let mut reopened = LocalRuntime::default();
    reopened
        .open_save_json(map.clone(), ruleset.clone(), &save)
        .expect("reopen research save");
    assert_eq!(reopened.snapshot().expect("reopened snapshot"), expected);
    assert_eq!(
        assert_active_forecast(&mut reopened, 2),
        progressed_forecast
    );

    let replay = runtime.export_replay_json().expect("research replay");
    assert!(replay.contains("researchPointsGained"));
    historical_receipts::check(
        &map,
        &ruleset,
        &replay,
        &expected,
        &[
            "61da87bafe816658dad8d3ca1f431578dd32fc9761b031cf017c1f8b6b306276",
            "5f12ff8d9b62a3c977b68529f3d57bc4ae38f398a946c65b45733051fe8946d2",
        ],
    );
    let verification =
        LocalRuntime::verify_replay_json(map, ruleset, &replay).expect("verify research replay");
    assert_eq!(verification.entry_count, 2);
    assert_eq!(verification.final_stamp.revision, StateRevision::new(2));
}

fn assert_research_discovery(runtime: &mut LocalRuntime) {
    let capabilities = dispatch(runtime, ClientRequestBodyDto::Capabilities);
    let ClientResponseBodyDto::Capabilities { features } = capabilities else {
        panic!("capabilities response")
    };
    assert!(features.contains(&ClientFeatureDto::Research));

    let queried = dispatch(
        runtime,
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::ResearchOptions {
                expected_revision: 0,
            },
        },
    );
    let ClientResponseBodyDto::Query {
        result:
            ClientQueryResultDto::ResearchOptions {
                player_id,
                active_technology_id,
                options,
                recommendations,
                ..
            },
    } = queried
    else {
        panic!("research options response")
    };
    assert_eq!(player_id, "player-1");
    assert_eq!(active_technology_id, None);
    assert_research_choices(&options, &recommendations);
}

fn select_agriculture(runtime: &mut LocalRuntime) -> i64 {
    let selected = dispatch(
        runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::SelectTechnology {
                expected_revision: 0,
                technology_id: TechnologyIdDto::Agriculture,
            },
        },
    );
    let ClientResponseBodyDto::Command { result } = selected else {
        panic!("research command response")
    };
    assert_eq!(result.outcome, ClientCommandOutcomeDto::Accepted);
    assert_eq!(result.stamp.revision, 1);
    let selected_research = result.view_patch.research.expect("selected research patch");
    assert_eq!(
        selected_research.active_technology_id,
        Some(TechnologyIdDto::Agriculture)
    );
    assert_eq!(selected_research.active_progress, Some(0));
    assert!(selected_research.active_effective_cost.is_some());
    assert_eq!(selected_research.science_yield.total, 2);
    assert_active_forecast(runtime, 1)
}

fn advance_research_turn(runtime: &mut LocalRuntime) -> i64 {
    let advanced = dispatch(
        runtime,
        ClientRequestBodyDto::Dispatch {
            command: ClientCommandDto::EndTurn {
                expected_revision: 1,
            },
        },
    );
    let ClientResponseBodyDto::Command { result } = advanced else {
        panic!("research turn response")
    };
    assert!(matches!(
        result.events.as_slice(),
        [
            ClientEventDto::ResearchPointsGained { points: 2, .. },
            ClientEventDto::TurnEnded { .. }
        ]
    ));
    let progressed_research = result.view_patch.research.expect("research progress patch");
    assert_eq!(progressed_research.active_progress, Some(2));
    assert!(progressed_research.completed_technologies.is_empty());
    assert_eq!(progressed_research.science_yield.total, 2);
    assert_active_forecast(runtime, 2)
}

fn assert_initial_research(runtime: &LocalRuntime) {
    let snapshot = runtime.snapshot().expect("initial research snapshot");
    assert_eq!(snapshot.research().active_technology_id(), None);
    assert_eq!(snapshot.research().science_per_turn(), 2);
    assert_eq!(snapshot.research().science_by_city_id().len(), 1);
    assert_eq!(snapshot.research().science_sources().len(), 1);
}

fn dispatch(runtime: &mut LocalRuntime, request: ClientRequestBodyDto) -> ClientResponseBodyDto {
    let document = ClientRequestDto {
        api_version: CLIENT_API_VERSION,
        request,
    }
    .to_json()
    .expect("client request");
    let response = ClientResponseDto::from_json(&ClientProtocol::dispatch_json(runtime, &document))
        .expect("client response");
    let ClientOutcomeDto::Success { response } = response.outcome else {
        panic!("client protocol failure: {:?}", response.outcome)
    };
    *response
}

fn fixture() -> (MapDefinition, RulesetDefinition, GameState, PlayerId) {
    let map = map();
    let ruleset = RulesetDefinition::standard().clone();
    let actor = PlayerId::new("player-1").expect("player id");
    let participant = Participant::try_new(
        actor.clone(),
        "Player",
        0xff00_0000,
        PlayerCountry::Poland,
        PlayerKind::Human,
        None,
    )
    .expect("participant");
    let identity = MatchIdentity::try_new(MatchRules::default(), [participant], GameMode::HotSeat)
        .expect("identity");
    let lifecycle = TurnLifecycle::try_new(
        &identity,
        BTreeMap::from([(actor.clone(), PlayerTurnState::Active)]),
        [actor.clone()],
        [],
        BTreeMap::new(),
        [],
        [],
        None,
    )
    .expect("lifecycle");
    let state = GameState::builder(
        StateRevision::INITIAL,
        1,
        map.bounds(),
        ruleset.occupancy_policy(),
        [],
    )
    .with_cities([City::builder(
        CityId::new("capital").expect("city"),
        actor.clone(),
        "Capital",
        HexCoord::new(1, 1),
    )
    .build()
    .expect("city")])
    .with_match_lifecycle(MatchLifecycle::new(identity, lifecycle))
    .try_build()
    .expect("research state");
    (map, ruleset, state, actor)
}

fn map() -> MapDefinition {
    MapDefinition::try_new(
        "research-runtime",
        GridLayout::OddQFlatTop,
        3,
        3,
        (0..3)
            .flat_map(|row| {
                (0..3).map(move |col| {
                    TileDefinition::try_new_for_simulation(
                        HexCoord::new(col, row),
                        vec![TerrainType::Grassland],
                        Vec::new(),
                        0,
                    )
                    .expect("tile")
                })
            })
            .collect(),
        Vec::new(),
    )
    .expect("map")
}

fn assert_research_choices(
    options: &[aonw_contracts::client::ResearchOptionDto],
    recommendations: &[aonw_contracts::client::ResearchRecommendationDto],
) {
    assert_eq!(options.len(), 54);
    assert_research_catalog(options);
    assert!(
        recommendations
            .iter()
            .map(|entry| entry.technology_id)
            .eq(options
                .iter()
                .filter(|option| option.availability == TechnologyAvailabilityDto::Available)
                .map(|option| option.technology_id))
    );
    for recommendation in recommendations {
        assert!(options.iter().any(
            |option| option.technology_id == recommendation.technology_id
                && option.availability == TechnologyAvailabilityDto::Available
                && option.turns_remaining == recommendation.turns_remaining
        ));
    }
    let available = options
        .iter()
        .filter(|option| option.availability == TechnologyAvailabilityDto::Available)
        .collect::<Vec<_>>();
    assert!(
        available
            .iter()
            .all(|option| option.turns_remaining.is_some())
    );
    assert!(options.iter().any(|option| {
        option.technology_id == TechnologyIdDto::Agriculture
            && option.availability == TechnologyAvailabilityDto::Available
    }));
}

fn assert_active_forecast(runtime: &mut LocalRuntime, revision: u64) -> i64 {
    let queried = dispatch(
        runtime,
        ClientRequestBodyDto::Query {
            query: ClientQueryDto::ResearchOptions {
                expected_revision: revision,
            },
        },
    );
    let ClientResponseBodyDto::Query {
        result: ClientQueryResultDto::ResearchOptions { options, .. },
    } = queried
    else {
        panic!("research response")
    };
    let active = options
        .iter()
        .find(|option| option.availability == TechnologyAvailabilityDto::Active)
        .expect("active research");
    assert_eq!(active.technology_id, TechnologyIdDto::Agriculture);
    let forecast = active.turns_remaining.expect("active forecast");
    assert!(forecast > 0);
    assert!(
        options
            .iter()
            .filter(|option| matches!(
                option.availability,
                TechnologyAvailabilityDto::Unlocked
                    | TechnologyAvailabilityDto::LockedByPrerequisites
                    | TechnologyAvailabilityDto::LockedByTechnology
            ))
            .all(|option| option.turns_remaining.is_none())
    );
    forecast
}

fn assert_research_catalog(options: &[aonw_contracts::client::ResearchOptionDto]) {
    use aonw_contracts::client::{
        TechnologyBoostConditionDto as Condition, TechnologyBoostDto,
        TechnologyEffectDto as Effect, TechnologyEraDto as Era,
    };
    use aonw_contracts::{FieldImprovementKindDto, ResourceTypeDto, TechnologyIdDto as Id};

    let find = |id| {
        options
            .iter()
            .find(|row| row.technology_id == id)
            .expect("option")
    };
    let agriculture = find(Id::Agriculture);
    assert_eq!(agriculture.era, Era::Foundation);
    assert_eq!(agriculture.boost_discount_basis_points, 0);
    assert_eq!(
        agriculture.boosts,
        [TechnologyBoostDto {
            condition: Condition::ControlsAnyResource {
                resources: vec![ResourceTypeDto::Wheat, ResourceTypeDto::Rice]
            },
            discount_basis_points: 2500,
        }]
    );
    assert!(agriculture.effects.is_empty());

    let storage = find(Id::Storage);
    assert_eq!(storage.era, Era::Expansion);
    assert_eq!(
        storage.availability,
        TechnologyAvailabilityDto::LockedByPrerequisites
    );
    assert_eq!(
        storage.boosts,
        [TechnologyBoostDto {
            condition: Condition::ImprovementCount {
                improvement: FieldImprovementKindDto::Farm,
                count: 2
            },
            discount_basis_points: 2500,
        }]
    );

    assert_eq!(
        find(Id::IronWorking).effects,
        [Effect::StrategicResourceProduction {
            resource: ResourceTypeDto::Iron,
            amount: 1
        }]
    );
    assert_eq!(
        find(Id::Logistics).effects,
        [Effect::ArmyProductionMultiplier { basis_points: 1500 }]
    );
    assert_eq!(
        find(Id::Economy).effects,
        [Effect::GlobalGoldMultiplier { basis_points: 1000 }]
    );
    assert_eq!(
        find(Id::Fortifications).effects,
        [Effect::CityDefenseBonus { amount: 2 }]
    );
    assert_eq!(
        find(Id::Urbanization).effects,
        [Effect::MaxControlledHexesBonus { amount: 1 }]
    );
    assert_eq!(
        find(Id::Specialization).effects,
        [Effect::CityScienceBonus { amount: 1 }]
    );

    let strategy = find(Id::Strategy);
    assert_eq!(strategy.era, Era::Strategy);
    assert!(strategy.boosts.is_empty());
    assert_eq!(
        strategy.effects,
        [
            Effect::ArmyStrengthMultiplier { basis_points: 1000 },
            Effect::ArmyCombatStatsBonus {
                attack: 0,
                defense: 1,
                hit_points: 2
            },
        ]
    );
}
