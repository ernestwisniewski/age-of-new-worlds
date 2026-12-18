use aonw_content::{GridLayout, MapDefinition, RulesetDefinition, TerrainType, TileDefinition};
use aonw_domain::{
    City, CityId, FieldImprovement, FieldImprovementKind, FogOfWarState, GameMode, GameState,
    HexCoord, InfrastructureState, KnowledgeState, MatchIdentity, MatchLifecycle, MatchRules,
    Participant, PlayerCountry, PlayerFogState, PlayerId, PlayerKind, PlayerResearchState,
    ResearchState, StateRevision, TechnologyId, TransportCondition, TransportNetwork,
    TransportSegment, TurnLifecycle, WonderRegistry,
};

use super::{patch, project, project_roads, road_patch};
use crate::{LocalRuntime, OpenSession};

const SITE: HexCoord = HexCoord::new(1, 0);
const CENTER: HexCoord = HexCoord::new(0, 0);

#[test]
fn historical_receipts_include_discovered_foreign_changes_but_live_views_do_not() {
    let before = open(TechnologyId::Agriculture, TransportCondition::Operational);
    let after = open(TechnologyId::Strategy, TransportCondition::Pillaged);
    for runtime in [&before, &after] {
        let snapshot = runtime.snapshot().expect("recipient");
        assert!(snapshot.field_improvements().is_empty());
        assert!(snapshot.roads().is_empty());
        assert!(snapshot.research().completed_technologies().is_empty());
    }
    let before = before.session_ref().expect("before");
    let after = after.session_ref().expect("after");
    let (fields, removed) = patch(&project(before), &project(after));
    assert!(removed.is_empty());
    assert_eq!(
        serde_json::to_string(&fields).expect("old field bytes"),
        r#"[{"coordinate":{"col":1,"row":0},"improvement":"farm","eraColumn":3}]"#
    );
    let (roads, removed) = road_patch(&project_roads(before), &project_roads(after));
    assert!(removed.is_empty());
    assert_eq!(
        serde_json::to_string(&roads).expect("old road bytes"),
        r#"[{"coordinate":{"col":1,"row":0},"condition":"pillaged"}]"#
    );
}

fn open(technology: TechnologyId, condition: TransportCondition) -> LocalRuntime {
    let owner = PlayerId::new("owner").unwrap();
    let visitor = PlayerId::new("visitor").unwrap();
    let map = map();
    let rules = RulesetDefinition::standard().clone();
    let participants = [owner.clone(), visitor.clone()].map(|id| {
        Participant::try_new(
            id,
            "Player",
            0xff00_0000,
            PlayerCountry::Poland,
            PlayerKind::Human,
            None,
        )
        .unwrap()
    });
    let identity =
        MatchIdentity::try_new(MatchRules::default(), participants, GameMode::HotSeat).unwrap();
    let city = City::builder(CityId::new("home").unwrap(), owner.clone(), "City", CENTER)
        .with_controlled_hexes([SITE])
        .build()
        .unwrap();
    let field = FieldImprovement::new(SITE, FieldImprovementKind::Farm, Some(city.id().clone()));
    let roads =
        TransportNetwork::try_new([TransportSegment::road(SITE, condition, owner.clone(), None)])
            .unwrap();
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(visitor.clone(), [SITE], []),
        PlayerFogState::new(owner.clone(), [], [SITE, CENTER]),
    ])
    .unwrap();
    let research = ResearchState::try_new([(
        owner,
        PlayerResearchState::try_new([technology], None, [], 0).unwrap(),
    )])
    .unwrap();
    let state = GameState::builder(
        StateRevision::INITIAL,
        1,
        map.bounds(),
        rules.occupancy_policy(),
        [],
    )
    .with_match_lifecycle(MatchLifecycle::new(identity, TurnLifecycle::default()))
    .with_cities([city])
    .with_knowledge(KnowledgeState::new(research, WonderRegistry::default()))
    .with_fog_of_war(fog)
    .with_infrastructure(InfrastructureState::try_new([field], roads).unwrap())
    .try_build()
    .unwrap();
    let mut runtime = LocalRuntime::default();
    runtime
        .open(OpenSession::from_state(map, rules, state, visitor))
        .unwrap();
    runtime
}

fn map() -> MapDefinition {
    let tiles = [CENTER, SITE]
        .into_iter()
        .map(|at| {
            TileDefinition::try_new_for_simulation(at, vec![TerrainType::Plains], vec![], 0)
                .unwrap()
        })
        .collect();
    MapDefinition::try_new("archive", GridLayout::OddQFlatTop, 2, 1, tiles, vec![]).unwrap()
}
