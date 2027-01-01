use super::*;
use aonw_domain::{
    DiplomacyState, DiplomaticRelation, DiplomaticRelationStatus, FogOfWarState, PlayerFogState,
    PlayerPair,
};

pub(super) fn occupied_road(visible: bool) -> support::Fixture {
    use TransportCondition::Operational;
    let mut fixture = garrison(Operational, Operational, 3);
    let state = &fixture.state;
    let owner = player("player-1");
    let rival = player("player-2");
    let gate = HexCoord::new(1, 0);
    let blocker = Unit::builder(
        UnitId::new("blocker").unwrap(),
        rival.clone(),
        UnitKind::Warrior,
        "Raider",
        gate,
        MovementUnits::ZERO,
    )
    .build()
    .unwrap();
    let pair = PlayerPair::new(owner.clone(), rival.clone()).unwrap();
    let relation = DiplomaticRelation::try_new(
        pair.clone(),
        DiplomaticRelationStatus::War,
        0,
        None,
        None,
        None,
    )
    .unwrap();
    let diplomacy = DiplomacyState::try_new(
        state.match_lifecycle().identity(),
        [pair],
        [relation],
        [],
        [],
        [],
        [],
    )
    .unwrap();
    let sight = (0..4)
        .map(|col| HexCoord::new(col, 0))
        .filter(|hex| visible || *hex != gate);
    let fog = FogOfWarState::try_new([
        PlayerFogState::new(owner, [gate], sight),
        PlayerFogState::new(rival, [], [gate]),
    ])
    .unwrap();
    fixture.state = GameState::builder(
        state.revision(),
        state.turn(),
        support::map(4).bounds(),
        RulesetDefinition::standard().occupancy_policy(),
        [state.units()[0].clone(), blocker],
    )
    .with_match_lifecycle(state.match_lifecycle().clone())
    .with_diplomacy(diplomacy)
    .with_fog_of_war(fog)
    .with_cities(state.cities().to_vec())
    .with_transport_network(state.transport_network().clone())
    .try_build()
    .unwrap();
    fixture
}

#[test]
fn local_and_online_disruptions_require_current_sight_and_a_controlled_unit() {
    for visible in [false, true] {
        let fixture = occupied_road(visible);
        let mut local = LocalRuntime::default();
        local
            .open(OpenSession::from_state(
                support::map(4),
                RulesetDefinition::standard().clone(),
                fixture.state.clone(),
                player("player-1"),
            ))
            .unwrap();
        let ClientQueryResultDto::UnitActionOptions {
            supply: Some(report),
            supply_map: Some(layer),
            ..
        } = query_private_report(&fixture, &mut local)
        else {
            panic!("missing army supply")
        };
        if visible {
            let gate = CoordinateDto { col: 1, row: 0 };
            assert_eq!(report.status, ArmySupplyStatusDto::Cut);
            assert_eq!(layer.cut_unit_ids, ["guard"]);
            assert_eq!(layer.path_blockades, [gate]);
            assert_eq!(
                layer.disconnected_roads,
                [gate, CoordinateDto { col: 2, row: 0 }]
            );
        } else {
            assert_eq!(report.status, ArmySupplyStatusDto::Road);
            assert!(layer.blockades.is_empty());
            assert!(layer.cut_unit_ids.is_empty());
            assert!(layer.path_blockades.is_empty());
            assert!(layer.disconnected_roads.is_empty());
        }
    }
}
