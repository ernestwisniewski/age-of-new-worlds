use aonw_content::{
    GridLayout, MapDefinition, ResourceType, RulesetDefinition, TerrainType, TileDefinition,
};
use aonw_domain::{
    FieldImprovement, FieldImprovementKind as Kind, FogOfWarState, GameState, HexCoord,
    InteractionState, PlayerFogState, TechnologyId,
};
use aonw_engine::{
    BuildRoadCommand, CommandRejectionCode, EngineContext, GameEngine, GameQuery, PlayerCommand,
    QueryResult, WorkerAutomationAction, WorkerImprovementBlocker as Blocker, WorkerOptions,
    WorkerOptionsQuery,
};

use super::support::{city, coordinates, infrastructure, map, player, state, unit_id, worker};

const FIELD: HexCoord = HexCoord::new(1, 1);
const CENTER: HexCoord = HexCoord::new(0, 1);

fn options(map: &MapDefinition, world: &GameState) -> WorkerOptions {
    let actor = player("actor");
    let QueryResult::WorkerOptions(result) = GameEngine::query(
        world,
        EngineContext::canonical(&actor, map, RulesetDefinition::standard()),
        GameQuery::WorkerOptions(WorkerOptionsQuery::new(
            world.revision().get(),
            &unit_id("worker"),
        )),
    )
    .expect("worker query") else {
        panic!("worker options");
    };
    result
}

fn world(
    map: &MapDefinition,
    target: HexCoord,
    improved: bool,
    tech: &[TechnologyId],
) -> GameState {
    let actor = player("actor");
    state(
        map,
        vec![worker("worker", &actor, target, 1)],
        vec![city("capital", &actor, CENTER, [FIELD])],
        infrastructure(improved.then(|| FieldImprovement::new(FIELD, Kind::Farm, None))),
        InteractionState::default(),
        tech,
    )
}

fn field_map(terrain: &[TerrainType], resources: &[ResourceType]) -> MapDefinition {
    let tiles = coordinates(3, 3)
        .map(|hex| {
            let (ground, deposits) = if hex == FIELD {
                (terrain.to_vec(), resources.to_vec())
            } else {
                (vec![TerrainType::Plains], vec![])
            };
            TileDefinition::try_new_for_simulation(hex, ground, deposits, 0).expect("tile")
        })
        .collect();
    MapDefinition::try_new(
        "worker-preview",
        GridLayout::OddQFlatTop,
        3,
        3,
        tiles,
        vec![],
    )
    .expect("worker map")
}

#[test]
fn field_bonuses_and_deterministic_recommendation_match_automation() {
    let map = field_map(
        &[TerrainType::Plains, TerrainType::River],
        &[ResourceType::Cow],
    );
    let state = world(
        &map,
        FIELD,
        false,
        &[TechnologyId::Agriculture, TechnologyId::AnimalHusbandry],
    );
    let result = options(&map, &state);
    let choices = result.improvements();
    let rules = RulesetDefinition::standard().worker();
    assert_eq!(
        choices.len() + result.blocked_improvements().len(),
        rules.improvements().len()
    );
    assert_eq!(
        choices
            .iter()
            .map(|option| option.kind())
            .collect::<Vec<_>>(),
        [Kind::Farm, Kind::RiverFarm, Kind::Pasture]
    );
    for choice in choices {
        let definition = rules.improvement(choice.kind()).expect("definition");
        assert_eq!(choice.yield_delta(), definition.yield_delta().into());
        assert_eq!(choice.recommended(), choice.kind() == Kind::RiverFarm);
    }
    let plan = result.automation().expect("automation");
    assert_eq!(
        plan.action(),
        WorkerAutomationAction::Improve(Kind::RiverFarm)
    );
    assert_eq!(plan.target(), FIELD);
}

#[test]
fn hidden_deposit_and_empty_tile_produce_the_same_explanations() {
    let inspect = |resources: &[ResourceType]| {
        let map = field_map(&[TerrainType::Plains], resources);
        options(
            &map,
            &world(&map, FIELD, false, &[TechnologyId::Agriculture]),
        )
    };
    let result = inspect(&[]);
    assert_eq!(result, inspect(&[ResourceType::Coal, ResourceType::Oil]));
    let reason = |kind| {
        result
            .blocked_improvements()
            .iter()
            .find(|item| item.kind == kind)
            .expect("blocked option")
            .reason
    };
    assert_eq!(reason(Kind::Mine), Blocker::RequiresTerrain);
    assert_eq!(reason(Kind::RiverFarm), Blocker::RequiresRiver);
    assert_eq!(reason(Kind::CoalShaft), Blocker::RequiresResource);
    let visible = inspect(&[ResourceType::Cow]);
    assert!(
        visible
            .blocked_improvements()
            .iter()
            .any(|item| item.kind == Kind::Pasture && item.reason == Blocker::RequiresResearch)
    );
}

#[test]
fn road_forecast_matches_the_job_or_the_command_rejection() {
    let map = map(3, 3);
    let actor = player("actor");
    let context = EngineContext::canonical(&actor, &map, RulesetDefinition::standard());
    let id = unit_id("worker");
    for hex in [FIELD, CENTER] {
        let state = world(&map, hex, false, &[TechnologyId::Agriculture]);
        let preview = options(&map, &state);
        let command = BuildRoadCommand::new(state.revision().get(), &id);
        let result =
            GameEngine::apply_player_owned(state, context, PlayerCommand::BuildRoad(command))
                .expect("road order");
        assert_eq!(preview.can_build_road(), result.is_accepted());
        if hex == CENTER {
            assert_eq!(preview.road_build_turns(), None);
            assert_eq!(
                preview.road_rejection_code(),
                Some(CommandRejectionCode::RoadConstructionCity)
            );
            assert_eq!(
                preview.road_rejection_code(),
                result.rejection().map(aonw_engine::DomainRejection::code)
            );
        } else {
            let unit = result.state().unit(&id).expect("worker");
            let Some(aonw_domain::WorkerJob::RoadConstruction { total_turns, .. }) =
                unit.activity().worker_job()
            else {
                panic!("road job");
            };
            assert_eq!(preview.road_build_turns(), Some(*total_turns));
            assert_eq!(preview.road_rejection_code(), None);
        }
    }
}

#[test]
fn disabled_entries_only_describe_the_visible_tile_and_never_grant_orders() {
    let map = map(3, 3);
    for (hex, improved, reason) in [
        (CENTER, false, Blocker::CityCenter),
        (FIELD, true, Blocker::AlreadyImproved),
        (HexCoord::new(2, 1), false, Blocker::NotControlled),
    ] {
        let state = world(&map, hex, improved, &[TechnologyId::Agriculture]);
        let result = options(&map, &state);
        assert!(result.improvements().is_empty());
        assert!(!result.blocked_improvements().is_empty());
        assert!(
            result
                .blocked_improvements()
                .iter()
                .all(|item| item.reason == reason)
        );
        let fog =
            FogOfWarState::try_new([PlayerFogState::new(player("actor"), [hex], [])]).expect("fog");
        let hidden = state
            .after_movement(
                state.revision(),
                state.unit(&unit_id("worker")).expect("worker").clone(),
                fog,
                state.diplomacy().clone(),
            )
            .expect("reduce visibility");
        let undisclosed = options(&map, &hidden);
        assert!(undisclosed.blocked_improvements().is_empty());
        assert_eq!(undisclosed.road_rejection_code(), None);
    }
}
