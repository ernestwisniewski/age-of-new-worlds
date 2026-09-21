use super::support::{city, infrastructure, map, player, state, unit_id, worker};
use aonw_content::RulesetDefinition;
use aonw_domain::{FieldImprovement, FieldImprovementKind, HexCoord, InteractionState};
use aonw_engine::{EngineContext, GameEngine, GameQuery, QueryResult, WorkerOptionsQuery};

#[test]
fn assignment_ranking_does_not_depend_on_manual_population_selection() {
    let map = map(4, 4);
    let actor = player("player-1");
    let center = HexCoord::new(0, 1);
    let farm = HexCoord::new(1, 0);
    let mine = HexCoord::new(1, 1);
    assert_eq!(center.distance_to(farm), center.distance_to(mine));
    let city = city("city", &actor, center, [farm, mine]);
    let options = [city.clone(), city.with_worked_hexes(vec![farm])].map(|city| {
        let world = state(
            &map,
            vec![worker("worker", &actor, center, 0)],
            vec![city],
            infrastructure([
                FieldImprovement::new(farm, FieldImprovementKind::Farm, None),
                FieldImprovement::new(mine, FieldImprovementKind::Mine, None),
            ]),
            InteractionState::default(),
            &[],
        );
        let QueryResult::WorkerOptions(options) = GameEngine::query(
            &world,
            EngineContext::canonical(&actor, &map, RulesetDefinition::standard()),
            GameQuery::WorkerOptions(WorkerOptionsQuery::new(9, &unit_id("worker"))),
        )
        .expect("worker options") else {
            panic!("worker options")
        };
        options.automation().expect("assignment candidate").target()
    });
    assert_eq!(options[0], options[1]);
    assert_eq!(
        options[0], mine,
        "rounded production bonus exceeds the farm bonus"
    );
}
